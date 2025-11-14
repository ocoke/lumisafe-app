import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lumisafe_app/pages/signin.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:lumisafe_app/components/HomeCard.dart';
import 'package:lumisafe_app/types.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lumisafe_app/components/DeviceList.dart';
import 'package:lumisafe_app/l10n/app_localizations.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    // get the user's display name
    // if user is not signed in, display the introduction
    // if user is signed in, display the dashboard

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            body: SafeArea(
              child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Title(
                        color: Colors.black,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 32),
                          child: Transform(
                            transform: Matrix4.identity()
                              ..scale(1.0, 0.94), // Scale Y-axis to 0.94
                            alignment: Alignment
                                .center, // Ensures scaling happens from the center
                            child: const Text(
                              'Lumisafe',
                              style: TextStyle(
                                fontSize: 45,
                                letterSpacing: -3,
                                height: 1.2,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // a card
                      Padding(
                        padding: const EdgeInsets.only(top: 24.0),
                        child: Card(
                          elevation: 0,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              ListTile(
                                title: Text(
                                    AppLocalizations.of(context)!
                                        .welcomeToLumisafe,
                                    style: const TextStyle(
                                      letterSpacing: -0.5,
                                      fontWeight: FontWeight.w500,
                                    )),
                                subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                        AppLocalizations.of(context)!
                                            .signinToView,
                                        style: const TextStyle(
                                          letterSpacing: -0.3,
                                        ))),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: <Widget>[
                                  const SizedBox(width: 8),
                                  TextButton(
                                    onPressed: () {
                                      showModalBottomSheet<void>(
                                        // isScrollControlled: true,
                                        useSafeArea: true,
                                        context: context,
                                        isScrollControlled: true,
                                        builder: (BuildContext context) {
                                          return Wrap(
                                            children: [
                                              Container(
                                                height: 600,
                                                width: double.infinity,
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .canvasColor,
                                                  borderRadius:
                                                      const BorderRadius.only(
                                                    topLeft:
                                                        Radius.circular(16),
                                                    topRight:
                                                        Radius.circular(16),
                                                  ),
                                                ),

                                                // full height
                                                // height:
                                                child: const Padding(
                                                  padding: EdgeInsets.only(
                                                      top: 12,
                                                      left: 4,
                                                      right: 4,
                                                      bottom: 16),
                                                  child: LumiSigninScreen(),
                                                ),
                                              )
                                            ],
                                          );
                                        },
                                      );
                                    },
                                    child: Text(
                                        AppLocalizations.of(context)!.signin,
                                        style: const TextStyle(
                                          letterSpacing: 0,
                                        )),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )),
            ),
          );
        } else {
          return Scaffold(
            body: SafeArea(
              child: Padding(
                  padding:
                      const EdgeInsets.only(top: 24.0, left: 16, right: 16),
                  child: ListView(
                    // crossAxisAlignment: CrossAxisAlignment.start,
                    // mainAxisAlignment: MainAxisAlignment.start,
                    scrollDirection: Axis.vertical,
                    shrinkWrap: true,
                    children: <Widget>[
                      Title(
                        color: Colors.black,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 32),
                          child: Transform(
                            transform: Matrix4.identity()
                              ..scale(1.0, 0.94), // Scale Y-axis to 0.94
                            alignment: Alignment
                                .center, // Ensures scaling happens from the center
                            child: const Text(
                              'Lumisafe',
                              style: TextStyle(
                                fontSize: 45,
                                letterSpacing: -3,
                                height: 1.2,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const DeviceList(viewType: DeviceListViewType.grid),
                      const SizedBox(height: 36),
                    ],
                  )),
            ),
          );
        }
      },
    );
  }
}
