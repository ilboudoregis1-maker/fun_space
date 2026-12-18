import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:workmanager/workmanager.dart';
import 'commun.dart';
import 'stock.dart';

final _pl = FlutterLocalNotificationsPlugin();
bool _pret = false;
Timer? _minuteur;

const _det = NotificationDetails(
    android: AndroidNotificationDetails('funspace', 'Fun Space',
        channelDescription: 'Actualités Fun Space', importance: Importance.high, priority: Priority.high));

Future<void> _init() async {
  if (_pret) return;
  await _pl.initialize(const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')));
  _pret = true;
}

Future<void> _montrer(int id, String titre, String corps) async {
  await _init();
  await _pl.show(id, titre, corps, _det);
}

Future<void> verifierNotifs(SupabaseClient c) async {
  final sp = await SharedPreferences.getInstance();
  const fcmActif = true;
  if (fcmActif) return;
  final moi = (sp.getString('n_moi') ?? '').toLowerCase();
  try {
    final rp = await c.from('posts').select('id,auteur,texte').order('id', ascending: false).limit(5);
    final lp = sp.getInt('n_post');
    if (rp.isNotEmpty) {
      if (lp != null) {
        for (final x in rp.reversed) {
          final id = (x['id'] as num).toInt();
          if (id > lp && '${x['auteur']}'.toLowerCase() != moi) {
            await _montrer(id, '${x['auteur']} a publié', '${x['texte']}');
          }
        }
      }
      await sp.setInt('n_post', (rp.first['id'] as num).toInt());
    }
  } catch (_) {}
  try {
    final rc = await c.from('fs_contenus').select('id,section,texte').inFilter('section', ['accueil', 'prefere']).order('id', ascending: false).limit(5);
    final lc = sp.getInt('n_cont');
    if (rc.isNotEmpty) {
      if (lc != null) {
        for (final x in rc.reversed) {
          final id = (x['id'] as num).toInt();
          if (id <= lc) continue;
          final tx = '${x['texte']}';
          if ('${x['section']}' == 'prefere') {
            final p = tx.split('~');
            await _montrer(1000000000 + id, 'Nouveau : Tu préfères ?', p.length > 1 ? '${p[0]} ou ${p[1]} ?' : tx);
          } else {
            await _montrer(1000000000 + id, 'Fun Space', tx);
          }
        }
      }
      await sp.setInt('n_cont', (rc.first['id'] as num).toInt());
    }
  } catch (_) {}
}

@pragma('vm:entry-point')
void notifFond() {
  Workmanager().executeTask((task, input) async {
    try {
      await verifierNotifs(SupabaseClient(adresse, cle));
    } catch (_) {}
    return true;
  });
}

Future<void> demarrerNotifs() async {
  try {
    await _init();
    await _pl.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    await Workmanager().initialize(notifFond);
    await Workmanager().registerPeriodicTask('fs_notifs', 'fs_notifs',
        frequency: const Duration(minutes: 15), constraints: Constraints(networkType: NetworkType.connected));
  } catch (_) {}
  Future<void> cycle() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final ok = base.auth.currentSession != null;
      await sp.setBool('n_actif', ok);
      await sp.setString('n_moi', pseudo.value);
      if (ok) await verifierNotifs(base);
    } catch (_) {}
  }
  await cycle();
  _minuteur?.cancel();
  _minuteur = Timer.periodic(const Duration(seconds: 40), (_) => cycle());
}
