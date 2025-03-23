import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:lumisafe_app/types.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:wifi_iot/wifi_iot.dart';
import 'package:wifi_scan/wifi_scan.dart';

class SetupConnectWifiScreen extends StatefulWidget {
  const SetupConnectWifiScreen({super.key});

  @override
  State<SetupConnectWifiScreen> createState() => _SetupConnectWifiScreenState();
}


class _SetupConnectWifiScreenState extends State<SetupConnectWifiScreen> {
  final db = FirebaseFirestore.instance;


  List<String> securityList = [
    'WEP',
    'WPA',
    'WPA2',
  ];

  String WiFiSSID = "";
  String WiFiPassword = "";
  String WiFiSecurity = "WPA2";

  bool isDeviceConfigured = false;
  bool isErrorOccurred = false;

  // List<WiFiAccessPoint> accessPoints = [];

  Future<void> _configureDevice() async {
    // configure the device
    setState(() {
      isDeviceConfigured = false;
    });
      try {
        print(WiFiSSID);
        print(WiFiPassword);
        final url = Uri.parse('http://192.168.4.1:5000/configure_wifi');
        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'ssid': WiFiSSID, 'password': WiFiPassword}),
        ).timeout(const Duration(seconds: 120)); // Timeout due to AP shutdown

        if (response.statusCode == 200) {
          setState(() {
            isDeviceConfigured = true;
            isErrorOccurred = false;
          });
          // Show: "Pi is connecting. Please reconnect to your Wi-Fi."
        } else {
          setState(() {
            isDeviceConfigured = false;
            isErrorOccurred = true;
          });
          // Show error
          print('Request failed with status: ${response.body}.');
        }
      } catch (e) {
        print('Request sent, Pi may have switched networks: $e');
        setState(() {
          isDeviceConfigured = false;
          isErrorOccurred = true;
        });
        // Show: "Pi is connecting. Please reconnect to your Wi-Fi."
      }
  }

  @override
  void initState() {
    super.initState();


    // _startListeningToScannedResults();
    // _getScannedResults();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments as SetupWifiArguments;
    setState(() {
      WiFiSSID = args.wifiSSID;
      WiFiPassword = args.wifiPassword;
      WiFiSecurity = args.wifiSecurity;
      isDeviceConfigured = false;
    });
    _configureDevice();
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
                      isDeviceConfigured ? "Device Configured" : (isErrorOccurred ? "An Error Occurred" : "Configuring Device"),
                      style: const TextStyle(
                          fontSize: 36, letterSpacing: -2.5, height: 1.1),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 18,
                ),
                // progress indicator, controlled by isDeviceStatusLoading
                const SizedBox(height: 16),
                Text(isDeviceConfigured ? "The device Wi-Fi has been successfully configured. " : (isErrorOccurred ? "An error occurred while trying to connect to the device and configure the Wi-Fi network. Please try again later." : "Please stay closed with the device and stay connected to its Wi-Fi network while we try to configure it."),
                    style: const TextStyle(
                      fontSize: 16,
                    )
                ),
                const SizedBox(height: 72),

                Builder(builder: (context) {
                  if (!isDeviceConfigured) {
                    if (isErrorOccurred) {
                      return Center(child: SizedBox(height: 72, width: 72, child: Icon(Icons.close, size: 72, color: Theme.of(context).primaryColor)),);
                    } else {
                      return const Center(child: SizedBox(height: 72, width: 72, child: CircularProgressIndicator(),),);
                    }
                  } else {
                    return Center(child: SizedBox(height: 72, width: 72, child: Icon(Icons.check, size: 72, color: Theme.of(context).primaryColor)),);
                  }
                }),
                const SizedBox(height: 96),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FilledButton(onPressed: isDeviceConfigured ? (){
                        HapticFeedback.lightImpact();
                        Navigator.pushNamedAndRemoveUntil(context, '/home', (Route<dynamic> route) => false);
                    } : null, child: Text(AppLocalizations.of(context)!.continueBtn),)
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