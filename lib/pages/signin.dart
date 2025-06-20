import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class LumiSigninScreen extends StatefulWidget {
  const LumiSigninScreen({super.key});

  @override
  State<LumiSigninScreen> createState() => _LumiSigninScreenState();
}

Future<UserCredential> signInWithGoogle() async {
  // Trigger the authentication flow
  final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

  // Obtain the auth details from the request
  final GoogleSignInAuthentication? googleAuth =
      await googleUser?.authentication;

  // Create a new credential
  final credential = GoogleAuthProvider.credential(
    accessToken: googleAuth?.accessToken,
    idToken: googleAuth?.idToken,
  );

  // Once signed in, return the UserCredential
  return await FirebaseAuth.instance.signInWithCredential(credential);
}

Future<UserCredential> signInWithApple() async {
  final appleProvider = AppleAuthProvider();
  appleProvider.addScope('email');
  appleProvider.addScope('name');
  if (kIsWeb) {
    return await FirebaseAuth.instance.signInWithPopup(appleProvider);
  } else {
    return await FirebaseAuth.instance.signInWithProvider(appleProvider);
  }
}


class _LumiSigninScreenState extends State<LumiSigninScreen> {
  @override
  Widget build(BuildContext context) {
    const String appTitle = 'Lumisafe';
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SafeArea(
              child: Padding(
            padding: const EdgeInsets.only(left: 32, right: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Title(
                  color: Colors.black,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 32),
                    child: Text(
                      AppLocalizations.of(context)!.signInContinue,
                      style: const TextStyle(
                          fontSize: 36, letterSpacing: -2, height: 1.2),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 12, bottom: 24.0),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    // const Text('Already have an account?'),
                    OutlinedButton(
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
                                    color: Theme.of(context).canvasColor,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(16),
                                      topRight: Radius.circular(16),
                                    ),
                                  ),

                                  // full height
                                  // height:
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        top: 12,
                                        left: 16,
                                        right: 16,
                                        bottom: 16),
                                    child: SignInScreen(
                                      providers: [
                                        EmailAuthProvider(),
                                      ],
                                      actions: [
                                        AuthStateChangeAction<SignedIn>(
                                          (context, state) {
                                            Navigator.pop(context);
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              ],
                            );
                          },
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.blue[900],
                        textStyle: const TextStyle(color: Colors.white),
                        side: const BorderSide(
                          color: Colors.white,
                          width: 0.0,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          const Icon(
                            Icons.email,
                            color: Colors.white,
                          ),
                          const Padding(padding: EdgeInsets.only(left: 8)),
                          Text(AppLocalizations.of(context)!.continueWithEmail,
                              style: const TextStyle(color: Colors.white)),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        signInWithGoogle();
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          const Image(
                            image: AssetImage('assets/logos/google.png'),
                            width: 20,
                            height: 20,
                          ),
                          const Padding(padding: EdgeInsets.only(left: 8)),
                          Text(
                              AppLocalizations.of(context)!.continueWithGoogle),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        signInWithApple();
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          const Image(
                            image: AssetImage('assets/logos/apple_black.png'),
                            width: 18,
                            height: 18,
                          ),
                          const Padding(padding: EdgeInsets.only(left: 8)),
                          Text(AppLocalizations.of(context)!.continueWithApple),
                        ],
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 24),
                ),
              ],
            ),
          ));
        } else {
          // pop up a dialog and redirect to the dashboard
          Navigator.pop(context);
          return AlertDialog(
            title: Text(AppLocalizations.of(context)!.alreadySignedIn),
            content: Text(
                AppLocalizations.of(context)!.alreadySignedInDesc),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(AppLocalizations.of(context)!.closeBtn),
              ),
            ],
          );
        }
      },
    );
  }
}
