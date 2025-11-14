import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lumisafe_app/l10n/app_localizations.dart';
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

  // List<WiFiAccessPoint> accessPoints = [];

  @override
  void initState() {
    super.initState();
    // _startListeningToScannedResults();
    // _getScannedResults();
  }

  @override
  void dispose() {
    super.dispose();
    // subscription?.cancel();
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
                const SizedBox(height: 16),
                const Text(
                    "To set up Lumisafe device with Wi-Fi, please connect to the device's Wi-Fi network in Settings, then return to this page to continue.",
                    style: TextStyle(
                      fontSize: 16,
                    )),
                const SizedBox(height: 12),
                Image.asset("assets/images/connect_wifi.png"),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FilledButton(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.pushNamed(context, '/setup/inputWifi');
                        },
                        child: Text(AppLocalizations.of(context)!.continueBtn))
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
