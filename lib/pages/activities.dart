import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Title(
            color: Colors.black,
            child: Padding(
              padding: const EdgeInsets.only(top: 32),
              child: Transform(
                transform: Matrix4.identity()..scale(1.0, 0.94), // Scale Y-axis to 0.94
                alignment: Alignment.center, // Ensures scaling happens from the center
                child: Text(
                  AppLocalizations.of(context)!.activities,
                  style: const TextStyle(
                    fontSize: 45,
                    letterSpacing: -3,
                    height: 1.2,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
