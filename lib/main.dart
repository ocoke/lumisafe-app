import 'package:firebase_ui_localizations/firebase_ui_localizations.dart';
import 'package:firebase_ui_oauth_google/firebase_ui_oauth_google.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:lumisafe_app/pages/pairing.dart';
import 'package:lumisafe_app/pages/signin.dart';
import 'package:lumisafe_app/pages/details.dart';
import 'package:lumisafe_app/pages/setup.dart';
import 'package:lumisafe_app/pages/setup/inputWifi.dart';
import 'package:lumisafe_app/pages/setup/connectWifi.dart';
import 'package:lumisafe_app/services/local_notifications_service.dart';
import 'package:lumisafe_app/services/firebase_messaging_service.dart';
import 'package:lumisafe_app/services/notification_navigation_service.dart';

// Pages
import 'pages/dashboard.dart';
import 'pages/devices.dart';
import 'pages/activities.dart';
import 'pages/account.dart';
import 'pages/device_settings.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io' show Platform;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:lumisafe_app/l10n/app_localizations.dart';

import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await dotenv.load(fileName: ".env");
  FirebaseUIAuth.configureProviders([
    GoogleProvider(clientId: dotenv.env['GOOGLE_PROVIDER_CLIENT_ID']!),
  ]);

  // await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
  //   alert: true, // Required to display a heads up notification
  //   badge: true,
  //   sound: true,
  // );

  // final notificationSettings =
  //     await FirebaseMessaging.instance.requestPermission(provisional: true);
  // await FirebaseMessaging.instance.setAutoInitEnabled(true);
  // final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
  // if (apnsToken != null) {}
  //
  // if (apnsToken == null) {
  //   print('🛑 FAILED TO GET APNs TOKEN. Check your Xcode capabilities and provisioning profile.');
  // } else {
  //   print('✅ Got APNs Token: $apnsToken');
  // }
  //
  //
  // FirebaseMessaging.instance.onTokenRefresh.listen((fcmToken) {
  //   // TODO: If necessary send token to application server.
  //   print('FCM Token: $fcmToken');
  //   // Note: This callback is fired at each app startup and whenever a new
  //   // token is generated.
  // }).onError((err) {
  //   // Error getting token.
  //   print('Error getting FCM token: $err');
  // });
  // final token = await FirebaseMessaging.instance.getToken();
  // print('Initial FCM Token: $token');
  //
  //
  // FirebaseMessaging.onBackgroundMessage(handlerNotification);
  // FirebaseMessaging.onMessage.listen(handlerNotification);

  final localNotificationsService = LocalNotificationsService();
  await localNotificationsService.init();

  final firebaseMessagingService = FirebaseMessagingService();
  await firebaseMessagingService.init(
      localNotificationsService: localNotificationsService);

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  _MyAppState createState() => _MyAppState();
}

ThemeData _theme_builder(brightness) {
  var baseTheme = ThemeData(
    // brightness: ColorScheme.dark().brightness,
    useMaterial3: true,
    colorScheme:
        ColorScheme.fromSeed(seedColor: Colors.blue, brightness: brightness),
  );
  baseTheme = baseTheme.copyWith(
    textTheme: baseTheme.textTheme.copyWith(
      bodyLarge: baseTheme.textTheme.bodyLarge?.copyWith(letterSpacing: -0.45),
      bodyMedium:
          baseTheme.textTheme.bodyMedium?.copyWith(letterSpacing: -0.25),
    ),
  );
  // if android use Inter font
  if (Platform.isAndroid) {
    return baseTheme.copyWith(
      textTheme: GoogleFonts.interTextTheme(baseTheme.textTheme),
    );
  } else {
    return baseTheme;
  }
  // else use default font
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    print(AppLocalizations.of(context));
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: rootNavigatorKey,
      theme: _theme_builder(Brightness.light),
      darkTheme: _theme_builder(Brightness.dark),
      // accentColor: Colors.blueAccent,
      // colorScheme: _theme_builder().colorScheme.copyWith(
      //       primary: Colors.blue,
      //       secondary: Colors.blue,
      //     ),
      themeMode: ThemeMode.system,
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        FirebaseUILocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', 'US'), // English (US)
        Locale('es', 'ES'), // Spanish (Spain)
        Locale('es', 'MX'), // Spanish (Mexico)
        Locale('zh', 'CN'),
        Locale('zh', 'TW'),
        Locale('fr', 'FR'),
        Locale('de', 'DE'),
      ],
      routes: {
        '/home': (context) => const HomePg(),
        '/devices': (context) => const DeviceScreen(),
        '/activities': (context) => const ActivityScreen(),
        '/account': (context) => const AccountScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/pairing': (context) => const PairingScreen(),
        '/details': (context) => const DetailScreen(),
        '/setup': (context) => const SetupScreen(),
        '/setup/inputWifi': (context) => const SetupInputWifiScreen(),
        '/setup/connectWifi': (context) => const SetupConnectWifiScreen(),
        '/device/settings': (context) => const DeviceSettingsScreen(),
      },
      home: const HomePg(),
    );
  }
}

class HomePg extends StatefulWidget {
  const HomePg({super.key});

  @override
  _HomePgState createState() => _HomePgState();
}

class _HomePgState extends State<HomePg> {
  int currentPageIndex = 0;
  final PageController pageController = PageController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: NavigationBar(
        // indicatorColor: Colors.amber,
        selectedIndex: currentPageIndex,
        onDestinationSelected: (int index) {
          HapticFeedback.lightImpact();
          setState(() {
            currentPageIndex = index;
          });
          // Use PageController to animate the transition
          pageController.animateToPage(index,
              duration: const Duration(milliseconds: 300), curve: Curves.ease);
        },
        destinations: <Widget>[
          NavigationDestination(
            selectedIcon: const Icon(Icons.home),
            icon: const Icon(Icons.home_outlined),
            label: AppLocalizations.of(context)!.home,
          ),
          NavigationDestination(
            selectedIcon: const Icon(Icons.device_hub),
            icon: const Icon(Icons.device_hub_outlined),
            label: AppLocalizations.of(context)!.devices,
          ),
          // TODO: Activities
          NavigationDestination(
            selectedIcon: const Icon(Icons.notifications),
            icon: const Icon(Icons.notifications_outlined),
            label: AppLocalizations.of(context)!.activities,
          ),
          NavigationDestination(
            selectedIcon: const Icon(Icons.account_circle),
            icon: const Icon(Icons.account_circle_outlined),
            label: AppLocalizations.of(context)!.account,
          ),
        ],
      ),
      // Using PageView for managing page transitions
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            // redirect to the sign in page

            return PageView(
              controller: pageController,
              onPageChanged: (index) {
                setState(() {
                  currentPageIndex = index;
                });
              },
              children: const <Widget>[
                DashboardScreen(),
                LumiSigninScreen(),
                LumiSigninScreen(),
                LumiSigninScreen(),
              ],
            );
          }
          return PageView(
            controller: pageController,
            onPageChanged: (index) {
              setState(() {
                currentPageIndex = index;
              });
            },
            children: const <Widget>[
              DashboardScreen(),
              DeviceScreen(),
              ActivityScreen(),
              AccountScreen(),
            ],
          );
        },
      ),
    );
  }
}
