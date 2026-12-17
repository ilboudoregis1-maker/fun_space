import 'dart:math';
import 'package:flutter/material.dart';

/// Ouverture animée : les lettres FUN tombent, rebondissent et dansent.
class Intro extends StatefulWidget {
  final Widget suite;
  const Intro(this.suite, {super.key});
  @override
  State<Intro> createState() => _In();
}

class _In extends State<Intro> with SingleTickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: const Duration(milliseconds: 2800));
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

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      child: fini
          ? KeyedSubtree(key: const ValueKey('app'), child: widget.suite)
          : GestureDetector(
              key: const ValueKey('intro'),
              onTap: passer,
              child: SizedBox.expand(child: AnimatedBuilder(animation: a, builder: (_, __) => CustomPaint(painter: _Fun(a.value))))));
}

class _Fun extends CustomPainter {
  final double v;
  _Fun(this.v);

  double _part(double debut, double duree) => ((v - debut) / duree).clamp(0.0, 1.0).toDouble();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF7B2FFF), Color(0xFFF0309A), Color(0xFFFF8A1F)])
              .createShader(Offset.zero & size));
    final e = min(size.width, size.height) / 74;
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(e);

    // confettis
    final c = _part(0.5, 0.45);
    if (c > 0) {
      const teintes = [Color(0xFFFFD60A), Color(0xFF3DF5FF), Colors.white];
      for (var k = 0; k < 30; k++) {
        final angle = k * 2 * pi / 30 + (k % 3) * 0.12;
        final r = Curves.easeOutCubic.transform(c) * (30 + (k % 5) * 6);
        canvas.drawCircle(Offset(cos(angle) * r, sin(angle) * r + c * c * 10), 0.7 + (k % 3) * 0.45, Paint()..color = teintes[k % 3].withOpacity(1 - c * 0.7));
      }
    }

    final f = Path()
      ..moveTo(29, 64)
      ..lineTo(29, 44)
      ..lineTo(40, 44)
      ..moveTo(29, 53.5)
      ..lineTo(37, 53.5);
    final u = Path()
      ..moveTo(47, 44)
      ..lineTo(47, 57)
      ..cubicTo(47, 66, 61, 66, 61, 57)
      ..lineTo(61, 44);
    final n = Path()
      ..moveTo(69, 64)
      ..lineTo(69, 44)
      ..lineTo(80, 64)
      ..lineTo(80, 44);
    final lettres = [
      (f, const Color(0xFFFFD60A), -9.0, const Offset(34.5, 54), 1.0),
      (u, Colors.white, 0.0, const Offset(54, 54), -3.0),
      (n, const Color(0xFF3DF5FF), 9.0, const Offset(74.5, 54), 1.0),
    ];
    for (var k = 0; k < 3; k++) {
      final (trace, couleur, angle, centre, dy) = lettres[k];
      final p = _part(0.05 + k * 0.13, 0.36);
      if (p == 0) continue;
      final chute = (1 - Curves.bounceOut.transform(p)) * -70;
      final danse = p == 1 ? sin(v * 22 + k * 1.8) : 0.0;
      final zoom = 0.4 + 0.6 * Curves.elasticOut.transform(p);
      canvas.save();
      canvas.translate(centre.dx - 54.5, centre.dy - 54 + dy + chute + danse * 1.6);
      canvas.rotate((angle + danse * 5) * pi / 180);
      canvas.scale(zoom);
      canvas.translate(-centre.dx, -centre.dy);
      Paint trait(Color col, double largeur) => Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = largeur
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = col;
      canvas.drawPath(trace.shift(const Offset(0, 3.5)), trait(const Color(0xFF3A0B78), 11));
      canvas.drawPath(trace, trait(const Color(0xFF1B0B45), 11));
      canvas.drawPath(trace, trait(couleur, 6.5));
      canvas.drawPath(trace.shift(const Offset(-0.9, -0.9)), trait(const Color(0x99FFFFFF), 1.4));
      canvas.restore();
    }

    final s = _part(0.55, 0.25);
    if (s > 0) {
      final texte = TextPainter(
          text: TextSpan(text: 'SPACE', style: TextStyle(color: Colors.white.withOpacity(s), fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 5)),
          textDirection: TextDirection.ltr)
        ..layout();
      texte.paint(canvas, Offset(-texte.width / 2 + 2.5, 18 + (1 - s) * 8));
    }
  }

  @override
  bool shouldRepaint(_Fun old) => old.v != v;
}
