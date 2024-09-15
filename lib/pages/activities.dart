import 'package:flutter/material.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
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
                  'Activities',
                  style: TextStyle(fontSize: 45, letterSpacing: -1, height: 1.2),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
