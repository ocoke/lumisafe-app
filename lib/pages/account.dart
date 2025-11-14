import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:lumisafe_app/pages/signin.dart';
import 'package:lumisafe_app/l10n/app_localizations.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class AccountArguments {
  final String action;

  AccountArguments(this.action);
}

class _AccountScreenState extends State<AccountScreen> {
  bool _emailVerificationSheetShown = false;

  @override
  Widget build(BuildContext context) {
    // final args = ModalRoute.of(context)!.settings.arguments;
    sendEmailVerificationSheetBuilder(BuildContext context) {
      return Wrap(children: [
        Container(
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
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context)!.verifyEmail,
                  style: const TextStyle(
                    fontSize: 24,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context)!.verifyEmailDescription,
                  style: const TextStyle(
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    OutlinedButton(
                      // elevation: 0,
                      onPressed: () async {
                        bool sendingEmailError = false;
                        Navigator.pop(context);
                        await FirebaseAuth.instance.currentUser!
                            .sendEmailVerification()
                            .catchError((error) {
                          setState(() {
                            sendingEmailError = true;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  '${AppLocalizations.of(context)!.emailResentError} (${error.toString()})'),
                              action: SnackBarAction(
                                label: AppLocalizations.of(context)!.dismiss,
                                onPressed: () {
                                  // Code to execute.
                                },
                              ),
                            ),
                          );
                        });
                        // Navigator.pop(context);
                        if (sendingEmailError == false) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  AppLocalizations.of(context)!.emailResent),
                              action: SnackBarAction(
                                label: AppLocalizations.of(context)!.dismiss,
                                onPressed: () {
                                  // Code to execute.
                                },
                              ),
                            ),
                          );
                        }
                      },
                      child: Text(AppLocalizations.of(context)!.resendEmail),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                        onPressed: () async {
                          // reload state
                          await FirebaseAuth.instance.currentUser?.reload();
                          Navigator.pop(context);
                        },
                        child: Text(AppLocalizations.of(context)!.refresh)),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ]);
    }

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const LumiSigninScreen();
        } else {
          FirebaseAuth.instance.userChanges().listen((User? user) {
            if (user != null) {
              // if the user's display name is null, update it
              if (user.displayName == null) {
                user.updateProfile(displayName: user.email!.split('@')[0]);
              }
              if (!user.emailVerified && !_emailVerificationSheetShown) {
                setState(() {
                  _emailVerificationSheetShown = true;
                });
                // user.sendEmailVerification();
                showModalBottomSheet<void>(
                  // isScrollControlled: true,
                  useSafeArea: true,
                  context: context,
                  builder: sendEmailVerificationSheetBuilder,
                );
              }
            }
          });

          // pop up a dialog and redirect to the dashboard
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
                          padding: const EdgeInsets.only(top: 32, bottom: 16),
                          child: Transform(
                            transform: Matrix4.identity()
                              ..scale(1.0, 0.94), // Scale Y-axis to 0.94
                            alignment: Alignment
                                .center, // Ensures scaling happens from the center
                            child: Text(
                              AppLocalizations.of(context)!.account,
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
                      // display user info, email, display name, etc.
                      Card(
                        elevation: 0,
                        child: SizedBox(
                          width: double.infinity,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              // mainAxisSize: MainAxisSize.,

                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 16),
                                Text(
                                  '${snapshot.data!.displayName}',
                                  // User name
                                  style: const TextStyle(
                                    fontSize: 24,
                                    letterSpacing: -0.6,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                TextButton(
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero, // Remove padding
                                    minimumSize: const Size(
                                        0, 0), // Remove the minimum button size
                                    tapTargetSize: MaterialTapTargetSize
                                        .shrinkWrap, // Shrink the tap target size
                                  ),
                                  onPressed: () {
                                    if (!snapshot.data!.emailVerified) {
                                      showModalBottomSheet<void>(
                                        // isScrollControlled: true,
                                        useSafeArea: true,
                                        context: context,
                                        builder:
                                            sendEmailVerificationSheetBuilder,
                                      );
                                    }
                                  },
                                  child: Text(
                                    '${snapshot.data!.email} ${snapshot.data!.emailVerified ? '' : '(${AppLocalizations.of(context)!.notVerified})'}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: snapshot.data!.emailVerified
                                          ? Theme.of(context).hintColor
                                          : Colors.orange[800],
                                      // mono-spaced font
                                      // hyper link style
                                      decoration: snapshot.data!.emailVerified
                                          ? TextDecoration.none
                                          : TextDecoration.underline,
                                      decorationColor:
                                          snapshot.data!.emailVerified
                                              ? Colors.transparent
                                              : Colors.orange[900],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // display sign out button

                      const Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        // padding: EdgeInsets.only(top: 16),
                        children: <Widget>[
                          SignOutButton(
                            variant: ButtonVariant.outlined,
                          ),
                          SizedBox(width: 8),
                        ],
                      ),
                    ],
                  )),
            ),
          );
        }
      },
    );
  }
}
