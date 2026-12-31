import 'dart:async';
import 'dart:math' as m;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'stock.dart';
import 'langue.dart';
import 'donnees.dart' show pseudo;

/// Surprise plein écran du Nouvel An 2027.
class Minuit extends StatefulWidget {
  static final apercu = ValueNotifier<bool>(false);
  final Widget child;
  const Minuit({super.key, required this.child});
  @override
  State<Minuit> createState() => _Minuit();
}

class _Minuit extends State<Minuit> with SingleTickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: const Duration(seconds: 12));
  final son = AudioPlayer();
  Timer? horloge;
  bool visible = false;

  @override
  void initState() {
    super.initState();
    horloge = Timer.periodic(const Duration(milliseconds: 500), (_) {
      final n = DateTime.now();
      if (!visible && !n.isBefore(DateTime(2027)) && n.isBefore(DateTime(2027, 1, 8)) && !(memoire.getBool('vu2027') ?? false)) ouvrir();
    });
    Minuit.apercu.addListener(demande);
  }

  void demande() {
    if (Minuit.apercu.value && !visible) ouvrir();
  }

  Future<void> ouvrir() async {
    setState(() => visible = true);
    a.repeat();
    try {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      HapticFeedback.heavyImpact();
      await son.play(AssetSource('sons/minuit.wav'));
    } catch (_) {}
  }

  void fermer() {
    if (!Minuit.apercu.value) memoire.setBool('vu2027', true);
    Minuit.apercu.value = false;
    a.stop();
    son.stop();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    setState(() => visible = false);
  }

  @override
  void dispose() {
    horloge?.cancel();
    Minuit.apercu.removeListener(demande);
    a.dispose();
    son.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(children: [widget.child, if (visible) Positioned.fill(child: fete())]);

  Widget fete() {
    final fr = langue.value == 'fr';
    final nom = pseudo.value.trim();
    return Material(
        color: const Color(0xFF07031F),
        child: AnimatedBuilder(
            animation: a,
            builder: (_, __) => CustomPaint(
                painter: _Feux(a.value),
                child: SafeArea(
                    child: Center(
                        child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(mainAxisSize: MainAxisSize.min, children: [
                                  Text(fr ? 'BONNE ANNÉE' : 'HAPPY NEW YEAR', style: const TextStyle(color: Colors.white, fontSize: 30, letterSpacing: 6, fontWeight: FontWeight.w800)),
                                  Transform.scale(
                                      scale: 1 + 0.08 * m.sin(a.value * 2 * m.pi * 10),
                                      child: ShaderMask(
                                          shaderCallback: (r) => LinearGradient(colors: _couleurs, tileMode: TileMode.mirror, begin: Alignment(-1 + 4 * a.value, -1), end: Alignment(4 * a.value, 1)).createShader(r),
                                          child: const Padding(padding: EdgeInsets.symmetric(horizontal: 14), child: Text('2027', style: TextStyle(color: Colors.white, fontSize: 130, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic))))),
                                  if (nom.isNotEmpty) Text(nom, style: const TextStyle(color: Color(0xFFFFE27A), fontSize: 34, fontWeight: FontWeight.w900)),
                                  const SizedBox(height: 28),
                                  FilledButton.icon(
                                      onPressed: () => SharePlus.instance.share(ShareParams(text: '${fr ? 'Bonne année 2027 ! Rejoins-moi sur FUN-SPACE :' : 'Happy New Year 2027! Join me on FUN-SPACE:'} https://github.com/ilboudoregis1-maker/funspace-download/raw/main/FunSpace.apk')),
                                      icon: const Icon(Icons.send_rounded),
                                      label: Text(fr ? 'Envoyer mes vœux' : 'Send my wishes')),
                                  TextButton(onPressed: fermer, child: Text(fr ? 'Entrer dans 2027' : 'Enter 2027', style: const TextStyle(color: Colors.white70, fontSize: 16))),
                                ])))))))); 
  }
}

const _couleurs = [Color(0xFFFFE27A), Color(0xFFFF5FA2), Color(0xFF8B5CFF), Color(0xFF3CE8FF)];

class _Feux extends CustomPainter {
  final double v;
  _Feux(this.v);
  @override
  void paint(Canvas c, Size s) {
    final p = Paint();
    for (var k = 0; k < 9; k++) {
      final t = (v * 6 + k / 9) % 1;
      final h = m.Random(k * 31 + (v * 6 + k / 9).floor());
      final centre = Offset(s.width * (0.1 + 0.8 * h.nextDouble()), s.height * (0.08 + 0.75 * h.nextDouble()));
      final d = Curves.easeOut.transform(t) * s.width * 0.34;
      for (var i = 0; i < 36; i++) {
        final ang = i * m.pi / 18;
        p.color = _couleurs[(k + i % 2) % 4].withOpacity(1 - t);
        c.drawCircle(centre + Offset(m.cos(ang) * d, m.sin(ang) * d + 60 * t * t), 3.5 * (1 - t) + 1, p);
        c.drawCircle(centre + Offset(m.cos(ang) * d * 0.6, m.sin(ang) * d * 0.6 + 40 * t * t), 2 * (1 - t), p);
      }
    }
  }

  @override
  bool shouldRepaint(_Feux o) => true;
}
