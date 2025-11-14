import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lumisafe_app/l10n/app_localizations.dart';
import 'package:wifi_iot/wifi_iot.dart';
import 'package:wifi_scan/wifi_scan.dart';

import '../../types.dart';

class SetupInputWifiScreen extends StatefulWidget {
  const SetupInputWifiScreen({super.key});

  @override
  State<SetupInputWifiScreen> createState() => _SetupInputWifiScreenState();
}

class _SetupInputWifiScreenState extends State<SetupInputWifiScreen> {
  final db = FirebaseFirestore.instance;

  bool isDeviceStatusLoading = false;
  bool isDeviceLocked = false;
  String deviceOwner = "";

  List<String> securityList = [
    'WEP',
    'WPA',
    'WPA2',
  ];

  String WiFiSSID = "";
  String WiFiPassword = "";
  String WiFiSecurity = "WPA2";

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
                  child: const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text(
                      'Wi-Fi Information',
                      style: TextStyle(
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
                    "Lumisafe devices required a Wi-Fi connection to push notifications, sync data, and update firmware. Your data is secure and sensor data is 100% local processed. Please provide your Wi-Fi credentials to continue.",
                    style: TextStyle(
                      fontSize: 16,
                    )),
                const SizedBox(height: 32),
                TextField(
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Wi-Fi SSID',
                  ),
                  // disabled is true by default
                  // placeholder = device name
                  // controller: TextEditingController(text: "Lumisafe Device"),
                  onChanged: (value) {
                    setState(() {
                      WiFiSSID = value;
                    });
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Wi-Fi Security',
                  ),
                  items: [
                    ...securityList.map((wifiSecurityItem) {
                      {
                        return DropdownMenuItem<String>(
                          value: wifiSecurityItem,
                          child: Text(wifiSecurityItem),
                        );
                      }
                    })
                  ],
                  value: WiFiSecurity,
                  onChanged: (newValue) {
                    setState(() {
                      WiFiSecurity = newValue!;
                    });
                  },
                  style: Theme.of(context).textTheme.bodyLarge,
                  dropdownColor: Theme.of(context).colorScheme.surface,
                  iconEnabledColor: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Wi-Fi Password',
                  ),
                  // disabled is true by default
                  // placeholder = device name
                  // controller: TextEditingController(text: "Lumisafe Device"),
                  onChanged: (value) {
                    setState(() {
                      WiFiPassword = value;
                    });
                  },
                ),

                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FilledButton(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.pushNamed(context, '/setup/connectWifi',
                              arguments: SetupWifiArguments(
                                  WiFiSSID, WiFiPassword, WiFiSecurity));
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
