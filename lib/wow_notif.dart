import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final Set<String> _vues = <String>{};
bool _pret = false;
bool _occupe = false;
Timer? _minuteur;

void surveillerWow() {
  _minuteur ??= Timer.periodic(const Duration(seconds: 20), (_) => _verifier());
  _verifier();
}

Future<void> _verifier() async {
  if (_occupe) return;
  _occupe = true;
  try {
    final r = await Supabase.instance.client.rpc('defis_publics');
    var nouvelles = 0;
    for (final d in (r as List)) {
      final ma = d['ma_reponse'];
      for (final y in (d['reponses'] as List? ?? const [])) {
        final id = '${y['id']}';
        if (_vues.add(id) && _pret && !(ma is Map && '${ma['id']}' == id)) {
          nouvelles++;
        }
      }
    }
    _pret = true;
    if (nouvelles > 0) {
      await FlutterLocalNotificationsPlugin().show(
          7001,
          'FUN-SPACE',
          nouvelles == 1
              ? 'Nouveau message dans Wow 🤩'
              : '$nouvelles nouveaux messages dans Wow 🤩',
          const NotificationDetails(
              android: AndroidNotificationDetails('funspace', 'Fun Space',
                  icon: 'ic_notif',
                  importance: Importance.high,
                  priority: Priority.high)));
    }
  } catch (_) {
  } finally {
    _occupe = false;
  }
}
