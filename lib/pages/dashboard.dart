import 'package:flutter/material.dart';
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    const String appTitle = 'Lumisafe';
    return MaterialApp(
      title: appTitle,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: <Widget>[
                Title(
                  color: Colors.black,
                  child: const Padding(
                    padding: EdgeInsets.only(top: 32),
                    child: Text(
                      'Good Morning, \nJun!',
                      style: TextStyle(fontSize: 45, letterSpacing: -1, height: 1.2),
                    ),
                  ),
                ),
                FilledButton(onPressed: () {
                  Navigator.pushNamed(context, '/devices');
                }, child: const Text('View Devices')),
              ],
            )

          ),
        ),
      ),
    );
  }
}
