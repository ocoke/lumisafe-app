import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:pinput/pinput.dart';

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
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              counterText: "", // Hide the character counter
            ),
            keyboardType: TextInputType.visiblePassword,
            inputFormatters: [
              UpperCaseTextFormatter(),
              FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
            ],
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

class _DeviceScreenState extends State<DeviceScreen> {
  final GlobalKey<_OTPInputState> otpKey = GlobalKey<_OTPInputState>();
  Widget buildInputCode() {
    return OTPInput(key: otpKey);
  }
  void _getInputValue() {
    // Access the OTPInput state using the GlobalKey
    String otpCode = otpKey.currentState!.getOtpCode();
    if (otpCode.length != 8) {
      print('Invalid OTP Code');
      return;
    }
    print('Entered OTP Code: $otpCode');
  }

  @override
  void initState() {
    super.initState();
  }

  Widget addDeviceSheetBuilder(BuildContext context) {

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
      child: 
      Padding(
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
            Expanded(child: buildInputCode(),),
            const SizedBox(height: 24),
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
                  onPressed: () {
                    // Navigator.pop(context);
                    _getInputValue();
                  },
                  child: Text(AppLocalizations.of(context)!.continueBtn),
                ),
              ],
            ),
            SizedBox(height: 20 + MediaQuery.of(context).viewInsets.bottom),
          ],
        ),
      ),
    );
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
            builder: addDeviceSheetBuilder,
            isScrollControlled: true,
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
