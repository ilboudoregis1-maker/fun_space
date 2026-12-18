import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> abonner(SupabaseClient sb, String? uid, SharedPreferences p) async {
  try {
    final m = FirebaseMessaging.instance;
    final deja = p.getStringList('fcm_topics') ?? <String>[];
    final voulus = <String>[];
    if (uid != null) voulus.add('u_$uid');
    final r = await sb.from('ano_questions').select('code').eq('owner', uid ?? '');
    for (final q in r) {
      if (q['code'] != null) voulus.add('q_${q['code']}');
    }
    var change = false;
    for (final t in voulus) {
      if (!deja.contains(t)) {
        await m.subscribeToTopic(t);
        deja.add(t);
        change = true;
      }
    }
    if (change) await p.setStringList('fcm_topics', deja);
  } catch (_) {}
}
