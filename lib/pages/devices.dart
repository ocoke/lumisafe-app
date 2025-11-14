import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lumisafe_app/l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../types.dart';
import 'dart:convert';
import 'package:lumisafe_app/components/DeviceList.dart';

class DeviceScreen extends StatefulWidget {
  const DeviceScreen({super.key});

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}

// Function to get the input value when the button is pressed

class OTPInput extends StatefulWidget {
  const OTPInput({super.key});

  @override
  _OTPInputState createState() => _OTPInputState();
}

class _OTPInputState extends State<OTPInput> {
  final List<FocusNode> _focusNodes = List.generate(9, (_) => FocusNode());
  final List<TextEditingController> _controllers =
      List.generate(8, (_) => TextEditingController());

  @override
  void dispose() {
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _moveFocus(BuildContext context, int index, int direction) {
    if (direction == 1) {
      if (index < 7) {
        FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
      } else {
        FocusScope.of(context).unfocus(); // Last digit, unfocus
      }
    } else {
      if (index > 0) {
        FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
      } else {
        FocusScope.of(context).unfocus(); // Last digit, unfocus
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 0.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (int i = 0; i < 4; i++) // First 4 digits
            Expanded(child: _buildOtpInput(i)),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              '-',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ), // Hyphen in the middle
          ),
          for (int i = 4; i < 8; i++) // Last 4 digits
            Expanded(child: _buildOtpInput(i)),
        ],
      ),
    );
  }

  Widget _buildOtpInput(int index) {
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1.0),
        child: SizedBox(
          width: 40,
          height: 56,
          child: TextField(
            controller: _controllers[index],
            focusNode: _focusNodes[index],
            maxLength: 1,
            textAlign: TextAlign.center,
            textAlignVertical: TextAlignVertical.center,
            decoration: const InputDecoration(
                border: OutlineInputBorder(),
                counterText: "", // Hide the character counter
                contentPadding: EdgeInsets.only(
                  bottom: 56 / 2 + 2, // HERE THE IMPORTANT PART
                )),
            keyboardType: TextInputType.visiblePassword,
            inputFormatters: [
              UpperCaseTextFormatter(),
              FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
            ],
            style: GoogleFonts.cousine(
              fontSize: 20,
            ),
            contextMenuBuilder:
                (BuildContext context, EditableTextState editableTextState) {
              return Container(); // Returning an empty container disables the context menu
            },
            onChanged: (value) {
              if (value.isNotEmpty) {
                _moveFocus(context, index, 1);
              } else {
                _moveFocus(context, index, -1);
              }
            },
          ),
        ));
  }

  String getOtpCode() {
    String otpCode = '';
    for (var controller in _controllers) {
      otpCode += controller.text;
    }
    return otpCode;
  }
}

class AddDeviceButtonSheet extends StatefulWidget {
  const AddDeviceButtonSheet({super.key});

  @override
  State<AddDeviceButtonSheet> createState() => _AddDeviceButtonSheetState();
}

class _AddDeviceButtonSheetState extends State<AddDeviceButtonSheet> {
  @override
  void initState() {
    super.initState();
  }

  final GlobalKey<_OTPInputState> otpKey = GlobalKey<_OTPInputState>();
  final db = FirebaseFirestore.instance;
  Widget buildInputCode() {
    return OTPInput(key: otpKey);
  }

  _getInputValue() {
    // Access the OTPInput state using the GlobalKey
    String otpCode = otpKey.currentState!.getOtpCode();
    if (otpCode.length != 8) {
      print('Invalid OTP Code');
      return null;
    }
    return otpCode;
  }

  bool continueButtonActive = true;
  String errorInfo = "";

