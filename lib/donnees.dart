import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'compte.dart';

const adresse = 'https://ryxgvllnstcgcmqtyjev.supabase.co';
const cle = 'sb_publishable_c40YYKEoAdZY9njIWNbdOg_ON9qRkLr';
SupabaseClient get base => Supabase.instance.client;
final messager = GlobalKey<ScaffoldMessengerState>();

class Post {
  final int id;
  final String auteur, texte;
  int likes;
  bool aime = false;
  final List<String> com;
  DateTime? date;
  Post(this.id, this.auteur, this.texte, this.likes, this.com);
}

final pseudo = ValueNotifier<String>('Régis_Officiel');
final posts = ValueNotifier<List<Post>>([]);
String couper(String s, int n) => s.length > n ? s.substring(0, n) : s;

Future<void> essayer(Future<void> Function() action) async {
  try {
    await action();
  } catch (e) {
    signaler(e);
  }
}

Future<void> _rechargerBrut() => essayer(() async {
      final r = await base.from('posts').select('*, commentaires(texte)').order('created_at', ascending: false).limit(50);
      final aimes = posts.value.where((p) => p.aime).map((p) => p.id).toSet();
      posts.value = [
        for (final m in r)
          Post(m['id'], m['auteur'], m['texte'], m['likes'], [for (final c in m['commentaires']) c['texte'] as String])
            ..aime = aimes.contains(m['id'])
            ..date = DateTime.tryParse('${m['created_at']}')
      ];
    });

Future<void> publier(String s) => essayer(() async {
      await base.from('posts').insert({'auteur': identifiant(pseudo.value), 'texte': couper(s, 3000)});
      await recharger();
    });

Future<void> commenter(Post p, String s) => essayer(() async {
      await base.from('commentaires').insert({'post_id': p.id, 'texte': couper('${pseudo.value} : $s', 300)});
      await recharger();
    });

Future<void> aimer(Post p) => essayer(() async {
      if (p.aime) return;
      p.aime = true;
      await base.rpc('aimer', params: {'pid': p.id});
      await recharger();
    });

final horsLigne = ValueNotifier<bool>(false);

void signaler(Object e) {
  final s = '$e';
  final reseau = s.contains('SocketException') || s.contains('Failed host') || s.contains('ClientException') || s.contains('TimeoutException') || s.contains('HandshakeException');
  if (reseau) {
    if (!horsLigne.value) {
      horsLigne.value = true;
      messager.currentState?.showSnackBar(const SnackBar(content: Text('Pas de connexion : mode hors ligne')));
    }
    return;
  }
  messager.currentState?.showSnackBar(SnackBar(content: Text('Erreur : $e')));
}

Future<void> sauverCache() async {
  try {
    final p = await SharedPreferences.getInstance();
    await p.setString('cache_posts', jsonEncode([for (final x in posts.value) {'id': x.id, 'auteur': x.auteur, 'texte': x.texte, 'likes': x.likes, 'com': x.com, 'date': x.date?.toIso8601String()}]));
  } catch (_) {}
}

Future<void> lireCache() async {
  try {
    final p = await SharedPreferences.getInstance();
    final brut = p.getString('cache_posts');
    if (brut == null) return;
    final l = jsonDecode(brut) as List;
    posts.value = [
      for (final m in l)
        Post(m['id'] as int, '${m['auteur']}', '${m['texte']}', (m['likes'] as num).toInt(), [for (final c in m['com'] as List) '$c'])
          ..date = DateTime.tryParse('${m['date']}')
    ];
  } catch (_) {}
}

Future<void> recharger() async {
  if (posts.value.isEmpty) await lireCache();
  final avant = posts.value;
  await _rechargerBrut();
  if (!identical(avant, posts.value)) {
    horsLigne.value = false;
    await sauverCache();
  }
}
