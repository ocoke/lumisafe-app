import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';
import 'account.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import '../firebase_options.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    const String appTitle = 'Lumisafe';
    // get the user's display name
    // if user is not signed in, display the introduction
    // if user is signed in, display the dashboard

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return MaterialApp(
            title: appTitle,
            home: Scaffold(
              body: SafeArea(
                child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Title(
                          color: Colors.black,
                          child: const Padding(
                            padding: EdgeInsets.only(top: 32),
                            child: Text(
                              'Lumisafe',
                              style: TextStyle(
                                  fontSize: 45, letterSpacing: -1, height: 1.2),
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
                                const ListTile(
                                  title: Text('Welcome to Lumisafe!'),
                                  subtitle: Padding(
                                      padding: EdgeInsets.only(top: 4),
                                      child: Text(
                                          'Sign in to view your devices and activities.')),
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
                                            return Wrap(children: [
                                              Container(
                                                height: 600,
                                                width: double.infinity,
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .canvasColor,
                                                  borderRadius:
                                                  const BorderRadius.only(
                                                    topLeft: Radius.circular(16),
                                                    topRight: Radius.circular(16),
                                                  ),
                                                ),

                                                // full height
                                                // height:
                                                child: Padding(
                                                  padding:
                                                  const EdgeInsets.only(top: 12 ,left: 16, right: 16, bottom: 16),
                                                  child: SignInScreen(
                                                    providers: [
                                                      EmailAuthProvider(),
                                                    ],
                                                    actions: [
                                                      AuthStateChangeAction<
                                                          SignedIn>(
                                                            (context, state) {
                                                          Navigator.pop(context);
                                                        },
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              )
                                            ],);
                                          },
                                        );
                                      },
                                      child: const Text('Sign in'),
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
            ),
          );
        } else {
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
                              'Lumisafe',
                              style: TextStyle(
                                  fontSize: 45, letterSpacing: -1, height: 1.2),
                            ),
                          ),
                        ),
                      ],
                    )),
              ),
            ),
          );
        }
      },
    );
  }
}
