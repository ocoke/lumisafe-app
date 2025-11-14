import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('es', 'ES'),
    Locale('es', 'MX'),
    Locale('fr'),
    Locale('zh'),
    Locale('zh', 'CN'),
    Locale('zh', 'TW')
  ];

  /// The conventional newborn programmer greeting
  ///
  /// In en, this message translates to:
  /// **'Hello World!'**
  String get helloWorld;

  /// The title of the devices page / label of the navigation bar
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get devices;

  /// The title of the activities page / label of the navigation bar
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activities;

  /// The title of the account page / label of the navigation bar
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// The title of the home page / label of the navigation bar
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// The title of the confirm button
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmBtn;

  /// The title of the continue button
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// The title of the cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelBtn;

  /// The title of the adding device page
  ///
  /// In en, this message translates to:
  /// **'Add a device'**
  String get addADevice;

  /// The instruction of adding a device
  ///
  /// In en, this message translates to:
  /// **'Enter the device pairing code to add a device.'**
  String get addDeviceDescription;

  /// The status of the account, indicating that the account is not verified
  ///
  /// In en, this message translates to:
  /// **'not verified'**
  String get notVerified;

  /// The title of the refresh button
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// The title of the dismiss button
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// The title of the resend email button
  ///
  /// In en, this message translates to:
  /// **'Resend Email'**
  String get resendEmail;

  /// The message indicating that the email verification link was resent
  ///
  /// In en, this message translates to:
  /// **'The email verification link was resent.'**
  String get emailResent;

  /// The message indicating that the email verification link was unable to send
  ///
  /// In en, this message translates to:
  /// **'The email verification link was unable to send.'**
  String get emailResentError;

  /// The message indicating that the user should verify the email address
  ///
  /// In en, this message translates to:
  /// **'Please verify your email address'**
  String get verifyEmail;

  /// The instruction of verifying the email address
  ///
  /// In en, this message translates to:
  /// **'We have sent you an email with a link to verify your email address. Please click the link in the email to verify your email address.'**
  String get verifyEmailDescription;

  /// The message indicating that the user should sign in to continue
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get signInContinue;

  /// The title of the continue with email button
  ///
  /// In en, this message translates to:
  /// **'Continue with Email'**
  String get continueWithEmail;

  /// The title of the continue with Google button
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// The title of the continue with Apple button
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// The title of the add device from OTP page
  ///
  /// In en, this message translates to:
  /// **'Add a device from OTP code'**
  String get addADevicefromOTP;

  /// The title of the add device from QR page
  ///
  /// In en, this message translates to:
  /// **'Add a device from QR code'**
  String get addADevicefromQR;

  /// The instruction of adding a device from QR code
  ///
  /// In en, this message translates to:
  /// **'Scan the device QR code to add a device.'**
  String get addADevicefromQRDescription;

  /// The title of the choose a device page
  ///
  /// In en, this message translates to:
  /// **'Choose the connection method'**
  String get chooseConnectionMethod;

  /// The title of the setup with Wi-Fi button
  ///
  /// In en, this message translates to:
  /// **'Setup with Wi-Fi'**
  String get setupWithWifi;

  /// The message indicating that the user should wait
  ///
  /// In en, this message translates to:
  /// **'Please wait...'**
  String get pleaseWait;

  /// The message indicating that the user is not verified
  ///
  /// In en, this message translates to:
  /// **'The user is not verified'**
  String get userNotVerified;

  /// The message indicating that the user should sign in or verify the account to continue
  ///
  /// In en, this message translates to:
  /// **'Please sign in or verify your account to continue.'**
  String get signInOrVerifyToContinue;

  /// The message indicating that the device is not found
  ///
  /// In en, this message translates to:
  /// **'Device not found'**
  String get deviceNotFound;

  /// The message indicating that the device the user is trying to pair with does not exist
  ///
  /// In en, this message translates to:
  /// **'The device you are trying to pair with does not exist.'**
  String get devicePairNotExist;

  /// The title of the close button
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeBtn;

  /// The title of the error message
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// The message indicating that the app is unable to fetch the device status
  ///
  /// In en, this message translates to:
  /// **'Unable to fetch device status. Please check your permissions and try again.'**
  String get unableToFetchDevice;

  /// The message indicating that the device is paired with another user
  ///
  /// In en, this message translates to:
  /// **'Device is paired with another user'**
  String get deviceAlreadyPaired;

  /// The title of the pair with new device page
  ///
  /// In en, this message translates to:
  /// **'Pair with the new Lumisafe device'**
  String get pairWithNewDevice;

  /// The instruction of unpairing the device
  ///
  /// In en, this message translates to:
  /// **'This device is already paired with another user. To proceed, please contact the current owner to unpair it. \n\nIf you’re the owner, navigate to Device > [Device ID] > Settings > Delete to unpair. For assistance or if this is an error, please contact support at support@lumisafe.app.'**
  String get deviceAlreadyPairedDescription;

  /// The title of the device ID
  ///
  /// In en, this message translates to:
  /// **'Device ID'**
  String get deviceID;

  /// The title of the device name
  ///
  /// In en, this message translates to:
  /// **'Device Name'**
  String get deviceName;

  /// The title of the location
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// The title of the add new location button
  ///
  /// In en, this message translates to:
  /// **'Add new location'**
  String get addNewLocation;

  /// The title of the location name
  ///
  /// In en, this message translates to:
  /// **'Location Name'**
  String get locationName;

  /// The message indicating that the location has been added
  ///
  /// In en, this message translates to:
  /// **'The location {locationName} has been added.'**
  String locationHasBeenAdded(String locationName);

  /// The message indicating that the location already exists
  ///
  /// In en, this message translates to:
  /// **'The location {locationName} already exists.'**
  String locationAlreadyExist(String locationName);

  /// The title of the add button
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addBtn;

  /// The message indicating that the app is failed to pair the device
  ///
  /// In en, this message translates to:
  /// **'Failed to pair the device. Please check your permissions and try again.'**
  String get failedToPairDevice;

  /// The title of the choose connection method page
  ///
  /// In en, this message translates to:
  /// **'Choose the connection method for the device'**
  String get chooseConnectionMethodForDevice;

  /// The title of the Wi-Fi connection method
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get wifi;

  /// The title of the Ethernet connection method
  ///
  /// In en, this message translates to:
  /// **'Ethernet'**
  String get ethernet;

  /// The message indicating that the device would use Wi-Fi to connect to the network
  ///
  /// In en, this message translates to:
  /// **'The device would use Wi-Fi to connect to the network. For the device that has not connected to the network.'**
  String get deviceWillUseWiFi;

  /// The message indicating that the device would use Ethernet to connect to the network
  ///
  /// In en, this message translates to:
  /// **'The device would use Ethernet to connect to the network. For the device which is already connected via Ethernet.'**
  String get deviceWillUseEthernet;

  /// The title of the enter one-time code page
  ///
  /// In en, this message translates to:
  /// **'Enter one-time code'**
  String get enterOneTimeCode;

  /// The title of the enter device ID page
  ///
  /// In en, this message translates to:
  /// **'Enter device ID'**
  String get enterDeviceID;

  /// The conjunction word
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// The title of the device name field
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// The title of the device status field
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// The title of the device uptime field
  ///
  /// In en, this message translates to:
  /// **'Uptime'**
  String get uptime;

  /// The title of the recent activities section
  ///
  /// In en, this message translates to:
  /// **'Recent activities'**
  String get recentActivities;

  /// The message indicating that no devices were found
  ///
  /// In en, this message translates to:
  /// **'No devices found'**
  String get noDevicesFound;

  /// The message indicating that the device is unnamed
  ///
  /// In en, this message translates to:
  /// **'Unnamed Device'**
  String get unnamedDevice;

  /// The status of the device, indicating that the device is active
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// The status of the device, indicating that the device is inactive
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// The message indicating that the location is unknown
  ///
  /// In en, this message translates to:
  /// **'Unknown Location'**
  String get unknownLocation;

  /// The title of the welcome page
  ///
  /// In en, this message translates to:
  /// **'Welcome to Lumisafe'**
  String get welcomeToLumisafe;

  /// The message indicating that the user should sign in to view the devices and activities
  ///
  /// In en, this message translates to:
  /// **'Sign in to view your devices and activities.'**
  String get signinToView;

  /// The title of the sign in button
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signin;

  /// The message indicating that the user is already signed in
  ///
  /// In en, this message translates to:
  /// **'Already signed in'**
  String get alreadySignedIn;

  /// The message indicating that the user is already signed in and should sign out to switch accounts
  ///
  /// In en, this message translates to:
  /// **'You are already signed in with your Lumisafe account.'**
  String get alreadySignedInDesc;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es', 'fr', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'es':
      {
        switch (locale.countryCode) {
          case 'ES':
            return AppLocalizationsEsEs();
          case 'MX':
            return AppLocalizationsEsMx();
        }
        break;
      }
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'CN':
            return AppLocalizationsZhCn();
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
