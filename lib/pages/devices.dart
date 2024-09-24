import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class DeviceScreen extends StatefulWidget {
  const DeviceScreen({super.key});

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {



  @override
  Widget build(BuildContext context) {
    const String appTitle = 'Lumisafe';
    addDeviceSheetBuilder(BuildContext context) {
      return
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
                const Text(
                  'Add a Device',
                  style: TextStyle(
                    fontSize: 24,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  '',
                  style: TextStyle(
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.end,
                //   children: <Widget>[
                //     OutlinedButton(
                //       // elevation: 0,
                //       onPressed: () async {
                //         bool _sendingEmailError = false;
                //         Navigator.pop(context);
                //         await FirebaseAuth.instance.currentUser!
                //             .sendEmailVerification()
                //             .catchError((error) {
                //           setState(() {
                //             _sendingEmailError = true;
                //           });
                //           ScaffoldMessenger.of(context).showSnackBar(
                //             SnackBar(
                //               content: Text(
                //                   'The email verification link was unable to send. (${error.toString()})'),
                //               action: SnackBarAction(
                //                 label: 'Dismiss',
                //                 onPressed: () {
                //                   // Code to execute.
                //                 },
                //               ),
                //             ),
                //           );
                //         });
                //         // Navigator.pop(context);
                //         if (_sendingEmailError == false) {
                //           ScaffoldMessenger.of(context).showSnackBar(
                //             SnackBar(
                //               content: const Text(
                //                   'The email verification link was resent.'),
                //               action: SnackBarAction(
                //                 label: 'Dismiss',
                //                 onPressed: () {
                //                   // Code to execute.
                //                 },
                //               ),
                //             ),
                //           );
                //         }
                //       },
                //       child: const Text('Resend Email'),
                //     ),
                //     const SizedBox(width: 8),
                //     FilledButton(
                //         onPressed: () async {
                //           // reload state
                //           await FirebaseAuth.instance.currentUser?.reload();
                //           Navigator.pop(context);
                //         },
                //         child: const Text('Refresh')),
                //   ],
                // ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
    }
    return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Title(
              color: Colors.black,
              child: Padding(
                padding: EdgeInsets.only(top: 32),
                child: Text(
                  AppLocalizations.of(context)!.devices,
                  style:
                      TextStyle(fontSize: 45, letterSpacing: -1, height: 1.2),
                ),
              ),
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {

            showModalBottomSheet<void>(
              // isScrollControlled: true,
              useSafeArea: true,
              context: context,
              builder: addDeviceSheetBuilder,
              isScrollControlled: true,
            );
          },
          child: const Icon(Icons.add),
        ),
      );
  }
}
