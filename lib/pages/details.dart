import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:lumisafe_app/models/activity_item.dart';

import '../types.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final db = FirebaseFirestore.instance;

  bool isDeviceStatusLoading = false;
  bool isDeviceLocked = false;
  bool isInfoLoaded = false;
  Map<String, dynamic>? deviceInfo;
  String deviceOwner = "";
  String? _deviceId;

  bool get _supportsAdvancedSettings {
    final type = (deviceInfo?['type'] ?? '').toString().toLowerCase();
    return type == 'lumisafe-s1-p';
  }

  bool _deviceActivitiesLoading = true;
  String? _deviceActivitiesError;
  List<ActivityItem> _deviceActivities = [];

  final DateFormat _activityDateFormat = DateFormat.yMMMd().add_jm();

  List<String> locations = [
    'Default',
  ];

  String? selectedLocation;
  String? deviceName;

  @override
  void initState() {
    super.initState();

    Future.delayed(Duration.zero, () async {
      if (!mounted) {
        return; // Check if widget is still mounted before proceeding
      }

      final args =
          ModalRoute.of(context)!.settings.arguments as DetailArguments;

      final rawDeviceId = args.deviceId;
      _deviceId = rawDeviceId;
      final deviceId = rawDeviceId.toLowerCase();
      if (!mounted) return;
      setState(() {
        isDeviceStatusLoading = true;
      });

      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null || !user.emailVerified) {
          // Show error dialog to user
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(AppLocalizations.of(context)!.userNotVerified),
              content:
                  Text(AppLocalizations.of(context)!.signInOrVerifyToContinue),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(AppLocalizations.of(context)!.closeBtn),
                ),
              ],
            ),
          );
          return;
        }

        await _handleDeviceActivityRefresh();

        final userDoc = await db.collection('users').doc(user.uid).get();
        if (!mounted) return;
        if (userDoc.exists) {
          final userData = userDoc.data();
          if (userData == null) return;

          if (userData['locations'] != null) {
            final userLocations = userData['locations'] as List<dynamic>;
            setState(() {
              locations.addAll(userLocations
                  .map((e) => e.toString())
                  .toSet()
                  .difference(locations.toSet()));
            });
          }
        }

        final deviceDoc = await db
            .collection('devices')
            .doc(deviceId)
            .withConverter(
              fromFirestore: (snapshot, _) => snapshot.data() ?? {},
              toFirestore: (data, _) => data,
            )
            .get();

        if (!mounted) return;

        if (deviceDoc.exists) {
          final deviceData = deviceDoc.data();
          if (deviceData == null) return;
          setState(() {
            isDeviceLocked = deviceData['locked'] ?? false;
            deviceOwner = deviceData['userId'] ?? '';
            isInfoLoaded = true;
            deviceInfo = deviceData;
          });
          final canonicalDeviceId =
              (deviceData['deviceId'] ?? rawDeviceId).toString();
          if (canonicalDeviceId.isNotEmpty && canonicalDeviceId != _deviceId) {
            _deviceId = canonicalDeviceId;
            await _handleDeviceActivityRefresh(showLoader: false);
          }
        } else {
          // show a dialog
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: Text(AppLocalizations.of(context)!.deviceNotFound),
                content: Text(AppLocalizations.of(context)!.devicePairNotExist),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text(AppLocalizations.of(context)!.closeBtn),
                  ),
                ],
              );
            },
          );
          setState(() {
            isDeviceStatusLoading = false;
          });
          return;
        }
      } catch (e) {
        if (!mounted) return;
        // Show error dialog to user
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(AppLocalizations.of(context)!.error),
            content: Text(AppLocalizations.of(context)!.unableToFetchDevice),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(AppLocalizations.of(context)!.closeBtn),
              ),
            ],
          ),
        );
        debugPrint('Error fetching device status: $e');
      } finally {
        if (mounted) {
          setState(() {
            isDeviceStatusLoading = false;
          });
        }
      }
    });
  }

