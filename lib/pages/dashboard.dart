import 'package:flutter/material.dart';
import 'package:lumisafe_app/pages/signin.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:lumisafe_app/components/HomeCard.dart';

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
                        child: const Padding(
                          padding: EdgeInsets.only(top: 32),
                          child: Text(
                            'Lumisafe',
                            style: TextStyle(
                                fontSize: 45, letterSpacing: -2, height: 1.2),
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
                                title: Text('Welcome to Lumisafe!',
                                    style: TextStyle(
                                      letterSpacing: -0.5,
                                    )),
                                subtitle: Padding(
                                    padding: EdgeInsets.only(top: 4),
                                    child: Text(
                                        'Sign in to view your devices and activities.',
                                        style: TextStyle(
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
                                    child: const Text('Sign in',
                                        style: TextStyle(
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
                  padding: const EdgeInsets.only(top:24.0, left: 16, right: 16),
                  child: Column(
                    children: <Widget>[
                      Title(
                        color: Colors.black,
                        child: const Padding(
                          padding: EdgeInsets.only(top: 32),
                          child: Text(
                            'Lumisafe',
                            style: TextStyle(
                                fontSize: 45, letterSpacing: -2, height: 1.2),
                          ),
                        ),
                      ),
                      HomeCard(icon: Icons.device_hub, title: "Your device", subTitle: "Default", onPressed: (){
                      }),
                    ],
                  )),
            ),
          );
        }
      },
    );
  }
}
