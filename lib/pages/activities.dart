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
              child: Text(
                AppLocalizations.of(context)!.activities,
                style: const TextStyle(
                    fontSize: 45,
                    letterSpacing: -2,
                    height: 1.2,
                    fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
