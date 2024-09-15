import 'package:flutter/material.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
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
                  'Account',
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
