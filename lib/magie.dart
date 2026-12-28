import 'dart:math';
import 'package:flutter/material.dart';

const _bleu = Color(0xFF2563FF), _violet = Color(0xFF8B3DFF), _rose = Color(0xFFFF3DA8), _cyan = Color(0xFF00C8FF), _or = Color(0xFFFFB800);

/// Décor animé : anneaux en orbite, satellites et étincelles. [t] va de 0 à 1.
class Orbites extends CustomPainter {
  final double t;
  Orbites(this.t);
  @override
  void paint(Canvas c, Size s) {
    final m = s.center(Offset.zero);
    const couleurs = [_cyan, _violet, _rose];
    for (var i = 0; i < 3; i++) {
      final rx = s.width * (.30 + i * .08), ry = rx * .36;
      c.save();
      c.translate(m.dx, m.dy);
      c.rotate(-.45 + i * .45);
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
          Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3..color = couleurs[i].withOpacity(.35));
      final a = 2 * pi * (t + i / 3);
      final p = Offset(cos(a) * rx, sin(a) * ry);
      c.drawCircle(p, 11, Paint()..color = couleurs[i].withOpacity(.2));
      c.drawCircle(p, 5, Paint()..color = couleurs[i]);
      c.restore();
    }
    for (var i = 0; i < 28; i++) {
      final p = Offset((i * .618) % 1 * s.width, (i * .377 + .05) % 1 * s.height);
      final v = (sin(2 * pi * (t * 3 + i * .13)) + 1) / 2;
      final r = 1.5 + v * 3;
      final paint = Paint()..strokeWidth = 1.4..color = [_or, _cyan, _rose][i % 3].withOpacity(.25 + v * .6);
      c.drawLine(p - Offset(r, 0), p + Offset(r, 0), paint);
      c.drawLine(p - Offset(0, r), p + Offset(0, r), paint);
    }
  }

  @override
  bool shouldRepaint(Orbites o) => o.t != t;
}

Widget degrade(String s, double taille, [double reflet = 0]) => ShaderMask(
    shaderCallback: (r) => LinearGradient(
        colors: const [_bleu, _violet, _rose, _or, _bleu],
        tileMode: TileMode.mirror,
        transform: GradientRotation(sin(2 * pi * reflet) * .6)).createShader(r),
    child: Text(s, textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: taille, fontWeight: FontWeight.w900, letterSpacing: 3, height: 1.1, decoration: TextDecoration.none)));

class Heros2027 extends StatefulWidget {
  final String voeu;
  const Heros2027(this.voeu, {super.key});
  @override
  State<Heros2027> createState() => _Heros();
}

class _Heros extends State<Heros2027> with SingleTickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: const Duration(seconds: 9))..repeat();
  @override
  void dispose() {
    a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
      child: Container(
          height: 138,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFE5F8FF), Colors.white, Color(0xFFF3EAFF)]),
              border: Border.all(color: _cyan.withOpacity(.6), width: 1.4),
              boxShadow: [BoxShadow(color: _bleu.withOpacity(.18), blurRadius: 24, offset: const Offset(0, 10))]),
          child: AnimatedBuilder(
              animation: a,
              builder: (_, __) => Stack(children: [
                    Positioned.fill(child: Opacity(opacity: .35, child: CustomPaint(painter: Orbites(a.value)))),
                    Center(
                        child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              degrade('2027', 56, a.value),
                              const SizedBox(height: 4),
                              FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(widget.voeu, style: const TextStyle(color: Color(0xFF0A1440), fontSize: 15, fontWeight: FontWeight.w700))),
                            ]))),
                  ]))));
}
