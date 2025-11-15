import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lumisafe_app/models/activity_item.dart';
import 'package:lumisafe_app/pages/activity_details.dart';

final GlobalKey<NavigatorState> rootNavigatorKey =
    GlobalKey<NavigatorState>();

class NotificationNavigationService {
  NotificationNavigationService._internal();

  static final NotificationNavigationService instance =
      NotificationNavigationService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> openActivityFromData(Map<String, dynamic>? data) async {
    if (data == null || data.isEmpty) return;
    final activityId = _extractActivityId(data);
    if (activityId != null) {
      await _openActivityDetail(activityId);
      return;
    }
    final payload = data['payload'];
    if (payload is String && payload.isNotEmpty) {
      await openActivityFromPayload(payload);
    }
  }

  Future<void> openActivityFromPayload(String? payload) async {
    if (payload == null || payload.isEmpty) return;
    final decoded = _decodePayload(payload);
    if (decoded == null) return;
    final activityId = _extractActivityId(decoded) ??
        _extractActivityId(_extractNestedPayload(decoded));
    if (activityId == null) {
      debugPrint('Notification payload missing activity identifier.');
      return;
    }
    await _openActivityDetail(activityId);
  }

  Map<String, dynamic>? _extractNestedPayload(Map<String, dynamic> data) {
    final nestedPayload = data['payload'];
    if (nestedPayload is Map<String, dynamic>) {
      return nestedPayload;
    }
    if (nestedPayload is String && nestedPayload.isNotEmpty) {
      return _decodePayload(nestedPayload);
    }
    return null;
  }

  Map<String, dynamic>? _decodePayload(String payload) {
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (e) {
      debugPrint('Unable to decode notification payload: $e');
    }
    return null;
  }

  String? _extractActivityId(Map<String, dynamic>? data) {
    if (data == null) return null;
    for (final key in const [
      'activityId',
      'activity_id',
      'activityDocId',
      'activity_doc_id',
      'activity',
      'activityDocPath',
      'activity_doc_path',
      'docPath',
      'notificationId',
      'id',
    ]) {
      final value = data[key];
      if (value is String && value.isNotEmpty) {
        if (value.contains('/')) {
          final segments = value.split('/');
          if (segments.isNotEmpty) {
            return segments.last;
          }
        }
        return value;
      }
    }
    return null;
  }

  Future<void> _openActivityDetail(String activityId) async {
    if (activityId.isEmpty) return;
    final user = _auth.currentUser;
    if (user == null) {
      debugPrint('Cannot open activity detail because no user is signed in.');
      return;
    }

    try {
      final doc = await _db
          .collection('users')
          .doc(user.uid)
          .collection('activities')
          .doc(activityId)
          .get();
      if (!doc.exists) {
        debugPrint('Activity with id $activityId was not found.');
        return;
      }
      final activity = ActivityItem.fromDocument(doc);

      if (activity.tagged.isNotEmpty && activity.displayTag.isEmpty) {
        final taggedDoc =
            await _db.collection('devices').doc(activity.tagged).get();
        final taggedData = taggedDoc.data();
        final tagName = taggedData?['name'];
        if (tagName is String && tagName.isNotEmpty) {
          activity.displayTag = tagName;
        }
      }

      final navigator = await _waitForNavigator();
      if (navigator == null) {
        debugPrint('Navigator not ready to open activity detail.');
        return;
      }
      navigator.push(
        MaterialPageRoute(
          builder: (_) => ActivityDetailsPage(activity: activity),
        ),
      );
    } catch (e) {
      debugPrint('Failed to open activity detail: $e');
    }
  }

  Future<NavigatorState?> _waitForNavigator() async {
    var attempts = 0;
    while (rootNavigatorKey.currentState == null && attempts < 50) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      attempts += 1;
    }
    return rootNavigatorKey.currentState;
  }
}
