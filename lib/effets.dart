import 'dart:math' as m;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'commun.dart';

final sonActif = ValueNotifier<bool>(true);

Future<void> chargerSon() async {
  try {
    final p = await SharedPreferences.getInstance();
    sonActif.value = p.getBool('son') ?? true;
  } catch (_) {}
}

Future<void> basculerSon() async {
  sonActif.value = !sonActif.value;
  try {
    (await SharedPreferences.getInstance()).setBool('son', sonActif.value);
  } catch (_) {}
}

class _Burst {
  final Offset c;
  final int t0, graine;
  _Burst(this.c, this.t0, this.graine);
}

/// Étincelles + vibration + clic à chaque toucher, sur toute l'app.
class Etincelles extends StatefulWidget {
  final Widget child;
  const Etincelles({super.key, required this.child});
  @override
  State<Etincelles> createState() => _EtEtat();
}

class _EtEtat extends State<Etincelles> with SingleTickerProviderStateMixin {
  final _b = <_Burst>[];
  final _pos = <int, Offset>{};
  final _tps = <int, int>{};
  late final Ticker _tk = createTicker((_) {
    final n = DateTime.now().millisecondsSinceEpoch;
    _b.removeWhere((x) => n - x.t0 > 650);
    if (_b.isEmpty) _tk.stop();
    if (mounted) setState(() {});
  });

  @override
  void initState() {
    super.initState();
    chargerSon();
  }

  @override
  void dispose() {
    _tk.dispose();
    super.dispose();
  }

  void _bas(PointerDownEvent e) {
    _pos[e.pointer] = e.position;
    _tps[e.pointer] = DateTime.now().millisecondsSinceEpoch;
  }

  void _haut(PointerUpEvent e) {
    final p = _pos.remove(e.pointer);
    final t0 = _tps.remove(e.pointer);
    if (p == null || t0 == null) return;
    final n = DateTime.now().millisecondsSinceEpoch;
    if ((e.position - p).distance > 14 || n - t0 > 400) return;
    _b.add(_Burst(e.position, n, n % 997));
    if (_b.length > 6) _b.removeAt(0);
    if (!_tk.isActive) _tk.start();
    HapticFeedback.selectionClick();
    if (sonActif.value) SystemSound.play(SystemSoundType.click);
  }

  @override
  Widget build(BuildContext context) => Directionality(
      textDirection: TextDirection.ltr,
      child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _bas,
          onPointerUp: _haut,
          child: Stack(children: [
            Positioned.fill(child: widget.child),
            Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _Pt(List.of(_b), DateTime.now().millisecondsSinceEpoch)))),
          ])));
}

class _Pt extends CustomPainter {
  final List<_Burst> b;
  final int now;
  _Pt(this.b, this.now);
  static const cs = [Color(0xFF7B2FFF), Color(0xFFF0309A), Color(0xFFFF8A1F), Color(0xFF22D3EE)];

  @override
  void paint(Canvas c, Size s) {
    for (final x in b) {
      final p = ((now - x.t0) / 650).clamp(0.0, 1.0);
      final e = Curves.easeOut.transform(p);
      final r = m.Random(x.graine);
      for (var i = 0; i < 10; i++) {
        final a = (i / 10) * 2 * m.pi + r.nextDouble() * 0.5;
        final d = 18 + 34 * e + r.nextDouble() * 12 * e;
        final o = Offset(x.c.dx + m.cos(a) * d, x.c.dy + m.sin(a) * d);
        c.drawCircle(o, (1 - p) * 4 + 1, Paint()..color = cs[i % 4].withOpacity((1 - p) * 0.9));
      }
      c.drawCircle(x.c, 10 + 26 * e, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = Colors.white.withOpacity((1 - p) * 0.6));
    }
  }

  @override
  bool shouldRepaint(_Pt o) => true;
}

/// Fond vivant : dégradé, lumières qui dérivent, bulles qui montent.
class FondVivant extends StatefulWidget {
  const FondVivant({super.key});
  @override
  State<FondVivant> createState() => _FvEtat();
}

class _FvEtat extends State<FondVivant> with SingleTickerProviderStateMixin {
  late final AnimationController a = AnimationController(vsync: this, duration: const Duration(seconds: 24))..repeat();
  @override
  void dispose() {
    a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
      child: AnimatedBuilder(animation: a, builder: (_, __) => CustomPaint(painter: _Fv(a.value, sombre.value), size: Size.infinite)));
}

class _Fv extends CustomPainter {
  final double v;
  final bool noir;
  _Fv(this.v, this.noir);

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    c.drawRect(
        r,
        Paint()
          ..shader = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: noir ? const [Color(0xFF0B1030), Color(0xFF070B1F), Color(0xFF0A1236)] : const [Color(0xFFEDE7FF), Color(0xFFF2F5FF), Color(0xFFE6F7FF)])
              .createShader(r));
    const orbes = [
      [0xFF7B2FFF, 0.15, 0.10, 0.00, 300.0],
      [0xFFF0309A, 0.90, 0.30, 0.25, 260.0],
      [0xFF22D3EE, 0.20, 0.62, 0.50, 280.0],
      [0xFFFF8A1F, 0.85, 0.88, 0.75, 240.0],
    ];
    for (final o in orbes) {
      final ph = o[3].toDouble();
      final cx = s.width * (o[1].toDouble() + 0.10 * m.sin(2 * m.pi * (v + ph)));
      final cy = s.height * (o[2].toDouble() + 0.07 * m.cos(2 * m.pi * (v + ph)));
      final rad = o[4].toDouble();
      final col = Color(o[0].toInt());
      c.drawCircle(
          Offset(cx, cy),
          rad,
          Paint()
            ..shader = RadialGradient(colors: [col.withOpacity(noir ? 0.34 : 0.26), col.withOpacity(0)]).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: rad)));
    }
    const teintes = [Color(0xFF7B2FFF), Color(0xFFF0309A), Color(0xFF22D3EE)];
    for (var i = 0; i < 12; i++) {
      final x = s.width * ((i * 0.381 + 0.07) % 1.0) + 14 * m.sin(2 * m.pi * (v * 2 + i * 0.17));
      final mont = (v * (1 + (i % 3)) + i * 0.083) % 1.0;
      final y = s.height * (1.05 - mont * 1.1);
      final rr = 3.0 + (i % 4) * 2.0;
      final col = teintes[i % 3];
      c.drawCircle(Offset(x, y), rr, Paint()..color = col.withOpacity(0.10));
      c.drawCircle(Offset(x, y), rr, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = col.withOpacity(0.35));
    }
  }

  @override
  bool shouldRepaint(_Fv o) => o.v != v || o.noir != noir;
}
