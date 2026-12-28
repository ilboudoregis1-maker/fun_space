import 'package:flutter/gestures.dart';
import 'package:audioplayers/audioplayers.dart';
import 'effets.dart';

final Map<String, AudioPlayer> _lecteurs = {};

Future<void> jouerSon(String nom) async {
  if (!sonActif.value) return;
  try {
    final p = _lecteurs.putIfAbsent(nom, () => AudioPlayer()..setPlayerMode(nom == 'clic' ? PlayerMode.lowLatency : PlayerMode.mediaPlayer));
    await p.stop();
    await p.play(AssetSource('sons/$nom.wav'));
  } catch (_) {}
}

bool _clicActif = false;
Offset? _dep;

void activerClicGlobal() {
  if (_clicActif) return;
  _clicActif = true;
  GestureBinding.instance.pointerRouter.addGlobalRoute((PointerEvent e) {
    if (e is PointerDownEvent) {
      _dep = e.position;
    } else if (e is PointerUpEvent && _dep != null && (e.position - _dep!).distance < 12) {
      jouerSon('clic');
    }
  });
}
