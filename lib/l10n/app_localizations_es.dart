// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get helloWorld => '¡Hola Mundo!';

  @override
  String get devices => 'Dispositivo';

  @override
  String get activities => 'Actividad';

  @override
  String get account => 'Cuenta';

  @override
  String get home => 'Inicio';

  @override
  String get confirmBtn => 'Confirmar';

  @override
  String get continueBtn => 'Continuar';

  @override
  String get cancelBtn => 'Cancelar';

  @override
  String get addADevice => 'Añadir un dispositivo';

  @override
  String get addDeviceDescription =>
      'Introduce el código de emparejamiento del dispositivo para añadirlo.';

  @override
  String get notVerified => 'no verificado';

  @override
  String get refresh => 'Actualizar';

  @override
  String get dismiss => 'Descartar';

  @override
  String get resendEmail => 'Reenviar correo electrónico';

  @override
  String get emailResent =>
      'El enlace de verificación por correo electrónico ha sido reenviado.';

  @override
  String get emailResentError =>
      'No se pudo enviar el enlace de verificación por correo electrónico.';

  @override
  String get verifyEmail =>
      'Por favor, verifica tu dirección de correo electrónico';

  @override
  String get verifyEmailDescription =>
      'Te hemos enviado un correo electrónico con un enlace para verificar tu dirección de correo electrónico. Por favor, haz clic en el enlace del correo electrónico para verificar tu dirección.';

  @override
  String get signInContinue => 'Inicia sesión para continuar';

  @override
  String get continueWithEmail => 'Continuar con Correo electrónico';

  @override
  String get continueWithGoogle => 'Continuar con Google';

  @override
  String get continueWithApple => 'Continuar con Apple';

  @override
  String get addADevicefromOTP => 'Añadir un dispositivo desde código OTP';

  @override
  String get addADevicefromQR => 'Añadir un dispositivo desde código QR';

  @override
  String get addADevicefromQRDescription =>
      'Escanea el código QR del dispositivo para añadirlo.';

  @override
  String get chooseConnectionMethod => 'Elige el método de conexión';

  @override
  String get setupWithWifi => 'Configurar con Wi-Fi';

  @override
  String get pleaseWait => 'Por favor, espera...';

  @override
  String get userNotVerified => 'El usuario no está verificado';

  @override
  String get signInOrVerifyToContinue =>
      'Por favor, inicia sesión o verifica tu cuenta para continuar.';

  @override
  String get deviceNotFound => 'Dispositivo no encontrado';

  @override
  String get devicePairNotExist =>
      'El dispositivo con el que intentas emparejar no existe.';

  @override
  String get closeBtn => 'Cerrar';

  @override
  String get error => 'Error';

  @override
  String get unableToFetchDevice =>
      'No se pudo obtener el estado del dispositivo. Por favor, comprueba tus permisos e inténtalo de nuevo.';

  @override
  String get deviceAlreadyPaired =>
      'El dispositivo está emparejado con otro usuario';

  @override
  String get pairWithNewDevice => 'Emparejar con el nuevo dispositivo Lumisafe';

  @override
  String get deviceAlreadyPairedDescription =>
      'Este dispositivo ya está emparejado con otro usuario. Para continuar, por favor, contacta al propietario actual para desemparejarlo. \n\nSi eres el propietario, navega a Dispositivo > [ID del dispositivo] > Ajustes > Eliminar para desemparejar. Para obtener ayuda o si esto es un error, por favor, contacta con soporte en support@lumisafe.app.';

  @override
  String get deviceID => 'ID del dispositivo';

  @override
  String get deviceName => 'Nombre del dispositivo';

  @override
  String get location => 'Ubicación';

  @override
  String get addNewLocation => 'Añadir nueva ubicación';

  @override
  String get locationName => 'Nombre de la ubicación';

  @override
  String locationHasBeenAdded(String locationName) {
    return 'La ubicación $locationName ha sido añadida.';
  }

  @override
  String locationAlreadyExist(String locationName) {
    return 'La ubicación $locationName ya existe.';
  }

  @override
  String get addBtn => 'Añadir';

  @override
  String get failedToPairDevice =>
      'Error al emparejar el dispositivo. Por favor, comprueba tus permisos e inténtalo de nuevo.';

  @override
  String get chooseConnectionMethodForDevice =>
      'Elige el método de conexión para el dispositivo';

  @override
  String get wifi => 'Wi-Fi';

  @override
  String get ethernet => 'Ethernet';

  @override
  String get deviceWillUseWiFi =>
      'El dispositivo usará Wi-Fi para conectarse a la red. Para dispositivos que aún no se han conectado a la red.';

  @override
  String get deviceWillUseEthernet =>
      'El dispositivo usará Ethernet para conectarse a la red. Para dispositivos que ya están conectados vía Ethernet.';

  @override
  String get enterOneTimeCode => 'Introduce el código de un solo uso';

  @override
  String get enterDeviceID => 'Introduce el ID del dispositivo';

  @override
  String get or => 'o';

  @override
  String get name => 'Nombre';

  @override
  String get status => 'Estado';

  @override
  String get uptime => 'Tiempo de actividad';

  @override
  String get recentActivities => 'Actividades recientes';

  @override
  String get noDevicesFound => 'No se encontraron dispositivos';

  @override
  String get unnamedDevice => 'Dispositivo sin nombre';

  @override
  String get active => 'Activo';

  @override
  String get inactive => 'Inactivo';

  @override
  String get unknownLocation => 'Ubicación desconocida';

  @override
  String get welcomeToLumisafe => 'Bienvenido a Lumisafe';

  @override
  String get signinToView =>
      'Inicia sesión para ver tus dispositivos y actividades.';

  @override
  String get signin => 'Iniciar sesión';

  @override
  String get alreadySignedIn => 'Ya has iniciado sesión';

  @override
  String get alreadySignedInDesc =>
      'Ya has iniciado sesión con tu cuenta de Lumisafe.';
}

