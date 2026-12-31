import 'minuit.dart';
import 'dart:math' as m;
import 'package:flutter/material.dart';

const _or = [Color(0xFFFFE27A), Color(0xFFFF5FA2), Color(0xFF8B5CFF), Color(0xFF3CE8FF), Color(0xFFFFE27A)];

class Carte2027 extends StatefulWidget {
  final String message;
  const Carte2027(this.message, {super.key});
  @override
  State<Carte2027> createState() => _Carte2027();
}

class _Carte2027 extends State<Carte2027> with TickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
  late final boum = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..forward();

  @override
  void dispose() {
    a.dispose();
    boum.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
      onTap: () => boum.forward(from: 0),
      onLongPress: () => Minuit.apercu.value = true,
      child: AnimatedBuilder(
          animation: Listenable.merge([a, boum]),
          builder: (_, __) {
            final w = a.value * 2 * m.pi;
            return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateX(m.sin(w) * 0.07)
                  ..rotateY(m.cos(w) * 0.09),
                child: Container(
                    height: 210,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: SweepGradient(colors: _or, transform: GradientRotation(w)),
                        boxShadow: [BoxShadow(color: const Color(0xFF8B5CFF).withOpacity(0.35 + 0.2 * m.sin(w * 2)), blurRadius: 28, spreadRadius: 2)]),
                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(27),
                        child: Container(
                            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0B0630), Color(0xFF2A0B5E), Color(0xFF5A0F63)])),
                            child: CustomPaint(
                                painter: _Ciel(a.value, boum.value),
                                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Transform.scale(
                                      scale: 1 + 0.04 * m.sin(w * 3),
                                      child: ShaderMask(
                                          shaderCallback: (r) => LinearGradient(colors: _or, tileMode: TileMode.mirror, begin: Alignment(-1 + 2 * m.sin(w), -1), end: Alignment(1 + 2 * m.sin(w), 1)).createShader(r),
                                          child: const FittedBox(child: Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text('2027', style: TextStyle(fontSize: 92, height: 1.05, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, letterSpacing: 4, color: Colors.white)))))),
                                  const SizedBox(height: 6),
                                  Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Text(widget.message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700))),
                                ]))))));
          }));
}

class _Ciel extends CustomPainter {
  final double t, b;
  _Ciel(this.t, this.b);
  @override
  void paint(Canvas c, Size s) {
    final p = Paint();
    final h = m.Random(27);
    for (var i = 0; i < 45; i++) {
      final x = h.nextDouble() * s.width;
      final y = (h.nextDouble() * s.height - t * s.height) % s.height;
      p.color = Colors.white.withOpacity(0.25 + 0.6 * m.sin(t * 12.6 + i).abs());
      c.drawCircle(Offset(x, y), 0.8 + h.nextDouble() * 1.4, p);
    }
    if (b >= 1) return;
    final centres = [Offset(s.width * 0.18, s.height * 0.3), Offset(s.width * 0.82, s.height * 0.28), Offset(s.width * 0.7, s.height * 0.78)];
    for (var k = 0; k < centres.length; k++) {
      for (var i = 0; i < 22; i++) {
        final ang = i * 2 * m.pi / 22;
        final d = Curves.easeOut.transform(b) * (50 + k * 12);
        p.color = _or[(i + k) % 4].withOpacity(1 - b);
        c.drawCircle(centres[k] + Offset(m.cos(ang) * d, m.sin(ang) * d + 25 * b * b), 3 * (1 - b) + 1, p);
      }
    }
  }

  @override
  bool shouldRepaint(_Ciel o) => true;
}

/// Entrée en 3D avec rebond.
class Surgit extends StatelessWidget {
  final int rang;
  final Widget enfant;
  const Surgit(this.rang, this.enfant, {super.key});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 600 + rang * 180),
      curve: Curves.easeOutBack,
      child: enfant,
      builder: (_, v, e) => Opacity(
          opacity: v.clamp(0.0, 1.0),
          child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..translate((rang.isEven ? -60.0 : 60.0) * (1 - v), 40 * (1 - v))
                ..rotateX(0.6 * (1 - v)),
              child: e)));
}

/// Reflet de lumière qui traverse la carte.
class Reflet extends StatefulWidget {
  final Widget enfant;
  const Reflet(this.enfant, {super.key});
  @override
  State<Reflet> createState() => _Reflet();
}

class _Reflet extends State<Reflet> with SingleTickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))..repeat();

  @override
  void dispose() {
    a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: a,
      child: widget.enfant,
      builder: (_, e) {
        final x = -3 + a.value * 6;
        return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (r) => LinearGradient(begin: Alignment(x - 0.6, -0.6), end: Alignment(x + 0.6, 0.6), colors: const [Color(0x00FFFFFF), Color(0x77FFFFFF), Color(0x00FFFFFF)]).createShader(r),
            child: e);
      });
}
