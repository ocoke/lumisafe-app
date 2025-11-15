import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:lumisafe_app/services/local_notifications_service.dart';
import 'package:lumisafe_app/services/notification_navigation_service.dart';

class FirebaseMessagingService {
  FirebaseMessagingService._internal();

  static final FirebaseMessagingService _instance =
      FirebaseMessagingService._internal();

  factory FirebaseMessagingService() => _instance;

  LocalNotificationsService? _localNotificationsService;
  StreamSubscription<User?>? _authSubscription;
  String? _latestToken;
  String? _lastSyncedUserId;

  Future<void> init(
      {required LocalNotificationsService localNotificationsService}) async {
    _localNotificationsService = localNotificationsService;
    _handlePushNotificationToken();
    _requestPermission();
    _authSubscription ??=
        FirebaseAuth.instance.authStateChanges().listen((user) {
      unawaited(_handleUserChanged(user));
    });
    await _handleUserChanged(FirebaseAuth.instance.currentUser);

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpenedApp);

    // check for initial message that opened the app from terminated state
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();

    if (initialMessage != null) {
      _onMessageOpenedApp(initialMessage);
    }
  }

  Future<void> _handlePushNotificationToken() async {
    final token = await FirebaseMessaging.instance.getToken();
    await _registerToken(token);
    FirebaseMessaging.instance.onTokenRefresh.listen((fcmToken) async {
      print(fcmToken);
      await _registerToken(fcmToken);
    }).onError((error) {
      print('Error getting FCM token: $error');
    });
  }

  Future<void> _registerToken(String? token) async {
    if (token == null || token.isEmpty) {
      return;
    }
    _latestToken = token;
    await _handleUserChanged(FirebaseAuth.instance.currentUser);
  }

  Future<void> _handleUserChanged(User? user) async {
    final token = _latestToken;
    final currentUserId = user?.uid;

    if (token == null || token.isEmpty) {
      _lastSyncedUserId = currentUserId;
      return;
    }

    if (_lastSyncedUserId != null && _lastSyncedUserId != currentUserId) {
      await _removeTokenFromUser(_lastSyncedUserId!, token);
      _lastSyncedUserId = null;
    }

    if (currentUserId == null) {
      return;
    }

    await _addTokenToUser(currentUserId, token);
    _lastSyncedUserId = currentUserId;
  }

  Future<void> _addTokenToUser(String userId, String token) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).set(
        {
          'fcmTokens': FieldValue.arrayUnion([token]),
          'fcmTokenPlatform': Platform.operatingSystem,
          'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
          'fcmToken': token,
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('Failed to add FCM token: $e');
    }
  }

  Future<void> _removeTokenFromUser(String userId, String token) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).set(
        {
          'fcmTokens': FieldValue.arrayRemove([token]),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('Failed to remove FCM token: $e');
    }
  }

  Future<void> _requestPermission() async {
    final result = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    print('user granted permission: ${result.authorizationStatus}');
  }

  void _onForegroundMessage(RemoteMessage message) {
    print('Foreground message received: ${message.messageId}');
    if (message.notification != null) {
      print('Title: ${message.notification!.title}');
      print('Body: ${message.notification!.body}');

      // Show local notification
      _localNotificationsService?.showNotification(
        message.notification!.title,
        message.notification!.body,
        message.data['payload'],
      );
    }
  }

  void _onMessageOpenedApp(RemoteMessage message) {
    print('Message clicked!: ${message.messageId}');
    unawaited(NotificationNavigationService.instance
        .openActivityFromData(message.data));
  }

  void dispose() {
    _authSubscription?.cancel();
  }
}

// Background messages
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Handling a background message: ${message.messageId}');

  if (message.notification != null) {
    print('Title: ${message.notification!.title}');
    print('Body: ${message.notification!.body}');

    // Show local notification
    final localNotificationsService = LocalNotificationsService();
    await localNotificationsService.init();
    await localNotificationsService.showNotification(
      message.notification!.title,
      message.notification!.body,
      message.data['payload'],
    );
  }
}
