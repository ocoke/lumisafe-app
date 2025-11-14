// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get helloWorld => 'Hello World!';

  @override
  String get devices => 'Device';

  @override
  String get activities => 'Activity';

  @override
  String get account => 'Account';

  @override
  String get home => 'Home';

  @override
  String get confirmBtn => 'Confirm';

  @override
  String get continueBtn => 'Continue';

  @override
  String get cancelBtn => 'Cancel';

  @override
  String get addADevice => 'Add a device';

  @override
  String get addDeviceDescription =>
      'Enter the device pairing code to add a device.';

  @override
  String get notVerified => 'not verified';

  @override
  String get refresh => 'Refresh';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get resendEmail => 'Resend Email';

  @override
  String get emailResent => 'The email verification link was resent.';

  @override
  String get emailResentError =>
      'The email verification link was unable to send.';

  @override
  String get verifyEmail => 'Please verify your email address';

  @override
  String get verifyEmailDescription =>
      'We have sent you an email with a link to verify your email address. Please click the link in the email to verify your email address.';

  @override
  String get signInContinue => 'Sign in to continue';

  @override
  String get continueWithEmail => 'Continue with Email';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get addADevicefromOTP => 'Add a device from OTP code';

  @override
  String get addADevicefromQR => 'Add a device from QR code';

  @override
  String get addADevicefromQRDescription =>
      'Scan the device QR code to add a device.';

  @override
  String get chooseConnectionMethod => 'Choose the connection method';

  @override
  String get setupWithWifi => 'Setup with Wi-Fi';

  @override
  String get pleaseWait => 'Please wait...';

  @override
  String get userNotVerified => 'The user is not verified';

  @override
  String get signInOrVerifyToContinue =>
      'Please sign in or verify your account to continue.';

  @override
  String get deviceNotFound => 'Device not found';

  @override
  String get devicePairNotExist =>
      'The device you are trying to pair with does not exist.';

  @override
  String get closeBtn => 'Close';

  @override
  String get error => 'Error';

  @override
  String get unableToFetchDevice =>
      'Unable to fetch device status. Please check your permissions and try again.';

  @override
  String get deviceAlreadyPaired => 'Device is paired with another user';

  @override
  String get pairWithNewDevice => 'Pair with the new Lumisafe device';

  @override
  String get deviceAlreadyPairedDescription =>
      'This device is already paired with another user. To proceed, please contact the current owner to unpair it. \n\nIf you’re the owner, navigate to Device > [Device ID] > Settings > Delete to unpair. For assistance or if this is an error, please contact support at support@lumisafe.app.';

  @override
  String get deviceID => 'Device ID';

  @override
  String get deviceName => 'Device Name';

  @override
  String get location => 'Location';

  @override
  String get addNewLocation => 'Add new location';

  @override
  String get locationName => 'Location Name';

  @override
  String locationHasBeenAdded(String locationName) {
    return 'The location $locationName has been added.';
  }

  @override
  String locationAlreadyExist(String locationName) {
    return 'The location $locationName already exists.';
  }

  @override
  String get addBtn => 'Add';

  @override
  String get failedToPairDevice =>
      'Failed to pair the device. Please check your permissions and try again.';

  @override
  String get chooseConnectionMethodForDevice =>
      'Choose the connection method for the device';

  @override
  String get wifi => 'Wi-Fi';

  @override
  String get ethernet => 'Ethernet';

  @override
  String get deviceWillUseWiFi =>
      'The device would use Wi-Fi to connect to the network. For the device that has not connected to the network.';

  @override
  String get deviceWillUseEthernet =>
      'The device would use Ethernet to connect to the network. For the device which is already connected via Ethernet.';

  @override
  String get enterOneTimeCode => 'Enter one-time code';

  @override
  String get enterDeviceID => 'Enter device ID';

  @override
  String get or => 'or';

  @override
  String get name => 'Name';

  @override
  String get status => 'Status';

  @override
  String get uptime => 'Uptime';

  @override
  String get recentActivities => 'Recent activities';

  @override
  String get noDevicesFound => 'No devices found';

  @override
  String get unnamedDevice => 'Unnamed Device';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get unknownLocation => 'Unknown Location';

  @override
  String get welcomeToLumisafe => 'Welcome to Lumisafe';

  @override
  String get signinToView => 'Sign in to view your devices and activities.';

  @override
  String get signin => 'Sign in';

  @override
  String get alreadySignedIn => 'Already signed in';

  @override
  String get alreadySignedInDesc =>
      'You are already signed in with your Lumisafe account.';
}
