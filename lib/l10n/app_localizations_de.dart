// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get helloWorld => 'Hallo Welt!';

  @override
  String get devices => 'Gerät';

  @override
  String get activities => 'Aktivität';

  @override
  String get account => 'Konto';

  @override
  String get home => 'Startseite';

  @override
  String get confirmBtn => 'Bestätigen';

  @override
  String get continueBtn => 'Weiter';

  @override
  String get cancelBtn => 'Abbrechen';

  @override
  String get addADevice => 'Gerät hinzufügen';

  @override
  String get addDeviceDescription =>
      'Geben Sie den Gerätekopplungscode ein, um ein Gerät hinzuzufügen.';

  @override
  String get notVerified => 'nicht verifiziert';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get dismiss => 'Verwerfen';

  @override
  String get resendEmail => 'E-Mail erneut senden';

  @override
  String get emailResent =>
      'Der E-Mail-Verifizierungslink wurde erneut gesendet.';

  @override
  String get emailResentError =>
      'Der E-Mail-Verifizierungslink konnte nicht gesendet werden.';

  @override
  String get verifyEmail => 'Bitte bestätigen Sie Ihre E-Mail-Adresse';

  @override
  String get verifyEmailDescription =>
      'Wir haben Ihnen eine E-Mail mit einem Link zur Bestätigung Ihrer E-Mail-Adresse gesendet. Bitte klicken Sie auf den Link in der E-Mail, um Ihre E-Mail-Adresse zu bestätigen.';

  @override
  String get signInContinue => 'Zum Fortfahren anmelden';

  @override
  String get continueWithEmail => 'Mit E-Mail fortfahren';

  @override
  String get continueWithGoogle => 'Mit Google fortfahren';

  @override
  String get continueWithApple => 'Mit Apple fortfahren';

  @override
  String get addADevicefromOTP => 'Gerät mittels OTP-Code hinzufügen';

  @override
  String get addADevicefromQR => 'Gerät mittels QR-Code hinzufügen';

  @override
  String get addADevicefromQRDescription =>
      'Scannen Sie den QR-Code des Geräts, um ein Gerät hinzuzufügen.';

  @override
  String get chooseConnectionMethod => 'Verbindungsmethode auswählen';

  @override
  String get setupWithWifi => 'Mit WLAN einrichten';

  @override
  String get pleaseWait => 'Bitte warten...';

  @override
  String get userNotVerified => 'Der Benutzer ist nicht verifiziert';

  @override
  String get signInOrVerifyToContinue =>
      'Bitte melden Sie sich an oder verifizieren Sie Ihr Konto, um fortzufahren.';

  @override
  String get deviceNotFound => 'Gerät nicht gefunden';

  @override
  String get devicePairNotExist =>
      'Das Gerät, das Sie koppeln möchten, existiert nicht.';

  @override
  String get closeBtn => 'Schließen';

  @override
  String get error => 'Fehler';

  @override
  String get unableToFetchDevice =>
      'Gerätestatus konnte nicht abgerufen werden. Bitte überprüfen Sie Ihre Berechtigungen und versuchen Sie es erneut.';

  @override
  String get deviceAlreadyPaired =>
      'Gerät ist mit einem anderen Benutzer gekoppelt';

  @override
  String get pairWithNewDevice => 'Mit dem neuen Lumisafe-Gerät koppeln';

  @override
  String get deviceAlreadyPairedDescription =>
      'Dieses Gerät ist bereits mit einem anderen Benutzer gekoppelt. Um fortzufahren, kontaktieren Sie bitte den aktuellen Besitzer, um die Kopplung aufzuheben.\n\nWenn Sie der Besitzer sind, navigieren Sie zu Gerät > [Geräte-ID] > Einstellungen > Löschen, um die Kopplung aufzuheben. Für Unterstützung oder falls dies ein Fehler ist, kontaktieren Sie bitte den Support unter support@lumisafe.app.';

  @override
  String get deviceID => 'Geräte-ID';

  @override
  String get deviceName => 'Gerätename';

  @override
  String get location => 'Standort';

  @override
  String get addNewLocation => 'Neuen Standort hinzufügen';

  @override
  String get locationName => 'Standortname';

  @override
  String locationHasBeenAdded(String locationName) {
    return 'Der Standort $locationName wurde hinzugefügt.';
  }

  @override
  String locationAlreadyExist(String locationName) {
    return 'Der Standort $locationName existiert bereits.';
  }

  @override
  String get addBtn => 'Hinzufügen';

  @override
  String get failedToPairDevice =>
      'Kopplung des Geräts fehlgeschlagen. Bitte überprüfen Sie Ihre Berechtigungen und versuchen Sie es erneut.';

  @override
  String get chooseConnectionMethodForDevice =>
      'Wählen Sie die Verbindungsmethode für das Gerät';

  @override
  String get wifi => 'WLAN';

  @override
  String get ethernet => 'Ethernet';

  @override
  String get deviceWillUseWiFi =>
      'Das Gerät verwendet WLAN, um sich mit dem Netzwerk zu verbinden. Für Geräte, die noch nicht mit dem Netzwerk verbunden sind.';

  @override
  String get deviceWillUseEthernet =>
      'Das Gerät verwendet Ethernet, um sich mit dem Netzwerk zu verbinden. Für Geräte, die bereits über Ethernet verbunden sind.';

  @override
  String get enterOneTimeCode => 'Einmalcode eingeben';

  @override
  String get enterDeviceID => 'Geräte-ID eingeben';

  @override
  String get or => 'oder';

  @override
  String get name => 'Name';

  @override
  String get status => 'Status';

  @override
  String get uptime => 'Betriebszeit';

  @override
  String get recentActivities => 'Letzte Aktivitäten';

  @override
  String get noDevicesFound => 'Keine Geräte gefunden';

  @override
  String get unnamedDevice => 'Unbenanntes Gerät';

  @override
  String get active => 'Aktiv';

  @override
  String get inactive => 'Inaktiv';

  @override
  String get unknownLocation => 'Unbekannter Standort';

  @override
  String get welcomeToLumisafe => 'Willkommen bei Lumisafe';

  @override
  String get signinToView =>
      'Melden Sie sich an, um Ihre Geräte und Aktivitäten anzuzeigen.';

  @override
  String get signin => 'Anmelden';

  @override
  String get alreadySignedIn => 'Bereits angemeldet';

  @override
  String get alreadySignedInDesc =>
      'Sie sind bereits mit Ihrem Lumisafe-Konto angemeldet.';
}