  @override
  Widget build(BuildContext context) {
    addDeviceHandler() async {
      // Get the input value
      String? otpCode = _getInputValue();
      if (otpCode == null || otpCode.length != 8) {
        return;
      }
      // Add the device to the database

      print(continueButtonActive);
      setState(() {
        continueButtonActive = false;
      });

      otpCode = '${otpCode.substring(0, 4)}-${otpCode.substring(4)}';

      final otpRef = db.collection('otp').doc(otpCode).withConverter(
            fromFirestore: OTPData.fromFirestore,
            toFirestore: (OTPData data, _) => data.toFirestore(),
          );
      final otpDoc = await otpRef.get();

      if (!otpDoc.exists) {
        print('Invalid OTP Code');
        setState(() {
          continueButtonActive = true;
          errorInfo = "Invalid code. Please check and try again.";
        });
        return;
      }

      final FirebaseAuth auth = FirebaseAuth.instance;
      final user = auth.currentUser;
      if (user == null) {
        errorInfo = "The user is not signed in.";
        return;
      }

      // get current time
      final currentTime = DateTime.now();
      final otpData = otpDoc.data();

      if (otpData == null) {
        print('Invalid OTP Code');
        setState(() {
          continueButtonActive = true;
          errorInfo = "Invalid code. Please check and try again.";
        });
        return;
      }

      if (currentTime.isAfter(otpData.expired_at.toDate())) {
        print('OTP Code expired');
        setState(() {
          continueButtonActive = true;
          errorInfo = "The code has expired. Please try again.";
        });
        return;
      }
      if (otpData.verified) {
        print('OTP Code already verified');
        setState(() {
          continueButtonActive = true;
          errorInfo = "The code has already been verified.";
        });
        return;
      }

      otpData.userId = user.uid;
      otpData.verified = true;

      // mark the otp code as verified
      try {
        await otpRef.set(otpData, SetOptions(merge: true));
      } on FirebaseException catch (e) {
        print('Failed to add device: $e');
        setState(() {
          continueButtonActive = true;
          errorInfo = "Failed to add device. Please try again.";
        });
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
              'Device added successfully! Please continue on the device to finish the setup.'),
          action: SnackBarAction(
            label: AppLocalizations.of(context)!.dismiss,
            onPressed: () {
              // Code to execute.
            },
          ),
        ),
      );

      // finish adding the device

      setState(() {
        continueButtonActive = true;
        errorInfo = "";
      });

      // Close the bottom sheet
      Navigator.pop(context);
    }

    bool getContinueButtonState() {
      return continueButtonActive;
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).canvasColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),

      // height 320 + keyboard
      height: 320 + MediaQuery.of(context).viewInsets.bottom,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.addADevicefromOTP,
              style: const TextStyle(
                fontSize: 24,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.addDeviceDescription,
              style: TextStyle(
                fontSize: 16,
                letterSpacing: -0.5,
                height: 1.2,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 22),
            Expanded(
              child: buildInputCode(),
            ),
            const SizedBox(height: 8),
            Text(
              errorInfo,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              // padding: EdgeInsets.only(top: 16),
              children: <Widget>[
                OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(AppLocalizations.of(context)!.cancelBtn),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: getContinueButtonState() ? addDeviceHandler : null,
                  child: (getContinueButtonState()
                      ? Text(AppLocalizations.of(context)!.continueBtn)
                      : Padding(
                          padding: const EdgeInsets.all(8),
                          child: Container(
                            width: 24,
                            height: 24,
                            padding: const EdgeInsets.all(2.0),
                            child: const CircularProgressIndicator(
                              strokeWidth: 3,
                            ),
                          ),
                        )),
                ),
              ],
            ),
            SizedBox(height: 20 + MediaQuery.of(context).viewInsets.bottom),
          ],
        ),
      ),
    );
  }
}

class AddDeviceFromIDButtonSheet extends StatefulWidget {
  const AddDeviceFromIDButtonSheet({super.key});

  @override
  State<AddDeviceFromIDButtonSheet> createState() =>
      _AddDeviceFromIDButtonSheet();
}

class _AddDeviceFromIDButtonSheet extends State<AddDeviceFromIDButtonSheet> {
  @override
  void initState() {
    super.initState();
  }

  bool continueButtonActive = false;

  bool getContinueButtonState() {
    return continueButtonActive;
  }

  String deviceID = "";