// Add dispose method
  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _handleDeviceActivityRefresh({bool showLoader = true}) async {
    final deviceId = _deviceId;
    if (deviceId == null || deviceId.isEmpty) {
      return;
    }
    await _loadDeviceActivities(deviceId, showLoader: showLoader);
  }

  Future<void> _loadDeviceActivities(String deviceId,
      {bool showLoader = true}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (!mounted) return;
      setState(() {
        _deviceActivities = [];
        _deviceActivitiesLoading = false;
        _deviceActivitiesError = null;
      });
      return;
    }

    if (mounted) {
      setState(() {
        if (showLoader) {
          _deviceActivitiesLoading = true;
        }
        _deviceActivitiesError = null;
      });
    }

    try {
      final snapshot = await db
          .collection('users')
          .doc(user.uid)
          .collection('activities')
          .where('tagged', isEqualTo: deviceId)
          .limit(25)
          .get();

      final activities =
          snapshot.docs.map(ActivityItem.fromDocument).toList(growable: false)
            ..sort(
              (a, b) => b.timestamp.compareTo(a.timestamp),
            );
      final limitedActivities = activities.take(10).toList(growable: false);

      if (!mounted) return;
      setState(() {
        _deviceActivities = limitedActivities;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _deviceActivitiesError =
            'Unable to load notifications for this device. Tap refresh to try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _deviceActivitiesLoading = false;
        });
      }
    }
  }

  Widget _buildDeviceActivityContent(BuildContext context) {
    if (_deviceActivitiesLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: LinearProgressIndicator(minHeight: 3),
      );
    }

    if (_deviceActivitiesError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _deviceActivitiesError!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => _handleDeviceActivityRefresh(),
            icon: const Icon(Icons.refresh),
            label: Text(AppLocalizations.of(context)!.refresh),
          ),
        ],
      );
    }

    if (_deviceActivities.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'No notifications tagged to this device yet.',
          style: TextStyle(fontStyle: FontStyle.italic),
        ),
      );
    }

    final entries = _deviceActivities.take(5).toList(growable: false);
    return Column(
      children: [
        for (int i = 0; i < entries.length; i++) ...[
          _DeviceActivityEntry(
            activity: entries[i],
            formattedTime:
                _activityDateFormat.format(entries[i].timestamp.toLocal()),
          ),
          if (i != entries.length - 1)
            const Divider(
              height: 24,
            ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as DetailArguments;
    final deviceName = args.deviceName;
    return Scaffold(
      appBar: AppBar(
          // title: Text(deviceName),
          centerTitle: false,
          actions: const <Widget>[
            // IconButton(
            //   icon: const Icon(Icons.settings),
            //   tooltip: 'Settings',
            //   onPressed: () {
            //     ScaffoldMessenger.of(context).showSnackBar(
            //         const SnackBar(content: Text('This is a snackbar')));
            //   },
            // ),
          ]),
      body: SafeArea(
        child: Padding(
            padding: const EdgeInsets.only(bottom: 24.0, left: 24, right: 24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Title(
                    color: Colors.black,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        deviceName,
                        style: const TextStyle(
                            fontSize: 36, letterSpacing: -2.5, height: 1.1),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 18,
                  ),
                  Builder(builder: (context) {
                    if (isInfoLoaded) {
                      return Column(
                        children: [
                          Card.outlined(
                            clipBehavior: Clip.hardEdge,
                            child: InkWell(
                              onTap: () {
                                HapticFeedback.lightImpact();
                              },
                              child: Column(children: <Widget>[
                                ListTile(
                                  leading:
                                      Text(AppLocalizations.of(context)!.name,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: -0.5,
                                          )),
                                  title: Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      deviceInfo?['name'] ?? 'N/A',
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                              ]),
                            ),
                          ),
                          Card.outlined(
                            clipBehavior: Clip.hardEdge,
                            child: InkWell(
                              onTap: () {
                                HapticFeedback.lightImpact();
                              },
                              child: Column(children: <Widget>[
                                ListTile(
                                  leading: Text(
                                      AppLocalizations.of(context)!.location,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: -0.5,
                                      )),
                                  title: Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      deviceInfo?['location'] ?? 'N/A',
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                              ]),
                            ),
                          ),
                          Card.outlined(
                            clipBehavior: Clip.hardEdge,
                            child: InkWell(
                              onTap: () {
                                HapticFeedback.lightImpact();
                              },
                              child: Column(children: <Widget>[
                                ListTile(
                                  leading:
                                      Text(AppLocalizations.of(context)!.status,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: -0.5,
                                          )),
                                  title: Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      deviceInfo?['status'] ?? 'N/A',
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                              ]),
                            ),
                          ),
                          Card.outlined(
                            clipBehavior: Clip.hardEdge,
                            child: InkWell(
                              onTap: () {
                                HapticFeedback.lightImpact();
                              },
                              child: Column(children: <Widget>[
                                ListTile(
                                  leading:
                                      Text(AppLocalizations.of(context)!.uptime,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: -0.5,
                                          )),
                                  title: Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      deviceInfo?['uptime'] ?? 'N/A',
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                              ]),
                            ),
                          ),
                          if (_supportsAdvancedSettings &&
                              _deviceId != null &&
                              _deviceId!.isNotEmpty)
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: 12, bottom: 16),
                              child: FilledButton.icon(
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  Navigator.pushNamed(
                                    context,
                                    '/device/settings',
                                    arguments: DeviceSettingsArguments(
                                      deviceId: _deviceId!,
                                      deviceName:
                                          deviceInfo?['name'] ?? deviceName,
                                      deviceType: deviceInfo?['type'],
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.tune),
                                label: const Text('Adjust Device Settings'),
                              ),
                            ),
                          const Divider(),
                          Card.outlined(
                            clipBehavior: Clip.hardEdge,
                            child: Column(
                              children: <Widget>[
                                ListTile(
                                  titleAlignment: ListTileTitleAlignment.top,
                                  title: Text(
                                      AppLocalizations.of(context)!
                                          .recentActivities,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: -0.5,
                                      )),
                                  // trailing: Padding(
                                  //   padding: const EdgeInsets.only(bottom: 8, left: 8),
                                  //   child: IconButton(
                                  //     iconSize: 22,
                                  //     splashRadius: 22,
                                  //     padding: EdgeInsets.zero,
                                  //     constraints: const BoxConstraints(
                                  //       minHeight: 32,
                                  //       minWidth: 32,
                                  //     ),
                                  //     icon: const Icon(Icons.refresh),
                                  //     tooltip: AppLocalizations.of(context)!.refresh,
                                  //     onPressed: _deviceActivitiesLoading
                                  //         ? null
                                  //         : () {
                                  //             HapticFeedback.lightImpact();
                                  //             _handleDeviceActivityRefresh();
                                  //           },
                                  //   ),
                                  // ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 12),
                                  child: _buildDeviceActivityContent(context),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    } else {
                      return const SizedBox.shrink();
                    }
                  }),
                  // progress indicator, controlled by isDeviceStatusLoading
                  Builder(
                    builder: (context) {
                      if (isDeviceStatusLoading) {
                        return Padding(
                            padding: const EdgeInsets.only(top: 8, bottom: 8),
                            child: LinearProgressIndicator(
                              semanticsLabel:
                                  AppLocalizations.of(context)!.pleaseWait,
                            ));
                      } else {
                        return const SizedBox.shrink();
                      }
                    },
                  ),
                ],
              ),
            )),
      ),
    );
  }
}

class _DeviceActivityEntry extends StatelessWidget {
  const _DeviceActivityEntry({
    required this.activity,
    required this.formattedTime,
  });

  final ActivityItem activity;
  final String formattedTime;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accentColor =
        _deviceActivityPriorityColor(activity.priority, colorScheme);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: accentColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            _deviceActivityIcon(activity.type),
            color: accentColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                activity.title,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                ),
              ),
              if (activity.body.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  activity.body,
                  style: textTheme.bodyMedium?.copyWith(height: 1.3),
                ),
              ],
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 14,
                    color: colorScheme.outline,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    formattedTime,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

IconData _deviceActivityIcon(String type) {
  switch (type.toLowerCase()) {
    case 'alert':
      return Icons.warning_amber_rounded;
    case 'info':
      return Icons.info_outline;
    case 'system':
      return Icons.settings_outlined;
    default:
      return Icons.notifications_outlined;
  }
}

Color _deviceActivityPriorityColor(int priority, ColorScheme scheme) {
  if (priority >= 3) {
    return scheme.error;
  }
  if (priority == 2) {
    return scheme.primary;
  }
  return scheme.secondary;
}
