import 'dart:html' as html;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Register the Firebase Messaging Service Worker first.
      await html.window.navigator.serviceWorker!.register(
        '/firebase-messaging-sw.js',
      );

      final serviceWorker = await html.window.navigator.serviceWorker!.ready;

      debugPrint('FCM Service Worker ready: ${serviceWorker.active != null}');

      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        debugPrint('Notification permission denied');
        return;
      }

      final token = await _messaging.getToken(
        vapidKey: 'BMjeSfVAL6Ygul0CiPuV7zAIfrySYLwoWB-o_0PLwdzQiAels8mMmX5cpwVs_XLBr6czvVdITa3gUb4U0CAnobk',
      );

      if (token != null) {
        await _saveToken(token);
        debugPrint('MatchDay FCM token saved');
      } else {
        debugPrint('FCM token is null');
      }

      _messaging.onTokenRefresh.listen(_saveToken);

      FirebaseMessaging.onMessage.listen((message) {
        debugPrint('Foreground notification received');
        debugPrint('Title: ${message.notification?.title}');
        debugPrint('Body: ${message.notification?.body}');
      });

      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        debugPrint('Notification opened: ${message.messageId}');
      });

      _initialized = true;
      debugPrint('MatchDay notifications initialized successfully');
    } catch (e, stackTrace) {
      debugPrint('FCM initialization error: $e');
      debugPrint('$stackTrace');
    }
  }

  Future<void> _saveToken(String token) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'fcmToken': token,
      'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