/// The translations for Spanish Castilian, as used in Spain (`es_ES`).
class AppLocalizationsEsEs extends AppLocalizationsEs {
  AppLocalizationsEsEs() : super('es_ES');

  @override
  String get helloWorld => '¡Hola Mundo!';

  @override
  String get devices => 'Dispositivo';

  @override
  String get activities => 'Actividad';

  @override
  String get account => 'Cuenta';

  @override
  String get home => 'Inicio';

  @override
  String get confirmBtn => 'Confirmar';

  @override
  String get continueBtn => 'Continuar';

  @override
  String get cancelBtn => 'Cancelar';

  @override
  String get addADevice => 'Añadir un dispositivo';

  @override
  String get addDeviceDescription =>
      'Introduce el código de emparejamiento del dispositivo para añadirlo.';

  @override
  String get notVerified => 'no verificado';

  @override
  String get refresh => 'Actualizar';

  @override
  String get dismiss => 'Descartar';

  @override
  String get resendEmail => 'Reenviar correo electrónico';

  @override
  String get emailResent =>
      'El enlace de verificación por correo electrónico ha sido reenviado.';

  @override
  String get emailResentError =>
      'No se pudo enviar el enlace de verificación por correo electrónico.';

  @override
  String get verifyEmail =>
      'Por favor, verifica tu dirección de correo electrónico';

  @override
  String get verifyEmailDescription =>
      'Te hemos enviado un correo electrónico con un enlace para verificar tu dirección de correo electrónico. Por favor, haz clic en el enlace del correo electrónico para verificar tu dirección.';

  @override
  String get signInContinue => 'Inicia sesión para continuar';

  @override
  String get continueWithEmail => 'Continuar con Correo electrónico';

  @override
  String get continueWithGoogle => 'Continuar con Google';

  @override
  String get continueWithApple => 'Continuar con Apple';

  @override
  String get addADevicefromOTP => 'Añadir un dispositivo desde código OTP';

  @override
  String get addADevicefromQR => 'Añadir un dispositivo desde código QR';

  @override
  String get addADevicefromQRDescription =>
      'Escanea el código QR del dispositivo para añadirlo.';

  @override
  String get chooseConnectionMethod => 'Elige el método de conexión';

  @override
  String get setupWithWifi => 'Configurar con Wi-Fi';

  @override
  String get pleaseWait => 'Por favor, espera...';

  @override
  String get userNotVerified => 'El usuario no está verificado';

  @override
  String get signInOrVerifyToContinue =>
      'Por favor, inicia sesión o verifica tu cuenta para continuar.';

  @override
  String get deviceNotFound => 'Dispositivo no encontrado';

  @override
  String get devicePairNotExist =>
      'El dispositivo con el que intentas emparejar no existe.';

  @override
  String get closeBtn => 'Cerrar';

  @override
  String get error => 'Error';

  @override
  String get unableToFetchDevice =>
      'No se pudo obtener el estado del dispositivo. Por favor, comprueba tus permisos e inténtalo de nuevo.';

  @override
  String get deviceAlreadyPaired =>
      'El dispositivo está emparejado con otro usuario';

