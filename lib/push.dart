import 'alertes.dart';
import 'dart:ui' show Color;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

Future<void> demarrerPush() async {
  try {
    await Firebase.initializeApp();
    final m = FirebaseMessaging.instance;
    await m.requestPermission();
    await m.subscribeToTopic('tous');
    final pl = FlutterLocalNotificationsPlugin();
    await pl.initialize(const InitializationSettings(android: AndroidInitializationSettings('@drawable/ic_notif')), onDidReceiveNotificationResponse: surClicNotif);
    await pl.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(const AndroidNotificationChannel('funspace', 'Fun Space', importance: Importance.high));
    FirebaseMessaging.onMessage.listen((msg) {
      final n = msg.notification;
      final de = msg.from ?? '';
      if (de.contains('/topics/u_') || de.contains('/topics/q_')) return;
      if (n == null) return;
      pl.show(msg.hashCode, '✨ 𝓕𝓾𝓷 𝓢𝓹𝓪𝓬𝓮', (n.body ?? '').isEmpty ? n.title : n.body,
          const NotificationDetails(android: AndroidNotificationDetails('funspace', 'Fun Space', icon: 'ic_notif', importance: Importance.high, priority: Priority.high, color: Color(0xFF7B2FFF))));
    });
  } catch (_) {}
}
