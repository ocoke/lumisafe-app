import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../types.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/services.dart';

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

  List<String> locations = [
    'Default',
  ];

  String? selectedLocation;
  String? deviceName;

  @override
  void initState() {
    super.initState();

    // Add this flag to track mounted state
    bool isScreenMounted = true;

    Future.delayed(Duration.zero, () async {
      if (!mounted) {
        return; // Check if widget is still mounted before proceeding
      }

      final args =
          ModalRoute.of(context)!.settings.arguments as DetailArguments;

      final deviceId = args.deviceId.toLowerCase();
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
              content: Text(
                  AppLocalizations.of(context)!.signInOrVerifyToContinue),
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
            content: Text(
                AppLocalizations.of(context)!.unableToFetchDevice),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(AppLocalizations.of(context)!.closeBtn),
              ),
            ],
          ),
        );
        print('Error fetching device status: $e');
      } finally {
        if (!mounted) return;
        setState(() {
          isDeviceStatusLoading = false;
        });
      }
    });
  }

// Add dispose method
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as DetailArguments;
    final deviceId = args.deviceId.toLowerCase();
    final deviceName = args.deviceName;
    return Scaffold(
      appBar: AppBar(
          // title: Text(deviceName),
          centerTitle: false,
          actions: <Widget>[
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
                              onTap: () { HapticFeedback.lightImpact(); },
                              child: Column(children: <Widget>[
                                ListTile(
                                  leading: Text(AppLocalizations.of(context)!.name,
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
                              onTap: () { HapticFeedback.lightImpact(); },
                              child: Column(children: <Widget>[
                                ListTile(
                                  leading: Text(AppLocalizations.of(context)!.location,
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
                              onTap: () { HapticFeedback.lightImpact(); },
                              child: Column(children: <Widget>[
                                ListTile(
                                  leading: Text(AppLocalizations.of(context)!.status,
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
                              onTap: () { HapticFeedback.lightImpact(); },
                              child: Column(children: <Widget>[
                                ListTile(
                                  leading: Text(AppLocalizations.of(context)!.uptime,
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
                          const Divider(),
                          Card.outlined(
                            clipBehavior: Clip.hardEdge,
                            child: InkWell(
                              onTap: () { HapticFeedback.lightImpact(); },
                              child: Column(children: <Widget>[
                                ListTile(
                                  // minTileHeight: 120,
                                  titleAlignment: ListTileTitleAlignment.top,
                                  title: Text(AppLocalizations.of(context)!.recentActivities,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: -0.5,
                                      )),
                                ),
                                const Card.filled(
                                    // child: Text("a"),
                                    )
                              ]),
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
                              semanticsLabel: AppLocalizations.of(context)!.pleaseWait,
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