  @override
  Widget build(BuildContext context) {
    void addDeviceHandler() async {
      final regex = RegExp(
        r'^[a-fA-F0-9]{8}-'
        r'[a-fA-F0-9]{4}-'
        r'4[a-fA-F0-9]{3}-'
        r'[89abAB][a-fA-F0-9]{3}-'
        r'[a-fA-F0-9]{12}$',
      );

      bool isValidFormat = regex.hasMatch(deviceID);

      if (!isValidFormat) {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Invalid Device ID'),
              content: const Text(
                'The device ID you entered is not a valid Lumisafe device ID. Please check and try again.',
              ),
              actions: <Widget>[
                TextButton(
                  style: TextButton.styleFrom(
                    textStyle: Theme.of(context).textTheme.labelLarge,
                  ),
                  child: const Text('Close'),
                  onPressed: () {
                    Navigator.of(context).pop();
                    // showModalBottomSheet<void>(
                    //   // isScrollControlled: true,
                    //   useSafeArea: true,
                    //   context: context,
                    //   builder: (BuildContext context) {
                    //     return const ScanQRButtonSheet();
                    //   },
                    //   isScrollControlled: true,
                    // );
                  },
                ),
              ],
            );
          },
        );
      }
      Navigator.pushNamed(
        context,
        '/pairing',
        arguments: PairingArguments(deviceID),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).canvasColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),

      // height 320 + keyboard
      height: 320 + MediaQuery.of(context).viewInsets.bottom,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            const Text(
              "Add device from ID",
              style: TextStyle(
                fontSize: 24,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.addDeviceDescription,
              style: TextStyle(
                fontSize: 16,
                letterSpacing: -0.5,
                height: 1.2,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 22),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Device ID',
              ),
              inputFormatters: [
                UpperCaseTextFormatter(),
                // FilteringTextInputFormatter.allow(RegExp(r'[a-fA-F0-9-]')),
              ],
              onChanged: (value) {
                final regex = RegExp(
                  r'^[a-fA-F0-9]{8}-'
                  r'[a-fA-F0-9]{4}-'
                  r'4[a-fA-F0-9]{3}-'
                  r'[89abAB][a-fA-F0-9]{3}-'
                  r'[a-fA-F0-9]{12}$',
                );
                print(regex.hasMatch(value));
                setState(() {
                  deviceID = value;
                });
                if (regex.hasMatch(value)) {
                  // Show error message or handle invalid UUID format
                  setState(() {
                    continueButtonActive = true;
                  });
                } else {
                  setState(() {
                    continueButtonActive = false;
                  });
                }
              },
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              // padding: EdgeInsets.only(top: 16),
              children: <Widget>[
                OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(AppLocalizations.of(context)!.cancelBtn),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: getContinueButtonState() ? addDeviceHandler : null,
                  child: Text(AppLocalizations.of(context)!.continueBtn),
                  // Text(AppLocalizations.of(context)!.continueBtn),
                  // Text(AppLocalizations.of(context)!.continueBtn),
                ),
              ],
            ),
            SizedBox(height: 20 + MediaQuery.of(context).viewInsets.bottom),
          ],
        ),
      ),
    );
  }
}

class QRScanner extends StatefulWidget {
  const QRScanner({super.key});

  @override
  State<QRScanner> createState() => QRScannerState();
}

final MobileScannerController scannerController = MobileScannerController(
  // required options for the scanner
  formats: <BarcodeFormat>[BarcodeFormat.qrCode],
  cameraResolution: const Size(1280, 1280),
);

StreamSubscription<Object?>? _subscription;

class QRScannerState extends State<QRScanner> with WidgetsBindingObserver {
  Barcode? _barcode;

  Widget _buildBarcode(Barcode? value) {
    if (value == null) {
      return const Text(
        'Scan something!',
        overflow: TextOverflow.fade,
        style: TextStyle(color: Colors.white),
      );
    }

    return Text(
      value.displayValue ?? 'No display value.',
      overflow: TextOverflow.fade,
      style: const TextStyle(color: Colors.white),
    );
  }

  void _handleBarcode(BarcodeCapture barcodes) async {
    if (mounted) {
      setState(() {
        _barcode = barcodes.barcodes.firstOrNull;
      });

      if (_barcode != null && _barcode!.displayValue != null) {
        await scannerController.stop();
        Navigator.pop(context);
        String codeData = _barcode!.displayValue!;
        try {
          final decodedData = jsonDecode(codeData);
          var uuidString = decodedData['deviceId'];

          // Regular expression to match UUID v4 format
          final regex = RegExp(
            r'^[a-fA-F0-9]{8}-'
            r'[a-fA-F0-9]{4}-'
            r'4[a-fA-F0-9]{3}-'
            r'[89abAB][a-fA-F0-9]{3}-'
            r'[a-fA-F0-9]{12}$',
          );

          bool isValidFormat = regex.hasMatch(uuidString);

          if (!isValidFormat) {
            throw ('Invalid UUID format');
          }
          Navigator.pushNamed(
            context,
            '/pairing',
            arguments: PairingArguments(decodedData['deviceId']),
          );
        } catch (e) {
          print('Invalid QR Code: $e');
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: const Text('QR Code Can\'t be Recognized'),
                content: const Text(
                  'The QR code you scanned is probably not a valid Lumisafe device QR code. Please try again.',
                ),
                actions: <Widget>[
                  TextButton(
                    style: TextButton.styleFrom(
                      textStyle: Theme.of(context).textTheme.labelLarge,
                    ),
                    child: const Text('Close'),
                    onPressed: () {
                      Navigator.of(context).pop();
                      // showModalBottomSheet<void>(
                      //   // isScrollControlled: true,
                      //   useSafeArea: true,
                      //   context: context,
                      //   builder: (BuildContext context) {
                      //     return const ScanQRButtonSheet();
                      //   },
                      //   isScrollControlled: true,
                      // );
                    },
                  ),
                ],
              );
            },
          );
          return;
        }
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // If the controller is not ready, do not try to start or stop it.
    // Permission dialogs can trigger lifecycle changes before the controller is ready.
    if (!scannerController.value.hasCameraPermission) {
      return;
    }

