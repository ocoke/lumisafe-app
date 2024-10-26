import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../types.dart';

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
  const OTPInput({Key? key}) : super(key: key);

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
                bottom: 56 / 2 + 2,  // HERE THE IMPORTANT PART
              )
            ),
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

class addDeviceButtonSheet extends StatefulWidget {
  const addDeviceButtonSheet({super.key});

  @override
  State<addDeviceButtonSheet> createState() => _addDeviceButtonSheetState();
}

class _addDeviceButtonSheetState extends State<addDeviceButtonSheet> {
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

      otpCode = otpCode.substring(0, 4) + '-' + otpCode.substring(4);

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

      if (otpData.expired_at != null && currentTime.isAfter(otpData.expired_at.toDate())) {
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

      // update the user, bind the user to the device
      final userRef = db.collection('users').doc(user.uid);
      final userDoc = await userRef.get();
      if (!userDoc.exists) {
        print('User not found');
        setState(() {
          continueButtonActive = true;
          errorInfo = "User not found. Please try again.";
        });
        return;
      }

      final userData = userDoc.data();
      if (userData == null) {
        print('User data not found');
        setState(() {
          continueButtonActive = true;
          errorInfo = "User data not found. Please try again.";
        });
        return;
      }

      if (userData['devices'] == null) {
        userData['devices'] = [];
      }
      userData['devices'].add(otpData.deviceId);

      try {
        await userRef.set(userData, SetOptions(merge: true));
      } on FirebaseException catch (e) {
        print('Failed to add device: $e');
        setState(() {
          continueButtonActive = true;
          errorInfo = "Failed to add device. Please try again.";
        });
        return;
      }

      // bind the device owner to the user

      final deviceRef = db.collection('devices').doc(otpData.deviceId);
      final deviceDoc = await deviceRef.get();
      if (!deviceDoc.exists) {
        print('Device not found');
        setState(() {
          continueButtonActive = true;
          errorInfo = "Device not found. Please try again.";
        });
        return;
      }

      final deviceData = deviceDoc.data();

      if (deviceData == null) {
        print('Device data not found');
        setState(() {
          continueButtonActive = true;
          errorInfo = "Device data not found. Please try again.";
        });
        return;
      }

      if (deviceData['owner'] == null) {
        deviceData['owner'] = user.uid;
      }

      try {
        await deviceRef.set(deviceData, SetOptions(merge: true));
      } on FirebaseException catch (e) {
        print('Failed to add device: $e');
        setState(() {
          continueButtonActive = true;
          errorInfo = "Failed to add device. Please try again.";
        });
        return;
      }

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
              AppLocalizations.of(context)!.addADevice,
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
                color: Color.fromRGBO(0, 0, 0, 0.7),
              ),
            ),
            const SizedBox(height: 22),
            Expanded(
              child: buildInputCode(),
            ),
            const SizedBox(height: 8),
            Text(
              errorInfo,
              style: TextStyle(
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
                    padding: EdgeInsets.all(8),
                    child: Container(
                      width: 24,
                      height: 24,
                      padding: const EdgeInsets.all(2.0),
                      child: const CircularProgressIndicator(
                        strokeWidth: 3,
                      ),
                    ),
                  )),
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

class _DeviceScreenState extends State<DeviceScreen> {

  @override
  void initState() {
    super.initState();
  }



  @override
  Widget build(BuildContext context) {
    const String appTitle = 'Lumisafe';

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
                style: TextStyle(fontSize: 45, letterSpacing: -2, height: 1.2),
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
            builder: (BuildContext context) {
              return addDeviceButtonSheet();
            },
            isScrollControlled: true,
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
