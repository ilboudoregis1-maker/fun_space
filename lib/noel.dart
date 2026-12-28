import 'an_deco.dart';
import 'dart:convert';
import 'ouverture_gif.dart';
import 'dart:math';
import 'package:flutter/material.dart';

const _or = Color(0xFFF5C96A), _rouge = Color(0xFFB3122B), _blanc = Color(0xFFFFFDF8);

class Noel extends StatefulWidget {
  const Noel({super.key, required this.child});
  final Widget child;
  @override
  State<Noel> createState() => _NoelState();
}

class _NoelState extends State<Noel> with TickerProviderStateMixin {
  late final _neige = AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();
  late final _magie = AnimationController(vsync: this, duration: const Duration(seconds: 5));
  bool _ferme = true, _ouvert = false;
  final _fete = (DateTime.now().month == 12 && DateTime.now().day <= 27) || false;

  void _ouvrir() {
    if (_ouvert) return;
    setState(() => _ouvert = true);
    _magie.forward();
  }

  @override
  void dispose() {
    _neige.dispose();
    _magie.dispose();
    super.dispose();
  }

  Widget _texte(String s, double t, Color c) => Text(s,
      textAlign: TextAlign.center,
      style: TextStyle(color: c, fontSize: t, fontFamily: 'serif', fontWeight: FontWeight.bold, decoration: TextDecoration.none));

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(children: [
        Positioned.fill(child: widget.child),
        if (_fete && _ferme)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _ferme = false),
              child: _Ouverture(() {
                if (mounted && _ferme) setState(() => _ferme = false);
              }),
            ),
          ),
        const Positioned.fill(child: OuvertureAn()),
        if (_fete)
          Positioned.fill(child: IgnorePointer(child: RepaintBoundary(child: CustomPaint(painter: _Neige(_neige))))),
      ]),
    );
  }
}

Paint _p(Color c) => Paint()..color = c;

void _pere(Canvas c, Offset o, double r) {
  Offset a(double x, double y) => o + Offset(x * r, y * r);
  c.drawCircle(a(0, 0), r * .75, _p(const Color(0xFFF2B996)));
  for (final b in [[-.65, .45, .42], [-.35, .8, .48], [0, .95, .52], [.35, .8, .48], [.65, .45, .42]]) {
    c.drawCircle(a(b[0].toDouble(), b[1].toDouble()), r * b[2], _p(_blanc));
  }
  c.drawOval(Rect.fromCenter(center: a(-.24, .36), width: r * .55, height: r * .26), _p(const Color(0xFFE9EEF5)));
  c.drawOval(Rect.fromCenter(center: a(.24, .36), width: r * .55, height: r * .26), _p(const Color(0xFFE9EEF5)));
  c.drawCircle(a(-.27, -.08), r * .08, _p(const Color(0xFF22150F)));
  c.drawCircle(a(.27, -.08), r * .08, _p(const Color(0xFF22150F)));
  c.drawCircle(a(0, .18), r * .15, _p(const Color(0xFFE07A6A)));
  final bonnet = Path()
    ..moveTo(a(-.8, -.4).dx, a(-.8, -.4).dy)
    ..quadraticBezierTo(a(0, -2.1).dx, a(0, -2.1).dy, a(1.25, -.85).dx, a(1.25, -.85).dy)
    ..lineTo(a(.8, -.4).dx, a(.8, -.4).dy)
    ..close();
  c.drawPath(bonnet, _p(_rouge));
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: a(0, -.45), width: r * 1.8, height: r * .34), Radius.circular(r)), _p(_blanc));
  c.drawCircle(a(1.28, -.8), r * .22, _p(_blanc));
}

