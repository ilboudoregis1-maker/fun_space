import 'commun.dart';
import 'gages.dart';
import 'stock.dart';

/// Propositions ajoutées depuis FUN-SPACE Admin.
final distantes = <String, List<String>>{};
final _roues = <String>{};

Future<void> chargerContenus() async {
  try {
    final r = await base.from('fs_contenus').select().order('id');
    for (final k in _roues) {
      gages.remove(k);
      origine.remove(k);
    }
    _roues.clear();
    distantes.clear();
    final roues = <String, List<String>>{};
    for (final x in r) {
      final s = '${x['section']}', c = '${x['categorie']}', v = '${x['texte']}';
      if (s == 'roue') {
        roues.putIfAbsent('$c|$c', () => []).add('-|$v|$v');
      } else {
        distantes.putIfAbsent(s == 'prefere' ? s : '$s $c', () => []).add(v);
      }
    }
    for (final e in roues.entries) {
      if (gages.containsKey(e.key)) continue;
      gages[e.key] = e.value;
      origine[e.key] = [...e.value];
      _roues.add(e.key);
    }
  } catch (_) {}
}
