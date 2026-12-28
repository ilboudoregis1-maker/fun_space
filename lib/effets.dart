import 'sons.dart';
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
    final d = decors[deco.value];
    final r = Offset.zero & s;
    c.drawRect(r, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: noir ? const [Color(0xFF0B1030), Color(0xFF070B1F), Color(0xFF0A1236)] : d.$2).createShader(r));
    final cols = d.$3;
    for (var i = 0; i < 3; i++) {
      final o = Offset(s.width * (i.isEven ? .95 : .05) + 20 * m.sin(2 * m.pi * (v + i / 3)), s.height * (.12 + .38 * i));
      c.drawCircle(o, 190, Paint()..shader = RadialGradient(colors: [cols[i % 2].withOpacity(.2), cols[i % 2].withOpacity(0)]).createShader(Rect.fromCircle(center: o, radius: 190)));
    }
    final trait = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var i = 0; i < 2; i++) {
      c.save();
      c.translate(s.width * (i == 0 ? .9 : .1), s.height * (i == 0 ? .2 : .8));
      c.rotate((i == 0 ? 1 : -1) * 2 * m.pi * v);
      for (var k = 0; k < 3; k++) {
        c.drawOval(Rect.fromCenter(center: Offset.zero, width: 170.0 + 60 * k, height: 70.0 + 26 * k), trait..color = cols[k % 2].withOpacity(.16));
      }
      c.drawCircle(const Offset(85, 0), 4, Paint()..color = cols[i].withOpacity(.6));
      c.restore();
    }
    for (var i = 0; i < 18; i++) {
      final x = s.width * ((i * .381 + .07) % 1);
      final y = s.height * (1 - (v * (1 + i % 3) + i * .083) % 1);
      final l = 3.0 + i % 3;
      final p = Paint()
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..color = cols[i % 2].withOpacity(.25 + .3 * m.sin(2 * m.pi * (v * 8 + i * .2)).abs());
      c.drawLine(Offset(x - l, y), Offset(x + l, y), p);
      c.drawLine(Offset(x, y - l), Offset(x, y + l), p);
    }
  }

  @override
  bool shouldRepaint(_Fv o) => true;
}
