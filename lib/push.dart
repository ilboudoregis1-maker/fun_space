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
    await pl.initialize(const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')));
    FirebaseMessaging.onMessage.listen((msg) {
      final n = msg.notification;
      if (n == null) return;
      pl.show(msg.hashCode, n.title, n.body,
          const NotificationDetails(android: AndroidNotificationDetails('funspace', 'Fun Space', importance: Importance.high, priority: Priority.high)));
    });
  } catch (_) {}
}