  @override
  String get pairWithNewDevice => 'Emparejar con el nuevo dispositivo Lumisafe';

  @override
  String get deviceAlreadyPairedDescription =>
      'Este dispositivo ya está emparejado con otro usuario. Para continuar, por favor, contacta al propietario actual para desemparejarlo. \n\nSi eres el propietario, navega a Dispositivo > [ID del dispositivo] > Ajustes > Eliminar para desemparejar. Para obtener ayuda o si esto es un error, por favor, contacta con soporte en support@lumisafe.app.';

  @override
  String get deviceID => 'ID del dispositivo';

  @override
  String get deviceName => 'Nombre del dispositivo';

  @override
  String get location => 'Ubicación';

  @override
  String get addNewLocation => 'Añadir nueva ubicación';

  @override
  String get locationName => 'Nombre de la ubicación';

  @override
  String locationHasBeenAdded(String locationName) {
    return 'La ubicación $locationName ha sido añadida.';
  }

  @override
  String locationAlreadyExist(String locationName) {
    return 'La ubicación $locationName ya existe.';
  }

  @override
  String get addBtn => 'Añadir';

  @override
  String get failedToPairDevice =>
      'Error al emparejar el dispositivo. Por favor, comprueba tus permisos e inténtalo de nuevo.';

  @override
  String get chooseConnectionMethodForDevice =>
      'Elige el método de conexión para el dispositivo';

  @override
  String get wifi => 'Wi-Fi';

  @override
  String get ethernet => 'Ethernet';

  @override
  String get deviceWillUseWiFi =>
      'El dispositivo usará Wi-Fi para conectarse a la red. Para dispositivos que aún no se han conectado a la red.';

  @override
  String get deviceWillUseEthernet =>
      'El dispositivo usará Ethernet para conectarse a la red. Para dispositivos que ya están conectados vía Ethernet.';

  @override
  String get enterOneTimeCode => 'Introduce el código de un solo uso';

  @override
  String get enterDeviceID => 'Introduce el ID del dispositivo';

  @override
  String get or => 'o';

  @override
  String get name => 'Nombre';

  @override
  String get status => 'Estado';

  @override
  String get uptime => 'Tiempo de actividad';

  @override
  String get recentActivities => 'Actividades recientes';

  @override
  String get noDevicesFound => 'No se encontraron dispositivos';

  @override
  String get unnamedDevice => 'Dispositivo sin nombre';

  @override
  String get active => 'Activo';

  @override
  String get inactive => 'Inactivo';

  @override
  String get unknownLocation => 'Ubicación desconocida';

  @override
  String get welcomeToLumisafe => 'Bienvenido a Lumisafe';

  @override
  String get signinToView =>
      'Inicia sesión para ver tus dispositivos y actividades.';

  @override
  String get signin => 'Iniciar sesión';

  @override
  String get alreadySignedIn => 'Ya has iniciado sesión';

  @override
  String get alreadySignedInDesc =>
      'Ya has iniciado sesión con tu cuenta de Lumisafe.';
}

/// The translations for Spanish Castilian, as used in Mexico (`es_MX`).
class AppLocalizationsEsMx extends AppLocalizationsEs {
  AppLocalizationsEsMx() : super('es_MX');

  @override
  String get helloWorld => '¡Hola Mundo!';

  @override
  String get devices => 'Dispositivo';

  @override
  String get activities => 'Actividad';

  @override
  String get account => 'Cuenta';

  @override
  String get home => 'Inicio';

  @override
  String get confirmBtn => 'Confirmar';

  @override
  String get continueBtn => 'Continuar';

  @override
  String get cancelBtn => 'Cancelar';

  @override
  String get addADevice => 'Añadir un dispositivo';

  @override
  String get addDeviceDescription =>
      'Introduce el código de emparejamiento del dispositivo para añadirlo.';

  @override
  String get notVerified => 'no verificado';

  @override
  String get refresh => 'Actualizar';

  @override
  String get dismiss => 'Descartar';

  @override
  String get resendEmail => 'Reenviar correo electrónico';

  @override
  String get emailResent =>
      'El enlace de verificación por correo electrónico ha sido reenviado.';

  @override
  String get emailResentError =>
      'No se pudo enviar el enlace de verificación por correo electrónico.';

  @override
  String get verifyEmail =>
      'Por favor, verifica tu dirección de correo electrónico';

  @override
  String get verifyEmailDescription =>
      'Te hemos enviado un correo electrónico con un enlace para verificar tu dirección de correo electrónico. Por favor, haz clic en el enlace del correo electrónico para verificar tu dirección.';

