import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../types.dart';
import 'package:lumisafe_app/l10n/app_localizations.dart';

class PairingScreen extends StatefulWidget {
  const PairingScreen({super.key});

  @override
  State<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends State<PairingScreen> {
  final db = FirebaseFirestore.instance;

  bool isDeviceStatusLoading = false;
  bool isDeviceLocked = false;
  String deviceOwner = "";

  List<String> locations = [
    'Default',
  ];

  String? selectedLocation;
  String? deviceName;

  @override
  void initState() {
    super.initState();

    // Add this flag to track mounted state
    bool isScreenMounted = true;

    Future.delayed(Duration.zero, () async {
      if (!mounted) {
        return; // Check if widget is still mounted before proceeding
      }

      final args =
          ModalRoute.of(context)!.settings.arguments as PairingArguments;

      final deviceId = args.deviceId.toLowerCase();
      if (!mounted) return;
      setState(() {
        isDeviceStatusLoading = true;
      });

      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null || !user.emailVerified) {
          // Show error dialog to user
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(AppLocalizations.of(context)!.userNotVerified),
              content:
                  Text(AppLocalizations.of(context)!.signInOrVerifyToContinue),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(AppLocalizations.of(context)!.closeBtn),
                ),
              ],
            ),
          );
          return;
        }

        final userDoc = await db.collection('users').doc(user.uid).get();
        if (!mounted) return;
        if (userDoc.exists) {
          final userData = userDoc.data();
          if (userData == null) return;

          if (userData['locations'] != null) {
            final userLocations = userData['locations'] as List<dynamic>;
            setState(() {
              locations.addAll(userLocations
                  .map((e) => e.toString())
                  .toSet()
                  .difference(locations.toSet()));
            });
          }
        }

        final deviceDoc = await db
            .collection('devices')
            .doc(deviceId)
            .withConverter(
              fromFirestore: (snapshot, _) => snapshot.data() ?? {},
              toFirestore: (data, _) => data,
            )
            .get();

        if (!mounted) return;

        if (deviceDoc.exists) {
          final deviceData = deviceDoc.data();
          if (deviceData == null) return;
          setState(() {
            isDeviceLocked = deviceData['locked'] ?? false;
            deviceOwner = deviceData['userId'] ?? '';
          });
        } else {
          // show a dialog
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: Text(AppLocalizations.of(context)!.deviceNotFound),
                content: Text(AppLocalizations.of(context)!.devicePairNotExist),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text(AppLocalizations.of(context)!.closeBtn),
                  ),
                ],
              );
            },
          );
          setState(() {
            isDeviceStatusLoading = false;
          });
          return;
        }
      } catch (e) {
        if (!mounted) return;
        // Show error dialog to user
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(AppLocalizations.of(context)!.error),
            content: Text(AppLocalizations.of(context)!.unableToFetchDevice),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(AppLocalizations.of(context)!.closeBtn),
              ),
            ],
          ),
        );
        print('Error fetching device status: $e');
      } finally {
        if (!mounted) return;
        setState(() {
          isDeviceStatusLoading = false;
        });
      }
    });
  }

