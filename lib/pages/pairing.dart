import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../types.dart';

class PairingScreen extends StatefulWidget {
  const PairingScreen({super.key});

  @override
  State<PairingScreen> createState() => _PairingScreenState();
}



class _PairingScreenState extends State<PairingScreen> {
  @override
  void initState() {
    super.initState();
  }

  bool isDeviceStatusLoading = false;
  bool isDeviceLocked = false;

  static const routeName = '/pairing';

  List<String> locations = [
    'Living Room',
    'Bedroom',
    'Bathroom',
    'Other',
  ];

  String? selectedLocation;

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as PairingArguments;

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
                    child: const Padding(
                      padding: EdgeInsets.only(top: 32),
                      child: Text(
                        "Pair with the new Lumisafe device",
                        style: TextStyle(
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
                        return const Padding(padding: EdgeInsets.only(top: 8, bottom: 8), child: LinearProgressIndicator(
                          semanticsLabel: 'Please wait...',
                        ));
                      } else {
                        return const SizedBox.shrink();
                      }
                    },
                  ),
              
                  const SizedBox(
                    height: 24,
                  ),
                  TextField(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Device ID',
                    ),
                    // disabled is true by default
                    enabled: false,
                    // default value: args.deviceId
                    controller: TextEditingController(text: args.deviceId),
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  TextField(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Name',
                    ),
                    // disabled is true by default
                    enabled: isDeviceStatusLoading ? false : true,
                    // placeholder = device name
                    controller: TextEditingController(text: "Lumisafe Device"),
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  Builder(
                    builder: (context) {
              
              
              
                      TextEditingController newLocationController = TextEditingController();
              
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              labelText: 'Location',
                            ),
                            items: [
                              ...locations.map((location) {
                                return DropdownMenuItem<String>(
                                  value: location,
                                  child: Text(location),
                                );
                              }).toList(),
                              const DropdownMenuItem(child: Text("Add new location",), value: "@add_new_location")
                            ],
                            value: selectedLocation,
                            onChanged: (newValue) {
                              if (newValue == "@add_new_location") {
                                showDialog(context: context, builder: (context) {
                                  return AlertDialog(
                                    title: const Text("Add new location"),
                                    content: TextField(
                                      controller: newLocationController,
                                      decoration: const InputDecoration(
                                        border: OutlineInputBorder(),
                                        labelText: 'Location',
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                        },
                                        child: const Text("Cancel"),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          if (newLocationController.text.isNotEmpty) {
                                            setState(() {
                                              locations.add(newLocationController.text);
                                              selectedLocation = newLocationController.text;
                                              print(selectedLocation);
                                              newLocationController.clear();
                                            });
                                          }
                                          Navigator.of(context).pop();
                                        },
                                        child: const Text("Add"),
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
                      OutlinedButton(onPressed: () => {
                        Navigator.pop(context)
                      }, child: const Text("Cancel")),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () async {
                          setState(() {
                            isDeviceStatusLoading = true;
                          });

                          // simulate a delay
                          await Future.delayed(const Duration(seconds: 2));

                          setState(() {
                            isDeviceStatusLoading = false;
                          });

                          // show a dialog
                          showDialog(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                title: const Text("Device paired"),
                                content: const Text("The device has been successfully paired."),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                    child: const Text("OK"),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        child: const Text("Continue"),
                      ),
                    ],
                  )
                ],
              ),
            )),
      ),

    );
  }
}