    switch (state) {
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        return;
      case AppLifecycleState.resumed:
        // Restart the scanner when the app is resumed.
        // Don't forget to resume listening to the barcode events.
        _subscription = scannerController.barcodes.listen(_handleBarcode);

        unawaited(scannerController.start());
      case AppLifecycleState.inactive:
        // Stop the scanner when the app is paused.
        // Also stop the barcode events subscription.
        unawaited(_subscription?.cancel());
        _subscription = null;
        unawaited(scannerController.stop());
    }
  }

  @override
  void initState() {
    super.initState();
    // Start listening to lifecycle changes.
    WidgetsBinding.instance.addObserver(this);

    // Start listening to the barcode events.
    _subscription = scannerController.barcodes.listen(_handleBarcode);

    // Finally, start the scanner itself.
    unawaited(scannerController.start());
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      // mainAxisAlignment: MainAxisAlignment.start,
      // crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: MobileScanner(
            controller: scannerController,
            onDetect: _handleBarcode,
            fit: BoxFit.cover,
          ),
        ),

        // SizedBox(height: 20 + MediaQuery.of(context).viewInsets.bottom),
      ],
    );
  }

  @override
  Future<void> dispose() async {
    // Stop listening to lifecycle changes.
    WidgetsBinding.instance.removeObserver(this);
    // Stop listening to the barcode events.
    unawaited(_subscription?.cancel());
    _subscription = null;
    // Dispose the widget itself.
    super.dispose();
    // Finally, dispose of the controller.
    await scannerController.stop();
  }
}

class ScanQRButtonSheet extends StatefulWidget {
  const ScanQRButtonSheet({super.key});

  @override
  State<ScanQRButtonSheet> createState() => _ScanQRButtonSheetState();
}

class _ScanQRButtonSheetState extends State<ScanQRButtonSheet> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).canvasColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),

      // height 320 + keyboard
      height: 530 + MediaQuery.of(context).viewInsets.bottom,
      child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context)!.addADevice,
                style: const TextStyle(
                  fontSize: 24,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                AppLocalizations.of(context)!.addADevicefromQRDescription,
                style: TextStyle(
                  fontSize: 16,
                  letterSpacing: -0.5,
                  height: 1.2,
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 32),
              const Center(
                child: SizedBox(
                  height: 300,
                  width: 300,
                  child: QRScanner(),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      showModalBottomSheet<void>(
                        // isScrollControlled: true,
                        useSafeArea: true,
                        context: context,
                        builder: (BuildContext context) {
                          return const AddDeviceButtonSheet();
                        },
                        isScrollControlled: true,
                      );
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.only(
                          top: 6,
                          bottom: 6,
                          left: 6,
                          right: 6), // Remove padding
                      minimumSize:
                          const Size(0, 0), // Remove the minimum button size
                      tapTargetSize: MaterialTapTargetSize
                          .shrinkWrap, // Shrink the tap target size
                    ),
                    child: Text(AppLocalizations.of(context)!.enterOneTimeCode),
                  ),
                  const SizedBox(width: 1),
                  Text(AppLocalizations.of(context)!.or),
                  const SizedBox(width: 1),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      showModalBottomSheet<void>(
                        // isScrollControlled: true,
                        useSafeArea: true,
                        context: context,
                        builder: (BuildContext context) {
                          return const AddDeviceFromIDButtonSheet();
                        },
                        isScrollControlled: true,
                      );
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.only(
                          top: 6,
                          bottom: 6,
                          left: 6,
                          right: 6), // Remove padding
                      minimumSize:
                          const Size(0, 0), // Remove the minimum button size
                      tapTargetSize: MaterialTapTargetSize
                          .shrinkWrap, // Shrink the tap target size
                    ),
                    child: Text(AppLocalizations.of(context)!.enterDeviceID),
                  ),
                ],
              ),
              const SizedBox(
                height: 16,
              )
            ],
          )),
    );
  }
}

