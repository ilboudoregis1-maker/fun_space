import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef Message = Map<String, dynamic>;
SharedPreferences? _p;

String get _cle => 'dm_${Supabase.instance.client.auth.currentUser?.id}';

Future<void> preparerMessages() async => _p = await SharedPreferences.getInstance();

List<Message> _lire() => [
      for (final m in jsonDecode(_p?.getString(_cle) ?? '[]') as List) Map<String, dynamic>.from(m as Map)
    ];

/// Ajoute aux messages du serveur ceux qu'il a effacés après 15 jours.
List<Message> garderMessages(List<Message> serveur) {
  if (_p == null) return serveur;
  final ids = {for (final m in serveur) '${m['id']}'};
  final limite = DateTime.now().subtract(const Duration(days: 14, hours: 23));
  final anciens = _lire().where((m) {
    final d = DateTime.tryParse('${m['created_at']}');
    return !ids.contains('${m['id']}') && d != null && d.isBefore(limite);
  });
  final tous = [...serveur, ...anciens];
  tous.sort((a, b) => '${b['created_at']}'.compareTo('${a['created_at']}'));
  _p!.setString(_cle, jsonEncode(tous));
  return tous;
}

Future<void> _retirer(bool Function(Message) test) async {
  await preparerMessages();
  await _p!.setString(_cle, jsonEncode(_lire()..removeWhere(test)));
}

Future<void> oublierMessage(Object? id) => _retirer((m) => '${m['id']}' == '$id');

Future<void> oublierConversation(String peer) =>
    _retirer((m) => '${m['sender_id']}' == peer || '${m['receiver_id']}' == peer);
