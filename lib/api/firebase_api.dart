import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';

Future<void> handleBackgroundMessage(RemoteMessage message) async {
  print("Notification Title: ${message.notification!.title}");
  print("Notification Body: ${message.notification!.body}");
  print("Notification Payload: ${message.data}");
}

void handleMessage(BuildContext context, RemoteMessage? message) {
  if (message == null) return;
  Navigator.pushNamedAndRemoveUntil(
    context,
    '/home',
    arguments: message,
    (route) => false,
  );
}

Future<void> initPushNotifications() async {
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );
  // FirebaseMessaging.instance.getInitialMessage().then(handleMessage);
}

class FirebaseApi {
  final _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> initNotifications() async {
    await _firebaseMessaging.requestPermission();
    final fCMToken = await _firebaseMessaging.getToken();
    print("Token: $fCMToken");
    FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);
  }
}