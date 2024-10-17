import 'package:firebase_ui_oauth_google/firebase_ui_oauth_google.dart';
import 'package:flutter/material.dart';

// Pages
import 'pages/dashboard.dart';
import 'pages/devices.dart';
import 'pages/activities.dart';
import 'pages/account.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io' show Platform;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseUIAuth.configureProviders([
    GoogleProvider(clientId: "230929741618-bpl6hru413qk7ektj4qf1u2r29dl12ul.apps.googleusercontent.com"),
  ]);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  _MyAppState createState() => _MyAppState();
}

ThemeData _theme_builder() {
  var baseTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),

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
  int currentPageIndex = 0;
  final PageController _pageController = PageController();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: _theme_builder(),
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: [
        const Locale('en', 'US'), // English
      ],
      routes: {
        '/devices': (context) => const DeviceScreen(),
        '/activities': (context) => const ActivityScreen(),
        '/account': (context) => const AccountScreen(),
        '/dashboard': (context) => const DashboardScreen(),
      },
      home: Scaffold(
        bottomNavigationBar: NavigationBar(
          // indicatorColor: Colors.amber,
          selectedIndex: currentPageIndex,
          onDestinationSelected: (int index) {
            setState(() {
              currentPageIndex = index;
            });
            // Use PageController to animate the transition
            _pageController.animateToPage(index,
                duration: const Duration(milliseconds: 300),
                curve: Curves.ease);
          },
          destinations: const <Widget>[
            NavigationDestination(
              selectedIcon: Icon(Icons.home),
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            NavigationDestination(
              selectedIcon: Icon(Icons.device_hub),
              icon: Icon(Icons.device_hub_outlined),
              label: 'Devices',
            ),
            NavigationDestination(
              selectedIcon: Icon(Icons.notifications),
              icon: Icon(Icons.notifications_outlined),
              label: 'Activities',
            ),
            NavigationDestination(
              selectedIcon: Icon(Icons.account_circle),
              icon: Icon(Icons.account_circle_outlined),
              label: 'Account',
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
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    currentPageIndex = index;
                  });
                },
                children: <Widget>[
                  DashboardScreen(),
                  SignInScreen(
                    providers: [
                      EmailAuthProvider(),
                    ],
                  ),
                  SignInScreen(
                    providers: [
                      EmailAuthProvider(),
                    ],
                  ),
                  SignInScreen(
                    providers: [
                      EmailAuthProvider(),
                    ],
                  ),
                ],
              );
            }
            return PageView(
              controller: _pageController,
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
      ),
    );
  }
}

// Define a custom route with fade transition
// Route createRoute(Widget page) {
//   return PageRouteBuilder(
//     pageBuilder: (context, animation, secondaryAnimation) => page,
//     transitionsBuilder: (context, animation, secondaryAnimation, child) {
//       return FadeTransition(
//         opacity: animation,
//         child: child,
//       );
//     },
//   );
// }