// create a widget that fetch the firebase data of the user

// class DeviceList extends StatefulWidget {
//   const DeviceList({super.key});

//   @override
//   State<DeviceList> createState() => _DeviceListState();
// }

// class _DeviceListState extends State<DeviceList> {
//   final FirebaseFirestore db = FirebaseFirestore.instance;
//   final SharedPreferencesAsync asyncPrefs = SharedPreferencesAsync();

//   bool isLoading = true;
//   List<Map<String, dynamic>> deviceList = [];

//   @override
//   void initState() {
//     super.initState();
//     fetchDevices();
//   }

//   Future<void> fetchDevices() async {
//     // Fetch data outside the build method
//     final FirebaseAuth auth = FirebaseAuth.instance;
//     final user = auth.currentUser;

//     if (user == null) {
//       setState(() {
//         isLoading = false;
//       });
//       return;
//     }

//     final uid = user.uid;
//     final userRef = db.collection('users').doc(uid);

//     // cache the device list of the user
//     final String? deviceListLocal =
//         await asyncPrefs.getString('deviceListCache-$uid');
//     List<String> deviceIds = [];
//     if (deviceListLocal == null) {
//       // no cache found, fetch the data from the database
//       final userRef = db.collection('users').doc(uid);
//       final userDoc = await userRef.get();

//       if (!userDoc.exists) {
//         setState(() {
//           isLoading = false;
//         });
//         return;
//       }

//       final userData = userDoc.data();

//       if (userData == null || userData['devices'] == null) {
//         setState(() {
//           isLoading = false;
//         });
//         return;
//       }

//       List<String> deviceIds = List<String>.from(userData['devices']);

//       // cache the device list
//       await asyncPrefs.setString('deviceListCache-$uid', jsonEncode(deviceIds));
//     } else {
//       // cache found, use the cached data first
//       deviceIds = List<String>.from(jsonDecode(deviceListLocal));

//       // update the cache
//       final userRef = db.collection('users').doc(uid);
//       final userDoc = await userRef.get();

//       if (!userDoc.exists) {
//         setState(() {
//           isLoading = false;
//         });
//         return;
//       }

//       final userData = userDoc.data();

//       if (userData == null || userData['devices'] == null) {
//         setState(() {
//           isLoading = false;
//         });
//         return;
//       }
//       await asyncPrefs.setString(
//           'deviceListCache-$uid', jsonEncode(userData['devices']));
//     }

//     List<Map<String, dynamic>> devices = [];

//     for (var deviceId in deviceIds) {
//       final String? deviceRefLocal =
//           await asyncPrefs.getString('deviceRefCache-$deviceId');

//       if (deviceRefLocal == null) {
//         final deviceRef = db.collection('devices').doc(deviceId);
//         final deviceDoc = await deviceRef.get();

//         if (deviceDoc.exists) {
//           final deviceData = deviceDoc.data();
//           if (deviceData != null) {
//             devices.add(deviceData);

//             // Convert Timestamp fields to ISO strings before storing
//             final encodableData = Map<String, dynamic>.from(deviceData)
//               ..updateAll((key, value) => value is Timestamp
//                   ? value.toDate().toIso8601String()
//                   : value);

//             await asyncPrefs.setString(
//                 'deviceRefCache-$deviceId', jsonEncode(encodableData));
//           }
//         }
//       } else {
//         var decodedData = jsonDecode(deviceRefLocal);

//         // Convert ISO string dates back to DateTime
//         decodedData = Map<String, dynamic>.from(decodedData)
//           ..updateAll((key, value) {
//             if (value is String && DateTime.tryParse(value) != null) {
//               return DateTime.parse(value);
//             }
//             return value;
//           });

//         devices.add(decodedData);
//       }
//     }

//     // Update the state after data fetching is complete
//     setState(() {
//       deviceList = devices;
//       isLoading = false;
//     });