  @override
  String get signInContinue => 'Inicia sesión para continuar';

  @override
  String get continueWithEmail => 'Continuar con Correo electrónico';

  @override
  String get continueWithGoogle => 'Continuar con Google';

  @override
  String get continueWithApple => 'Continuar con Apple';

  @override
  String get addADevicefromOTP => 'Añadir un dispositivo desde código OTP';

  @override
  String get addADevicefromQR => 'Añadir un dispositivo desde código QR';

  @override
  String get addADevicefromQRDescription =>
      'Escanea el código QR del dispositivo para añadirlo.';

  @override
  String get chooseConnectionMethod => 'Elige el método de conexión';

  @override
  String get setupWithWifi => 'Configurar con Wi-Fi';

  @override
  String get pleaseWait => 'Por favor, espera...';

  @override
  String get userNotVerified => 'El usuario no está verificado';

  @override
  String get signInOrVerifyToContinue =>
      'Por favor, inicia sesión o verifica tu cuenta para continuar.';

  @override
  String get deviceNotFound => 'Dispositivo no encontrado';

  @override
  String get devicePairNotExist =>
      'El dispositivo con el que intentas emparejar no existe.';

  @override
  String get closeBtn => 'Cerrar';

  @override
  String get error => 'Error';

  @override
  String get unableToFetchDevice =>
      'No se pudo obtener el estado del dispositivo. Por favor, comprueba tus permisos e inténtalo de nuevo.';

  @override
  String get deviceAlreadyPaired =>
      'El dispositivo está emparejado con otro usuario';

  @override
  String get pairWithNewDevice => 'Emparejar con el nuevo dispositivo Lumisafe';

  @override
  String get deviceAlreadyPairedDescription =>
      'Este dispositivo ya está emparejado con otro usuario. Para continuar, por favor, contacta al propietario actual para desemparejarlo. \n\nSi eres el propietario, navega a Dispositivo > [ID del dispositivo] > Ajustes > Eliminar para desemparejar. Para obtener ayuda o si esto es un error, por favor, contacta con soporte en support@lumisafe.app.';

  @override
  String get deviceID => 'ID del dispositivo';

  @override
  String get deviceName => 'Nombre del dispositivo';

  @override
  String get location => 'Ubicación';

  @override
  String get addNewLocation => 'Añadir nueva ubicación';

  @override
  String get locationName => 'Nombre de la ubicación';

  @override
  String locationHasBeenAdded(String locationName) {
    return 'La ubicación $locationName ha sido añadida.';
  }

  @override
  String locationAlreadyExist(String locationName) {
    return 'La ubicación $locationName ya existe.';
  }

  @override
  String get addBtn => 'Añadir';

  @override
  String get failedToPairDevice =>
      'Error al emparejar el dispositivo. Por favor, comprueba tus permisos e inténtalo de nuevo.';

  @override
  String get chooseConnectionMethodForDevice =>
      'Elige el método de conexión para el dispositivo';

  @override
  String get wifi => 'Wi-Fi';

  @override
  String get ethernet => 'Ethernet';

  @override
  String get deviceWillUseWiFi =>
      'El dispositivo usará Wi-Fi para conectarse a la red. Para dispositivos que aún no se han conectado a la red.';

  @override
  String get deviceWillUseEthernet =>
      'El dispositivo usará Ethernet para conectarse a la red. Para dispositivos que ya están conectados vía Ethernet.';

  @override
  String get enterOneTimeCode => 'Introduce el código de un solo uso';

  @override
  String get enterDeviceID => 'Introduce el ID del dispositivo';

  @override
  String get or => 'o';

  @override
  String get name => 'Nombre';

  @override
  String get status => 'Estado';

  @override
  String get uptime => 'Tiempo de actividad';

  @override
  String get recentActivities => 'Actividades recientes';

  @override
  String get noDevicesFound => 'No se encontraron dispositivos';

  @override
  String get unnamedDevice => 'Dispositivo sin nombre';

  @override
  String get active => 'Activo';

  @override
  String get inactive => 'Inactivo';

  @override
  String get unknownLocation => 'Ubicación desconocida';

  @override
  String get welcomeToLumisafe => 'Bienvenido a Lumisafe';

  @override
  String get signinToView =>
      'Inicia sesión para ver tus dispositivos y actividades.';

  @override
  String get signin => 'Iniciar sesión';

  @override
  String get alreadySignedIn => 'Ya has iniciado sesión';

  @override
  String get alreadySignedInDesc =>
      'Ya has iniciado sesión con tu cuenta de Lumisafe.';
}
