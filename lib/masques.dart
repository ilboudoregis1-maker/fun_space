import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'commun.dart';
import 'stock.dart';

/// Messages effacés sur ce téléphone seulement : rien n'est supprimé chez les autres.
final masques = ValueNotifier<int>(0);

class Masquable extends StatelessWidget {
  final String cle;
  final Widget child;
  const Masquable(this.cle, this.child, {super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
      valueListenable: masques,
      builder: (_, __, ___) => (memoire.getStringList('masques') ?? []).contains(cle) ? const SizedBox.shrink() : child);
}

Future<void> masquer(BuildContext c, String cle) async {
  final ok = await showDialog<bool>(
      context: c,
      builder: (d) => AlertDialog(title: const Text('Effacer pour moi ?'), content: const Text('Les autres le verront toujours.'), actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Annuler')),
            FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Effacer')),
          ]));
  if (ok != true) return;
  await memoire.setStringList('masques', [...?memoire.getStringList('masques'), cle]);
  masques.value++;
}

RealtimeChannel? _canal;

/// Alerte à l'arrivée d'un message privé, tant que l'application est active.
void ecouterMessages() {
  final moi = base.auth.currentUser?.id;
  if (moi == null) return;
  if (_canal != null) base.removeChannel(_canal!);
  _canal = base
      .channel('notif-$moi')
      .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'fs_messages',
          filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'receiver_id', value: moi),
          callback: (p) {
            HapticFeedback.heavyImpact();
            SystemSound.play(SystemSoundType.alert);
            messager.currentState?.showSnackBar(SnackBar(content: Text('💬 Nouveau message de ${p.newRecord['sender_name'] ?? 'un ami'}')));
          })
      .subscribe();
}