class _Surprise extends CustomPainter {
  _Surprise(this.v, this.ouvert);
  final double v;
  final bool ouvert;
  @override
  void paint(Canvas c, Size s) {
    final m = Offset(s.width / 2, s.height * .58);
    final k = Curves.easeOutBack.transform((v * 2).clamp(0.0, 1.0));
    if (ouvert) {
      final alea = Random(3);
      for (var i = 0; i < 70; i++) {
        final ang = alea.nextDouble() * 2 * pi;
        final d = Curves.easeOut.transform(v) * (80 + alea.nextDouble() * s.width * .7);
        c.drawCircle(m + Offset(cos(ang) * d, sin(ang) * d + v * v * 120), 2 + alea.nextDouble() * 3, _p(i.isEven ? _or : _blanc));
      }
      _pere(c, m - Offset(0, 100 * k), 62 * k);
      final x = -90 + (s.width + 260) * v, y = 210 - sin(v * pi) * 40;
      final or = _p(_or);
      c.drawPath(Path()..moveTo(x - 30, y)..quadraticBezierTo(x - 20, y + 28, x + 24, y + 20)..lineTo(x + 30, y + 2)..close(), _p(_rouge));
      c.drawLine(Offset(x - 34, y + 30), Offset(x + 36, y + 30), or..strokeWidth = 3);
      _pere(c, Offset(x, y - 6), 11);
      for (final dx in [65.0, 110.0]) {
        c.drawOval(Rect.fromCenter(center: Offset(x + dx, y + 10), width: 32, height: 15), or);
        c.drawCircle(Offset(x + dx + 18, y - 1), 7, or);
        c.drawLine(Offset(x + dx - 9, y + 14), Offset(x + dx - 16, y + 30), or);
        c.drawLine(Offset(x + dx + 9, y + 14), Offset(x + dx + 16, y + 30), or);
        c.drawLine(Offset(x + dx + 18, y - 6), Offset(x + dx + 25, y - 18), or);
      }
      c.drawCircle(Offset(x + 135, y), 3, _p(Colors.red));
      c.drawLine(Offset(x + 28, y + 8), Offset(x + 125, y + 2), or..strokeWidth = 1);
    }
    final bas = m + const Offset(0, 80);
    final boite = Rect.fromCenter(center: bas, width: 170, height: 120);
    c.drawRRect(RRect.fromRectAndRadius(boite, const Radius.circular(10)), _p(_rouge));
    c.drawRect(Rect.fromCenter(center: bas, width: 26, height: 120), _p(_or));
    final saut = ouvert ? Curves.easeOut.transform((v * 3).clamp(0.0, 1.0)) : 0.0;
    c.save();
    c.translate(bas.dx + saut * 130, bas.dy - 72 + saut * 40);
    c.rotate(saut * .7);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 192, height: 32), const Radius.circular(8)), _p(const Color(0xFFD01D38)));
    c.drawRect(Rect.fromCenter(center: Offset.zero, width: 26, height: 32), _p(_or));
    final noeud = Paint()..color = _or..style = PaintingStyle.stroke..strokeWidth = 8;
    c.drawOval(const Rect.fromLTWH(-48, -44, 46, 28), noeud);
    c.drawOval(const Rect.fromLTWH(2, -44, 46, 28), noeud);
    c.restore();
  }

  @override
  bool shouldRepaint(_Surprise o) => true;
}

class _Neige extends CustomPainter {
  _Neige(this.a) : super(repaint: a);
  final Animation<double> a;
  @override
  void paint(Canvas c, Size s) {
    final alea = Random(7);
    for (var i = 0; i < 45; i++) {
      final x = alea.nextDouble() * s.width + sin(a.value * 4 * pi + i) * 10;
      final y = ((alea.nextDouble() + a.value * (1 + i % 2)) % 1) * s.height;
      c.drawCircle(Offset(x, y), 1 + alea.nextDouble() * 2.2, _p(const Color(0xB3E8F4FF)));
    }
    final phase = (a.value * 28).floor();
    for (var i = 0; i * 30 < s.width; i++) {
      final o = Offset(15 + i * 30, i.isEven ? 3 : 8);
      final col = [_rouge, _or, const Color(0xFF13A456)][(i + phase) % 3];
      c.drawCircle(o, 8, _p(col.withAlpha(60)));
      c.drawCircle(o, 3.5, _p(col));
    }
  }

  @override
  bool shouldRepaint(_Neige o) => false;
}

class _Ouverture extends StatefulWidget {
  const _Ouverture(this.fini);
  final VoidCallback fini;
  @override
  State<_Ouverture> createState() => _OuvertureState();
}

class _OuvertureState extends State<_Ouverture> {
  final _image = base64Decode(gifOuverture);

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 3500), () => widget.fini());
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.25, 0.75],
                colors: [Color(0xFF01054F), Color(0xFF0424AB)])),
        child: Center(
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (r) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, 0.12, 0.88, 1],
                colors: [Color(0x00000000), Color(0xFF000000), Color(0xFF000000), Color(0x00000000)]).createShader(r),
            child: Image.memory(_image, width: double.infinity, fit: BoxFit.fitWidth, gaplessPlayback: true),
          ),
        ),
      );
}
