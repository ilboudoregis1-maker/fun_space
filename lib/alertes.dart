import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'abonnements.dart';
import 'communaute.dart' show PageDM;

const _titre = '✨ 𝓕𝓾𝓷 𝓢𝓹𝓪𝓬𝓮';
final _pl = FlutterLocalNotificationsPlugin();
final GlobalKey<NavigatorState> cleNav = GlobalKey<NavigatorState>();
Timer? _minuteur;
bool _occupe = false;

void surClicNotif(NotificationResponse r) => _ouvrir(r.payload);

void _ouvrirData(Map<String, dynamic> d) {
  if (d['t'] == 'dm') _ouvrir('dm|${d['id']}|${d['nom']}');
}

Future<void> _ouvrir(String? payload) async {
  if (payload == null || !payload.startsWith('dm|')) return;
  final p = payload.split('|');
  if (p.length < 3) return;
  for (var i = 0; i < 15; i++) {
    final nav = cleNav.currentState;
    if (nav != null) {
      nav.push(MaterialPageRoute(builder: (_) => PageDM(p[1], p.sublist(2).join('|'))));
      return;
    }
    await Future.delayed(const Duration(seconds: 1));
  }
}

Future<void> demarrerAlertes() async {
  _minuteur?.cancel();
  _minuteur = Timer.periodic(const Duration(seconds: 30), (_) => _tour());
  Future.delayed(const Duration(seconds: 8), _tour);
  try {
    await Future.delayed(const Duration(seconds: 4));
    FirebaseMessaging.onMessageOpenedApp.listen((m) => _ouvrirData(m.data));
    final m0 = await FirebaseMessaging.instance.getInitialMessage();
    if (m0 != null) _ouvrirData(m0.data);
    final d = await _pl.getNotificationAppLaunchDetails();
    if (d != null && d.didNotificationLaunchApp) _ouvrir(d.notificationResponse?.payload);
  } catch (_) {}
}

Future<void> _tour() async {
  if (_occupe) return;
  _occupe = true;
  try {
    final sb = Supabase.instance.client;
    final uid = sb.auth.currentUser?.id;
    final p = await SharedPreferences.getInstance();
    await abonner(sb, uid, p);
    await _verifier(p, 'msg', () async {
      if (uid == null) return null;
      final r = await sb.from('fs_messages').select('id,sender_id,sender_name,content').eq('receiver_id', uid).order('created_at', ascending: false).limit(30);
      return [for (final m in r) ['${m['id']}', '💬 ${m['sender_name'] ?? ''}', '${m['content'] ?? ''}', 'dm|${m['sender_id']}|${m['sender_name'] ?? ''}']];
    });
    await _verifier(p, 'inv', () async {
      if (uid == null) return null;
      final r = await sb.from('fs_invitations').select('id,from_name').eq('to_user', uid);
      return [for (final m in r) ['${m['id']}', '💌 Invitation', '${m['from_name'] ?? ''} t\'invite dans une communauté']];
    });
    await _verifier(p, 'post', () async {
      if (uid == null) return null;
      final r = await sb.from('fs_posts').select('id,author_name,content').neq('author_id', uid).order('created_at', ascending: false).limit(20);
      return [for (final m in r) ['${m['id']}', '📣 ${m['author_name'] ?? ''}', '${m['content'] ?? ''}']];
    });
    await _verifier(p, 'ano', () async {
      final r = await sb.from('ano_questions').select('*, ano_reponses(*)');
      final out = <List<String>>[];
      for (final q in r) {
        for (final x in (q['ano_reponses'] as List)) {
          if (x['lue'] == false) out.add(['${x['id']}', '🕵️ Réponse anonyme', '${x['texte'] ?? 'Quelqu\'un t\'a répondu'}']);
        }
      }
      return out;
    });
  } catch (_) {}
  _occupe = false;
}

Future<void> _verifier(SharedPreferences p, String cle, Future<List<List<String>>?> Function() lire) async {
  try {
    final items = await lire();
    if (items == null) return;
    final k = 'alerte_$cle';
    final vus = p.getStringList(k);
    final ids = [for (final i in items) i[0]];
    if (vus == null) {
      await p.setStringList(k, ids);
      return;
    }
    final nouveaux = items.where((i) => !vus.contains(i[0])).toList();
    for (final i in nouveaux.reversed.take(5)) {
      await _pl.show(
        i[0].hashCode,
        _titre,
        i[2].isEmpty ? i[1] : '${i[1]} : ${i[2]}',
        const NotificationDetails(android: AndroidNotificationDetails('funspace', 'Fun Space', icon: 'ic_notif', importance: Importance.high, priority: Priority.high)),
        payload: i.length > 3 ? i[3] : null,
      );
    }
    if (nouveaux.isNotEmpty) await p.setStringList(k, [...ids, ...vus].take(300).toList());
  } catch (_) {}
}
