import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

@pragma('vm:entry-point')
Future<void> handleBackgroundMessage(RemoteMessage message) async {
  debugPrint('BG message ${message.messageId}: ${message.data}');
}

class FirebaseApi {
  final _messaging = FirebaseMessaging.instance;
  static StreamSubscription<String>? _refreshSub;

  Future<void> initNotifications() async {
    try {
      final settings = await _messaging.requestPermission();
      debugPrint('Notification permission: ${settings.authorizationStatus}');
      final token = await _messaging.getToken();
      debugPrint('FCM token: ${token == null ? 'null' : 'received'}');
      await _saveToken(token);
      await _refreshSub?.cancel();
      _refreshSub = _messaging.onTokenRefresh.listen(_saveToken);
    } catch (e) {
      debugPrint('Notification init failed: $e');
    }
  }

  Future<void> clearToken() async {
    try {
      await _refreshSub?.cancel();
      _refreshSub = null;
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        await FirebaseFirestore.instance.collection('users').doc(uid).update({
          'fcmToken': FieldValue.delete(),
        });
      }
      await _messaging.deleteToken();
    } catch (e) {
      debugPrint('clearToken failed: $e');
    }
  }

  Future<void> _saveToken(String? token) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (token == null || uid == null) return;
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'fcmToken': token,
    }, SetOptions(merge: true));
  }
}
