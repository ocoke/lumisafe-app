import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart';

class SigninScreen extends StatefulWidget {
  const SigninScreen({super.key});

  @override
  State<SigninScreen> createState() => _SigninScreenState();
}

class _SigninScreenState extends State<SigninScreen> {
  @override
  Widget build(BuildContext context) {
    const String appTitle = 'Lumisafe';
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SignInScreen(
            providers: [
              EmailAuthProvider(),
            ],

          );
        } else {
          // pop up a dialog and redirect to the dashboard
          return AlertDialog(
            title: const Text('Already signed in'),
            content: const Text('You are already signed in with your Lumisafe account.'),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/dashboard');
                },
                child: const Text('OK'),
              ),
            ],
          );
        }
      },
    );
    // return SignInScreen(
    //   providers: [
    //     EmailAuthProvider(),
    //   ],
    // );
    // return MaterialApp(
    //   title: appTitle,
    //   home: Scaffold(
    //     body: SafeArea(
    //       child: Padding(
    //         padding: const EdgeInsets.all(24.0),
    //         child: Title(
    //           color: Colors.black,
    //           child: const Padding(
    //             padding: EdgeInsets.only(top: 32),
    //             child: Text(
    //               'Sign in',
    //               style: TextStyle(fontSize: 45, letterSpacing: -1, height: 1.2),
    //             ),
    //           ),
    //         ),
    //       ),
    //     ),
    //   ),
    // );
  }
}
