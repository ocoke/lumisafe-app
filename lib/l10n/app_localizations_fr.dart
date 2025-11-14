// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get helloWorld => 'Bonjour le monde !';

  @override
  String get devices => 'Appareil';

  @override
  String get activities => 'Activité';

  @override
  String get account => 'Compte';

  @override
  String get home => 'Accueil';

  @override
  String get confirmBtn => 'Confirmer';

  @override
  String get continueBtn => 'Continuer';

  @override
  String get cancelBtn => 'Annuler';

  @override
  String get addADevice => 'Ajouter un appareil';

  @override
  String get addDeviceDescription =>
      'Saisissez le code d\'appairage de l\'appareil pour l\'ajouter.';

  @override
  String get notVerified => 'non vérifié';

  @override
  String get refresh => 'Actualiser';

  @override
  String get dismiss => 'Rejeter';

  @override
  String get resendEmail => 'Renvoyer l\'e-mail';

  @override
  String get emailResent => 'Le lien de vérification par e-mail a été renvoyé.';

  @override
  String get emailResentError =>
      'Impossible d\'envoyer le lien de vérification par e-mail.';

  @override
  String get verifyEmail => 'Veuillez vérifier votre adresse e-mail';

  @override
  String get verifyEmailDescription =>
      'Nous vous avons envoyé un e-mail contenant un lien pour vérifier votre adresse e-mail. Veuillez cliquer sur le lien dans l\'e-mail pour vérifier votre adresse e-mail.';

  @override
  String get signInContinue => 'Connectez-vous pour continuer';

  @override
  String get continueWithEmail => 'Continuer avec l\'e-mail';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get continueWithApple => 'Continuer avec Apple';

  @override
  String get addADevicefromOTP => 'Ajouter un appareil à partir du code OTP';

  @override
  String get addADevicefromQR => 'Ajouter un appareil à partir du code QR';

  @override
  String get addADevicefromQRDescription =>
      'Scannez le code QR de l\'appareil pour ajouter un appareil.';

  @override
  String get chooseConnectionMethod => 'Choisissez la méthode de connexion';

  @override
  String get setupWithWifi => 'Configurer avec le Wi-Fi';

  @override
  String get pleaseWait => 'Veuillez patienter...';

  @override
  String get userNotVerified => 'L\'utilisateur n\'est pas vérifié';

  @override
  String get signInOrVerifyToContinue =>
      'Veuillez vous connecter ou vérifier votre compte pour continuer.';

  @override
  String get deviceNotFound => 'Appareil non trouvé';

  @override
  String get devicePairNotExist =>
      'L\'appareil que vous essayez d\'appairer n\'existe pas.';

  @override
  String get closeBtn => 'Fermer';

  @override
  String get error => 'Erreur';

  @override
  String get unableToFetchDevice =>
      'Impossible de récupérer l\'état de l\'appareil. Veuillez vérifier vos autorisations et réessayer.';

  @override
  String get deviceAlreadyPaired =>
      'L\'appareil est appairé avec un autre utilisateur';

  @override
  String get pairWithNewDevice => 'Appairer avec le nouvel appareil Lumisafe';

  @override
  String get deviceAlreadyPairedDescription =>
      'Cet appareil est déjà appairé avec un autre utilisateur. Pour continuer, veuillez contacter le propriétaire actuel pour le désappairer.\n\nSi vous êtes le propriétaire, naviguez vers Appareil > [ID de l\'appareil] > Paramètres > Supprimer pour désappairer. Pour obtenir de l\'aide ou si ceci est une erreur, veuillez contacter le support à support@lumisafe.app.';

  @override
  String get deviceID => 'ID de l\'appareil';

  @override
  String get deviceName => 'Nom de l\'appareil';

  @override
  String get location => 'Emplacement';

  @override
  String get addNewLocation => 'Ajouter un nouvel emplacement';

  @override
  String get locationName => 'Nom de l\'emplacement';

  @override
  String locationHasBeenAdded(String locationName) {
    return 'L\'emplacement $locationName a été ajouté.';
  }

  @override
  String locationAlreadyExist(String locationName) {
    return 'L\'emplacement $locationName existe déjà.';
  }

  @override
  String get addBtn => 'Ajouter';

  @override
  String get failedToPairDevice =>
      'Échec de l\'appairage de l\'appareil. Veuillez vérifier vos autorisations et réessayer.';

  @override
  String get chooseConnectionMethodForDevice =>
      'Choisissez la méthode de connexion pour l\'appareil';

  @override
  String get wifi => 'Wi-Fi';

  @override
  String get ethernet => 'Ethernet';

  @override
  String get deviceWillUseWiFi =>
      'L\'appareil utilisera le Wi-Fi pour se connecter au réseau. Pour l\'appareil qui ne s\'est pas connecté au réseau.';

  @override
  String get deviceWillUseEthernet =>
      'L\'appareil utilisera Ethernet pour se connecter au réseau. Pour l\'appareil qui est déjà connecté via Ethernet.';

  @override
  String get enterOneTimeCode => 'Saisir le code à usage unique';

  @override
  String get enterDeviceID => 'Saisir l\'ID de l\'appareil';

  @override
  String get or => 'ou';

  @override
  String get name => 'Nom';

  @override
  String get status => 'Statut';

  @override
  String get uptime => 'Temps de fonctionnement';

  @override
  String get recentActivities => 'Activités récentes';

  @override
  String get noDevicesFound => 'Aucun appareil trouvé';

  @override
  String get unnamedDevice => 'Appareil sans nom';

  @override
  String get active => 'Actif';

  @override
  String get inactive => 'Inactif';

  @override
  String get unknownLocation => 'Emplacement inconnu';

  @override
  String get welcomeToLumisafe => 'Bienvenue chez Lumisafe';

  @override
  String get signinToView =>
      'Connectez-vous pour voir vos appareils et activités.';

  @override
  String get signin => 'Se connecter';

  @override
  String get alreadySignedIn => 'Déjà connecté';

  @override
  String get alreadySignedInDesc =>
      'Vous êtes déjà connecté avec votre compte Lumisafe.';
}
