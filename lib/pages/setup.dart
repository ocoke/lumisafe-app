import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:wifi_iot/wifi_iot.dart';
import 'package:wifi_scan/wifi_scan.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}


class _SetupScreenState extends State<SetupScreen> {
  final db = FirebaseFirestore.instance;

  bool isDeviceStatusLoading = false;
  bool isDeviceLocked = false;
  String deviceOwner = "";

  List<String> locations = [
    'Default',
  ];

  String? selectedLocation;
  String? deviceName;

  List<WiFiAccessPoint> accessPoints = [];

  @override
  void initState() {
    super.initState();
    _startListeningToScannedResults();
    // _getScannedResults();
  }

  @override
  void dispose() {
    super.dispose();
    subscription?.cancel();
  }

  void _startScan() async {
    // check platform support and necessary requirements
    final can = await WiFiScan.instance.canStartScan(askPermissions: true);
    switch(can) {
      case CanStartScan.yes:
      // start full scan async-ly
        final isScanning = await WiFiScan.instance.startScan();
        //...
        break;
    // ... handle other cases of CanStartScan values
      case CanStartScan.notSupported:
        // TODO: Handle this case.
      case CanStartScan.noLocationPermissionRequired:
        // TODO: Handle this case.
      case CanStartScan.noLocationPermissionDenied:
        // TODO: Handle this case.
      case CanStartScan.noLocationPermissionUpgradeAccuracy:
        // TODO: Handle this case.
      case CanStartScan.noLocationServiceDisabled:
        // TODO: Handle this case.
      case CanStartScan.failed:
        // TODO: Handle this case.
    }
  }

  void _getScannedResults() async {
    // check platform support and necessary requirements
    final can = await WiFiScan.instance.canGetScannedResults(askPermissions: true);
    switch(can) {
      case CanGetScannedResults.yes:
      // get scanned results
        final _accessPoints = await WiFiScan.instance.getScannedResults();
        setState(() {
          accessPoints = _accessPoints;

        });
        // ...
        break;
    // ... handle other cases of CanGetScannedResults values
      case CanGetScannedResults.notSupported:
        // TODO: Handle this case.
      case CanGetScannedResults.noLocationPermissionRequired:
        // TODO: Handle this case.
      case CanGetScannedResults.noLocationPermissionDenied:
        // TODO: Handle this case.
      case CanGetScannedResults.noLocationPermissionUpgradeAccuracy:
        // TODO: Handle this case.
      case CanGetScannedResults.noLocationServiceDisabled:
        // TODO: Handle this case.
    }
  }
  StreamSubscription<List<WiFiAccessPoint>>? subscription;

  void _startListeningToScannedResults() async {
    // check platform support and necessary requirements
    final can = await WiFiScan.instance.canGetScannedResults(askPermissions: true);
    switch(can) {
      case CanGetScannedResults.yes:
      // listen to onScannedResultsAvailable stream
        subscription = WiFiScan.instance.onScannedResultsAvailable.listen((results) {
          // update accessPoints
          setState(() => accessPoints = results);
          print(results);
        });
        // ...
        break;
    // ... handle other cases of CanGetScannedResults values
      case CanGetScannedResults.notSupported:
        // TODO: Handle this case.
      case CanGetScannedResults.noLocationPermissionRequired:
        // TODO: Handle this case.
      case CanGetScannedResults.noLocationPermissionDenied:
        // TODO: Handle this case.
      case CanGetScannedResults.noLocationPermissionUpgradeAccuracy:
        // TODO: Handle this case.
      case CanGetScannedResults.noLocationServiceDisabled:
        // TODO: Handle this case.
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // title: Text(deviceName),
        centerTitle: false,
        // actions: <Widget>[
        //   IconButton(
        //     icon: const Icon(Icons.settings),
        //     tooltip: 'Settings',
        //     onPressed: () {
        //       ScaffoldMessenger.of(context).showSnackBar(
        //           const SnackBar(content: Text('This is a snackbar')));
        //     },
        //   ),
        // ]
      ),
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
                      AppLocalizations.of(context)!.setupWithWifi,
                      style: const TextStyle(
                          fontSize: 36, letterSpacing: -2.5, height: 1.1),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 18,
                ),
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
                const SizedBox(height: 20),
                Text(
                  'Available WiFi Networks:',
                  style: TextStyle(fontSize: 18),
                ),
                ListView.builder(
                  shrinkWrap: true,
                  itemCount: accessPoints.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(accessPoints[index].ssid ?? 'Unknown SSID'),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}