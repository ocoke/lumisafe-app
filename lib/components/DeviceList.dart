import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lumisafe_app/components/HomeCard.dart';
import 'package:lumisafe_app/types.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:lumisafe_app/l10n/app_localizations.dart';

enum DeviceListViewType { grid, list }

class DeviceList extends StatefulWidget {
  final DeviceListViewType viewType;

  const DeviceList({super.key, this.viewType = DeviceListViewType.list});

  @override
  State<DeviceList> createState() => _DeviceListState();
}

class _DeviceListState extends State<DeviceList> {
  final FirebaseFirestore db = FirebaseFirestore.instance;
  final SharedPreferencesAsync asyncPrefs = SharedPreferencesAsync();

  bool isLoading = true;
  bool isRefreshing = false;
  List<Map<String, dynamic>> deviceList = [];
  Map<String, List<Map<String, dynamic>>> devicesByLocation = {};

  @override
  void initState() {
    super.initState();
    fetchDevices();
  }

  Future<void> fetchDevices({bool fromRefresh = false}) async {
    final FirebaseAuth auth = FirebaseAuth.instance;
    final user = auth.currentUser;

    if (fromRefresh && isRefreshing) {
      return;
    }

    if (user == null) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        isRefreshing = false;
      });
      return;
    }

    if (fromRefresh) {
      if (!mounted) return;
      setState(() {
        isRefreshing = true;
      });
    }

    final uid = user.uid;
    final String? deviceListLocal =
        fromRefresh ? null : await asyncPrefs.getString('deviceListCache-$uid');
    List<String> deviceIds = [];

    try {
      if (deviceListLocal == null) {
        // No cache found, fetch from database
        final userDoc = await db.collection('users').doc(uid).get();

        if (!userDoc.exists ||
            userDoc.data() == null ||
            userDoc.data()!['devices'] == null) {
          setState(() {
            isLoading = false;
          });
          return;
        }

        deviceIds = List<String>.from(userDoc.data()!['devices']);
        await asyncPrefs.setString(
            'deviceListCache-$uid', jsonEncode(deviceIds));
      } else {
        // Use cached data and update in background
        deviceIds = List<String>.from(jsonDecode(deviceListLocal));

        // Update cache in background
        final userDoc = await db.collection('users').doc(uid).get();
        if (userDoc.exists && userDoc.data()?['devices'] != null) {
          await asyncPrefs.setString(
              'deviceListCache-$uid', jsonEncode(userDoc.data()!['devices']));
        }
      }

      List<Map<String, dynamic>> devices = [];

      for (var deviceId in deviceIds) {
        final String? deviceRefLocal = fromRefresh
            ? null
            : await asyncPrefs.getString('deviceRefCache-$deviceId');
        Map<String, dynamic> deviceData;

        if (deviceRefLocal == null) {
          // Fetch from Firestore
          final deviceDoc = await db.collection('devices').doc(deviceId).get();
          if (!deviceDoc.exists || deviceDoc.data() == null) continue;

          deviceData = deviceDoc.data()!;

          // Cache the device data
          final encodableData = Map<String, dynamic>.from(deviceData)
            ..updateAll((key, value) =>
                value is Timestamp ? value.toDate().toIso8601String() : value);

          await asyncPrefs.setString(
              'deviceRefCache-$deviceId', jsonEncode(encodableData));
        } else {
          // Use cached data
          deviceData = jsonDecode(deviceRefLocal);
          deviceData = Map<String, dynamic>.from(deviceData)
            ..updateAll((key, value) {
              if (value is String && DateTime.tryParse(value) != null) {
                return DateTime.parse(value);
              }
              return value;
            });
          final deviceDoc = await db.collection('devices').doc(deviceId).get();
          if (!deviceDoc.exists || deviceDoc.data() == null) continue;

          deviceData = deviceDoc.data()!;

          // Cache the device data
          final encodableData = Map<String, dynamic>.from(deviceData)
            ..updateAll((key, value) =>
                value is Timestamp ? value.toDate().toIso8601String() : value);

          await asyncPrefs.setString(
              'deviceRefCache-$deviceId', jsonEncode(encodableData));
        }

        devices.add(deviceData);
      }

      // Group devices by location if needed
      if (widget.viewType == DeviceListViewType.grid) {
        Map<String, List<Map<String, dynamic>>> grouped = {};
        for (var device in devices) {
          String location = device['location'] ?? 'Default';
          grouped.putIfAbsent(location, () => []).add(device);
        }

        setState(() {
          devicesByLocation = grouped;
          deviceList = devices;
          if (!fromRefresh) {
            isLoading = false;
          }
        });
      } else {
        setState(() {
          deviceList = devices;
          if (!fromRefresh) {
            isLoading = false;
          }
        });
      }
    } catch (e) {
      print('Error fetching devices: $e');
      setState(() {
        if (!fromRefresh) {
          isLoading = false;
        }
      });
    } finally {
      if (fromRefresh && mounted) {
        setState(() {
          isRefreshing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      if (widget.viewType == DeviceListViewType.list) {
        return const Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 4),
                  LinearProgressIndicator(minHeight: 4),
                ],
              ),
            ),
          ),
        );
      }
      return const SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 4),
            LinearProgressIndicator(minHeight: 4),
          ],
        ),
      );
    }

    if (deviceList.isEmpty) {
      if (widget.viewType == DeviceListViewType.grid) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(AppLocalizations.of(context)!.noDevicesFound,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
          ),
        );
      }

      return Expanded(
        child: RefreshIndicator(
          onRefresh: () => fetchDevices(fromRefresh: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Center(
                  child: Text(
                    AppLocalizations.of(context)!.noDevicesFound,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (widget.viewType == DeviceListViewType.grid) {
      return _buildGridView();
    }

    return _buildListView();
  }

  Widget _buildGridView() {
    List<Widget> locationSections = [];

    devicesByLocation.forEach((location, devices) {
      locationSections.add(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 18, bottom: 12),
              child: Text(
                location,
                style: const TextStyle(
                  fontSize: 24,
                  letterSpacing: -1.2,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.26 / 1,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              scrollDirection: Axis.vertical,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: devices.length,
              itemBuilder: (context, index) {
                final device = devices[index];
                return HomeCard(
                  icon: Icons.device_hub,
                  title: device['name'] ??
                      AppLocalizations.of(context)!.unnamedDevice,
                  subTitle: device['activated'] == true
                      ? AppLocalizations.of(context)!.active
                      : AppLocalizations.of(context)!.inactive,
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/details',
                      arguments:
                          DetailArguments(device['deviceId'], device['name']),
                    );
                  },
                );
              },
            ),
          ],
        ),
      );
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: locationSections,
    );
  }

  Widget _buildListView() {
    return Expanded(
      child: RefreshIndicator(
        onRefresh: () => fetchDevices(fromRefresh: true),
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: deviceList.length,
          itemBuilder: (context, index) {
            final device = deviceList[index];
            return Card(
              elevation: 0,
              clipBehavior: Clip.hardEdge,
              child: InkWell(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  Navigator.pushNamed(
                    context,
                    '/details',
                    arguments:
                        DetailArguments(device['deviceId'], device['name']),
                  );
                },
                child: ListTile(
                  title: Text(
                      device['name'] ??
                          AppLocalizations.of(context)!.unnamedDevice,
                      style: const TextStyle(fontWeight: FontWeight.w500)),
                  subtitle: Text(device['location'] ??
                      AppLocalizations.of(context)!.unknownLocation),
                  trailing: const Icon(Icons.more_vert),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