//     print(deviceList); // Logs the fetched devices
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (isLoading) {
//       // Show a loading indicator while fetching data
//       return const Center(
//           child: Padding(
//               padding: EdgeInsets.only(top: 0),
//               child: LinearProgressIndicator()));
//     }

//     if (deviceList.isEmpty) {
//       // Show a message if no devices are found
//       return const Center(
//         child: Padding(
//           padding: EdgeInsets.only(top: 24),
//           child: Text('No devices found'),
//         ),
//       );
//     }

//     // Display the list of devices
//     return Expanded(
//       // Ensure this is placed inside a Column
//       child: isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : deviceList.isEmpty
//               ? const Center(child: Text('No devices found'))
//               : ListView.builder(
//                   itemCount: deviceList.length,
//                   itemBuilder: (context, index) {
//                     final device = deviceList[index];
//                     return Card(
//                       elevation: 0,
//                       clipBehavior: Clip.hardEdge,
//                       child: InkWell(
//                         onTap: () {
//                           // Navigate to device details
//                           Navigator.pushNamed(
//                             context,
//                             '/details',
//                             arguments: DetailArguments(
//                                 device['deviceId'], device['name']),
//                           );
//                         },
//                         child: ListTile(
//                           title: Text(device['name'] ?? 'Unnamed Device'),
//                           subtitle:
//                               Text(device['location'] ?? 'Unknown Location'),
//                           trailing: const Icon(Icons.more_vert),
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//     );
//   }
// }

class AddDeviceSelectSheet extends StatefulWidget {
  const AddDeviceSelectSheet({super.key});

  @override
  State<AddDeviceSelectSheet> createState() => _AddDeviceSelectSheet();
}

class _AddDeviceSelectSheet extends State<AddDeviceSelectSheet> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).canvasColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),

        // height 320 + keyboard
        height: 420 + MediaQuery.of(context).viewInsets.bottom,
        child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context)!.chooseConnectionMethod,
                  style: const TextStyle(
                    fontSize: 24,
                    letterSpacing: -1.1,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AppLocalizations.of(context)!.chooseConnectionMethodForDevice,
                  style: TextStyle(
                    fontSize: 16,
                    letterSpacing: -0.5,
                    height: 1.2,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 24),
                Column(
                  children: [
                    // 2 cards, one for ethernet and one for wifi
                    // Card(
                    //   elevation: 0,
                    //   clipBehavior: Clip.hardEdge,
                    //   child: InkWell(
                    //       onTap: () {
                    //         Navigator.pop(context);
                    //         HapticFeedback.lightImpact();
                    //         Navigator.pushNamed(
                    //           context,
                    //           '/setup',
                    //         );
                    //       },
                    //       child: Padding(
                    //         padding: const EdgeInsets.only(bottom: 3),
                    //         child: ListTile(
                    //           title: Text(AppLocalizations.of(context)!.wifi, style: const TextStyle(
                    //             fontWeight: FontWeight.w500,
                    //           ),),
                    //           subtitle: Text(
                    //             AppLocalizations.of(context)!.deviceWillUseWiFi,
                    //             style: const TextStyle(
                    //               height: 1.2,
                    //             ),
                    //           ),
                    //           leading: const Icon(Icons.wifi),
                    //         ),
                    //       )),
                    // ),
                    Card(
                      elevation: 0,
                      clipBehavior: Clip.hardEdge,
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          HapticFeedback.lightImpact();
                          showModalBottomSheet<void>(
                            // isScrollControlled: true,
                            useSafeArea: true,
                            context: context,
                            builder: (BuildContext context) {
                              return const ScanQRButtonSheet();
                            },
                            isScrollControlled: true,
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: ListTile(
                            title: Text(
                              AppLocalizations.of(context)!.ethernet,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              AppLocalizations.of(context)!
                                  .deviceWillUseEthernet,
                              style: const TextStyle(
                                height: 1.2,
                              ),
                            ),
                            leading: const Icon(Icons.settings_ethernet),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              ],
            )));
  }
}

class _DeviceScreenState extends State<DeviceScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Title(
                  color: Colors.black,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 32),
                    child: Transform(
                      transform: Matrix4.identity()
                        ..scale(1.0, 0.94), // Scale Y-axis to 0.94
                      alignment: Alignment
                          .center, // Ensures scaling happens from the center
                      child: Text(
                        AppLocalizations.of(context)!.devices,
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
                const SizedBox(height: 8),
                const DeviceList(),
              ],
            )),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          HapticFeedback.lightImpact();
          showModalBottomSheet<void>(
            // isScrollControlled: true,
            useSafeArea: true,
            context: context,
            builder: (BuildContext context) {
              return const AddDeviceSelectSheet();
            },
            isScrollControlled: true,
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  @override
  Future<void> dispose() async {
    super.dispose();
  }
}
