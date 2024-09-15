import 'package:flutter/material.dart';

class DeviceScreen extends StatefulWidget {
  const DeviceScreen({super.key});

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  @override
  Widget build(BuildContext context) {
    const String appTitle = 'Lumisafe';
    return MaterialApp(
      title: appTitle,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Title(
              color: Colors.black,
              child: const Padding(
                padding: EdgeInsets.only(top: 32),
                child: Text(
                  'Devices',
                  style: TextStyle(fontSize: 45, letterSpacing: -1, height: 1.2),
                ),
              ),
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.pop(context);
            print("PRESSED");
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
