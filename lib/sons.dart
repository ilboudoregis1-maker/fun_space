import 'package:audioplayers/audioplayers.dart';
import 'effets.dart';

final Map<String, AudioPlayer> _lecteurs = {};

Future<void> jouerSon(String nom) async {
  if (!sonActif.value) return;
  try {
    final p = _lecteurs.putIfAbsent(nom, () => AudioPlayer());
    await p.stop();
    await p.play(AssetSource('sons/$nom.wav'));
  } catch (_) {}
}
