import 'package:flutter/material.dart';

/// Ouverture douce : le F se dessine, puis le nom apparaît en fondu.
class Intro extends StatefulWidget {
  final Widget suite;
  const Intro(this.suite, {super.key});
  @override
  State<Intro> createState() => _In();
}

class _In extends State<Intro> with SingleTickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
  bool fini = false;

  @override
  void initState() {
    super.initState();
    a.forward().whenComplete(passer);
  }

  void passer() {
    if (mounted && !fini) setState(() => fini = true);
  }

  @override
  void dispose() {
    a.dispose();
    super.dispose();
  }

  double _p(double debut, double duree) => ((a.value - debut) / duree).clamp(0.0, 1.0).toDouble();

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      child: fini
          ? KeyedSubtree(key: const ValueKey('app'), child: widget.suite)
          : GestureDetector(
              key: const ValueKey('intro'),
              onTap: passer,
              child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0E2233), Color(0xFF16485C)])),
                  child: Center(
                      child: AnimatedBuilder(
                          animation: a,
                          builder: (_, __) {
                            final trace = Curves.easeInOutCubic.transform(_p(0.0, 0.55));
                            final texte = Curves.easeOut.transform(_p(0.5, 0.4));
                            return Column(mainAxisSize: MainAxisSize.min, children: [
                              SizedBox(width: 110, height: 110, child: CustomPaint(painter: _F(trace))),
                              const SizedBox(height: 22),
                              Opacity(
                                  opacity: texte,
                                  child: Transform.translate(
                                      offset: Offset(0, (1 - texte) * 10),
                                      child: const Text('FUN-SPACE', style: TextStyle(color: Colors.white, fontSize: 22, letterSpacing: 6, fontWeight: FontWeight.w300, decoration: TextDecoration.none)))),
                              const SizedBox(height: 14),
                              Opacity(
                                  opacity: Curves.easeOut.transform(_p(0.8, 0.2)),
                                  child: const Text('By CNS.corp', style: TextStyle(color: Color(0xFFB8E8DE), fontSize: 13, letterSpacing: 2.5, fontWeight: FontWeight.w600, decoration: TextDecoration.none))),
                            ]);
                          })))));
}

class _F extends CustomPainter {
  final double p;
  _F(this.p);

  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 100);
    final haut = Path()
      ..moveTo(22, 92)
      ..lineTo(22, 30)
      ..cubicTo(22, 14, 32, 8, 48, 8)
      ..lineTo(82, 8);
    final milieu = Path()
      ..moveTo(22, 50)
      ..lineTo(66, 50);
    final pinceau = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFFFFFF), Color(0xFF8FE3D6)]).createShader(const Rect.fromLTWH(0, 0, 100, 100));
    for (final chemin in [haut, milieu]) {
      for (final mesure in chemin.computeMetrics()) {
        c.drawPath(mesure.extractPath(0, mesure.length * p), pinceau);
      }
    }
  }

  @override
  bool shouldRepaint(_F o) => o.p != p;
}