// Add dispose method
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as PairingArguments;
    final deviceId = args.deviceId.toLowerCase();
    return Scaffold(
      body: SafeArea(
        child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Title(
                    color: Colors.black,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 32),
                      child: Text(
                        isDeviceLocked
                            ? AppLocalizations.of(context)!.deviceAlreadyPaired
                            : AppLocalizations.of(context)!.pairWithNewDevice,
                        style: const TextStyle(
                            fontSize: 45, letterSpacing: -2.5, height: 1.1),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 18,
                  ),
                  // progress indicator, controlled by isDeviceStatusLoading
                  Builder(
                    builder: (context) {
                      if (isDeviceStatusLoading) {
                        return Padding(
                            padding: const EdgeInsets.only(top: 8, bottom: 8),
                            child: LinearProgressIndicator(
                              semanticsLabel:
                                  AppLocalizations.of(context)!.pleaseWait,
                            ));
                      } else {
                        return const SizedBox.shrink();
                      }
                    },
                  ),

                  Builder(
                    builder: (context) {
                      if (isDeviceLocked) {
                        return Column(
                          children: [
                            Text(
                              AppLocalizations.of(context)!
                                  .deviceAlreadyPairedDescription,
                              style: const TextStyle(
                                  color: Colors.black, fontSize: 16),
                            ),
                            const SizedBox(
                              height: 36,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: <Widget>[
                                FilledButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: Text(AppLocalizations.of(context)!
                                        .closeBtn)),
                              ],
                            )
                          ],
                        );
                      } else {
                        return Column(
                          children: [
                            const SizedBox(
                              height: 24,
                            ),
                            TextField(
                              decoration: InputDecoration(
                                border: const OutlineInputBorder(),
                                labelText:
                                    AppLocalizations.of(context)!.deviceID,
                              ),
                              // disabled is true by default
                              enabled: false,
                              // default value: deviceId
                              controller: TextEditingController(text: deviceId),
                            ),
                            const SizedBox(
                              height: 16,
                            ),
                            TextField(
                              decoration: InputDecoration(
                                border: const OutlineInputBorder(),
                                labelText:
                                    AppLocalizations.of(context)!.deviceName,
                              ),
                              // disabled is true by default
                              enabled: isDeviceStatusLoading ? false : true,
                              // placeholder = device name
                              // controller: TextEditingController(text: "Lumisafe Device"),
                              onChanged: (value) {
                                setState(() {
                                  deviceName = value;
                                });
                              },
                            ),
                            const SizedBox(
                              height: 16,
                            ),
                            Builder(
                              builder: (context) {
                                TextEditingController newLocationController =
                                    TextEditingController();

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    DropdownButtonFormField<String>(
                                      decoration: InputDecoration(
                                        border: const OutlineInputBorder(),
                                        labelText: AppLocalizations.of(context)!
                                            .location,
                                      ),
                                      items: [
                                        ...locations.map((location) {
                                          return DropdownMenuItem<String>(
                                            value: location,
                                            child: Text(location),
                                          );
                                        }),
                                        DropdownMenuItem(
                                            value: "@add_new_location",
                                            child: Text(
                                              AppLocalizations.of(context)!
                                                  .addNewLocation,
                                            ))
                                      ],
                                      value: selectedLocation,
                                      onChanged: (newValue) {
                                        if (newValue == "@add_new_location") {
                                          showDialog(
                                              context: context,
                                              builder: (context) {
                                                return AlertDialog(
                                                  title: Text(
                                                      AppLocalizations.of(
                                                              context)!
                                                          .addNewLocation),
                                                  content: TextField(
                                                    controller:
                                                        newLocationController,
                                                    decoration: InputDecoration(
                                                      border:
                                                          const OutlineInputBorder(),
                                                      labelText:
                                                          AppLocalizations.of(
                                                                  context)!
                                                              .locationName,
                                                    ),
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () {
                                                        Navigator.of(context)
                                                            .pop();
                                                      },
                                                      child: Text(
                                                          AppLocalizations.of(
                                                                  context)!
                                                              .cancelBtn),
                                                    ),
                                                    TextButton(
                                                      onPressed: () {
                                                        if (newLocationController
                                                                .text
                                                                .isNotEmpty &&
                                                            !locations.contains(
                                                                newLocationController
                                                                    .text)) {
                                                          setState(() {
                                                            locations.add(
                                                                newLocationController
                                                                    .text);
                                                            selectedLocation =
                                                                newLocationController
                                                                    .text;

                                                            Future.delayed(
                                                                Duration.zero,
                                                                () {
                                                              // sync the location with firebase
                                                              final user =
                                                                  FirebaseAuth
                                                                      .instance
                                                                      .currentUser;
                                                              if (user ==
                                                                  null) {
                                                                return;
                                                              }
                                                              db
                                                                  .collection(
                                                                      'users')
                                                                  .doc(user.uid)
                                                                  .update({
                                                                'locations': FieldValue
                                                                    .arrayUnion(
                                                                        locations)
                                                              });

                                                              // show a snack bar to notify the user that it has been added
                                                              ScaffoldMessenger
                                                                      .of(
                                                                          context)
                                                                  .showSnackBar(
                                                                      SnackBar(
                                                                content: Text(AppLocalizations.of(
                                                                        context)!
                                                                    .locationHasBeenAdded(
                                                                        selectedLocation!)),
                                                              ));
                                                            });

                                                            newLocationController
                                                                .clear();
                                                          });
                                                        } else if (locations
                                                            .contains(
                                                                newLocationController
                                                                    .text)) {
                                                          ScaffoldMessenger.of(
                                                                  context)
                                                              .showSnackBar(
                                                                  SnackBar(
                                                                      content:
                                                                          Text(
                                                            AppLocalizations.of(
                                                                    context)!
                                                                .locationAlreadyExist(
                                                                    newLocationController
                                                                        .text),
                                                          )));
                                                          selectedLocation =
                                                              newLocationController
                                                                  .text;
                                                          newLocationController
                                                              .clear();
                                                        }
                                                        Navigator.of(context)
                                                            .pop();
                                                      },
                                                      child: Text(
                                                          AppLocalizations.of(
                                                                  context)!
                                                              .addBtn),
                                                    ),
                                                  ],
                                                );
                                              });
                                        } else {
                                          setState(() {
                                            selectedLocation = newValue;
                                          });
                                        }
                                      },
                                      style:
                                          Theme.of(context).textTheme.bodyLarge,
                                      dropdownColor:
                                          Theme.of(context).colorScheme.surface,
                                      iconEnabledColor:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(
                              height: 24,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: <Widget>[
                                OutlinedButton(
                                    onPressed: () => {Navigator.pop(context)},
                                    child: Text(AppLocalizations.of(context)!
                                        .cancelBtn)),
                                const SizedBox(width: 8),
                                FilledButton(
                                  onPressed: () async {
                                    try {
                                      setState(() {
                                        isDeviceStatusLoading = true;
                                      });

                                      // check if the device is locked
                                      final deviceDoc = await db
                                          .collection('devices')
                                          .doc(deviceId)
                                          .get();
                                      if (!deviceDoc.exists) {
                                        // show a dialog
                                        showDialog(
                                          context: context,
                                          builder: (context) {
                                            return AlertDialog(
                                              title: Text(
                                                  AppLocalizations.of(context)!
                                                      .deviceNotFound),
                                              content: Text(
                                                  AppLocalizations.of(context)!
                                                      .devicePairNotExist),
                                              actions: [
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.of(context).pop();
                                                  },
                                                  child: Text(
                                                      AppLocalizations.of(
                                                              context)!
                                                          .closeBtn),
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                        setState(() {
                                          isDeviceStatusLoading = false;
                                        });
                                        return;
                                      }
                                      final FirebaseAuth auth =
                                          FirebaseAuth.instance;
                                      final user = auth.currentUser;
                                      if (user == null || !user.emailVerified) {
                                        showDialog(
                                          context: context,
                                          builder: (context) {
                                            return AlertDialog(
                                              title: Text(
                                                  AppLocalizations.of(context)!
                                                      .userNotVerified),
                                              content: Text(AppLocalizations.of(
                                                      context)!
                                                  .signInOrVerifyToContinue),
                                              actions: [
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.of(context).pop();
                                                  },
                                                  child: Text(
                                                      AppLocalizations.of(
                                                              context)!
                                                          .closeBtn),
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                        return;
                                      }

                                      final deviceData = deviceDoc.data()
                                          as Map<String, dynamic>;

                                      if ((deviceData['locked'] != null &&
                                              deviceData['locked']) ||
                                          deviceData['userId'] != null) {
                                        setState(() {
                                          isDeviceLocked = true;
                                          isDeviceStatusLoading = false;
                                        });
                                        return;
                                      }

                                      // update the device
                                      await db
                                          .collection('devices')
                                          .doc(deviceId)
                                          .update({
                                        'locked': true,
                                        'activated': true,
                                        'deviceKey': null,
                                        'userId': user.uid,
                                        'name': deviceName ?? "Lumisafe Device",
                                        'location':
                                            selectedLocation ?? "Default",
                                      });

                                      // update the user
                                      await db
                                          .collection('users')
                                          .doc(user.uid)
                                          .update({
                                        'devices':
                                            FieldValue.arrayUnion([deviceId]),
                                      });

                                      setState(() {
                                        isDeviceStatusLoading = false;
                                      });
                                    } catch (e) {
                                      print('Error pairing device: $e');
                                      if (!mounted) return;
                                      // Show error dialog to user
                                      showDialog(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: Text(
                                              AppLocalizations.of(context)!
                                                  .error),
                                          content: Text(
                                              AppLocalizations.of(context)!
                                                  .failedToPairDevice),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.of(context).pop(),
                                              child: Text(
                                                  AppLocalizations.of(context)!
                                                      .closeBtn),
                                            ),
                                          ],
                                        ),
                                      );
                                      setState(() {
                                        isDeviceStatusLoading = false;
                                      });
                                    }

                                    // show a dialog
                                    // showDialog(
                                    //   context: context,
                                    //   builder: (context) {
                                    //     return AlertDialog(
                                    //       title: const Text("Device paired"),
                                    //       content: const Text("The device has been successfully paired."),
                                    //       actions: [
                                    //         TextButton(
                                    //           onPressed: () {
                                    //             Navigator.of(context).pop();
                                    //           },
                                    //           child: const Text("OK"),
                                    //         ),
                                    //       ],
                                    //     );
                                    //   },
                                    // );
                                    if (context.mounted) Navigator.pop(context);
                                  },
                                  child: Text(AppLocalizations.of(context)!
                                      .continueBtn),
                                ),
                              ],
                            )
                          ],
                        );
                      }
                    },
                  )
                ],
              ),
            )),
      ),
    );
  }
}
