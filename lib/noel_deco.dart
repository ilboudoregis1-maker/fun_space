import 'dart:math';
import 'package:flutter/material.dart';

bool get estNoel {
  final d = DateTime.now();
  return d.month == 12 || (d.month == 1 && d.day <= 6);
}

const _rouge = Color(0xFFD01D38), _vert = Color(0xFF127A45), _or = Color(0xFFFFC93C);
Paint _p(Color c) => Paint()..color = c;

void _bonnet(Canvas c, Offset o, double t) {
  Offset a(double x, double y) => o + Offset(x * t, y * t);
  final h = Path()
    ..moveTo(a(.12, .72).dx, a(.12, .72).dy)
    ..quadraticBezierTo(a(.4, -.25).dx, a(.4, -.25).dy, a(.98, .48).dx, a(.98, .48).dy)
    ..lineTo(a(.82, .72).dx, a(.82, .72).dy)
    ..close();
  c.drawPath(h, _p(_rouge));
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(a(.02, .64).dx, a(.02, .64).dy, t * .9, t * .22), Radius.circular(t)), _p(Colors.white));
  c.drawCircle(a(.98, .52), t * .14, _p(Colors.white));
}

void _cadeau(Canvas c, double x, double bas, double t, Color col) {
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, bas - t, t, t), const Radius.circular(3)), _p(col));
  c.drawRect(Rect.fromLTWH(x + t * .42, bas - t, t * .16, t), _p(_or));
  final n = Paint()..color = _or..style = PaintingStyle.stroke..strokeWidth = 2.5;
  c.drawOval(Rect.fromLTWH(x + t * .2, bas - t * 1.25, t * .3, t * .25), n);
  c.drawOval(Rect.fromLTWH(x + t * .5, bas - t * 1.25, t * .3, t * .25), n);
}

void _sapin(Canvas c, double x, double bas, double h, Color col, {bool boules = false}) {
  c.drawRect(Rect.fromLTWH(x - h * .05, bas - h * .12, h * .1, h * .12), _p(const Color(0xFF6B4226)));
  for (var i = 0; i < 3; i++) {
    final y = bas - h * .1 - i * h * .24, w = h * (.36 - i * .08);
    c.drawPath(Path()..moveTo(x - w, y)..lineTo(x, y - h * .42)..lineTo(x + w, y)..close(), _p(col));
    if (boules) {
      c.drawCircle(Offset(x - w * .45, y - h * .08), h * .035, _p(_rouge));
      c.drawCircle(Offset(x + w * .35, y - h * .14), h * .035, _p(_or));
    }
  }
  if (boules) c.drawCircle(Offset(x, bas - h), h * .07, _p(_or));
}

class DecoCarte extends StatelessWidget {
  const DecoCarte({super.key, required this.child, this.neige = false, this.sapin = false, this.bonhomme = false, this.cadeaux = false, this.bonnet, this.taille = 42});
  final Widget child;
  final bool neige, sapin, bonhomme, cadeaux;
  final Offset? bonnet;
  final double taille;
  @override
  Widget build(BuildContext context) => estNoel ? CustomPaint(foregroundPainter: _Deco(this), child: child) : child;
}

class _Deco extends CustomPainter {
  _Deco(this.d);
  final DecoCarte d;
  @override
  void paint(Canvas c, Size s) {
    if (s.height < 20) return;
    if (d.neige) {
      final n = Path()..moveTo(14, 8)..quadraticBezierTo(18, -6, 42, -3);
      for (var x = 42.0; x < s.width - 50; x += 36) {
        n.quadraticBezierTo(x + 18, -10, x + 36, -2);
      }
      n..quadraticBezierTo(s.width - 8, -8, s.width - 12, 10);
      for (var x = s.width - 12; x > 44; x -= 30) {
        n.quadraticBezierTo(x - 15, x % 60 > 30 ? 13 : 3, x - 30, 6);
      }
      c.drawPath(n..close(), _p(Colors.white));
    }
    final bas = s.height - 4;
    if (d.sapin) {
      _sapin(c, s.width - 34, bas, min(s.height * .8, 96), _vert, boules: true);
      _cadeau(c, s.width - 80, bas, 20, _rouge);
      _cadeau(c, s.width - 57, bas, 16, const Color(0xFF2450FF));
    }
    if (d.cadeaux) {
      _cadeau(c, 6, bas, 30, _or.withRed(230));
      _cadeau(c, 34, bas, 20, _rouge);
    }
    if (d.bonhomme) {
      final x = s.width - 30;
      c.drawCircle(Offset(x, bas - 15), 17, _p(Colors.white));
      c.drawCircle(Offset(x, bas - 39), 11, _p(Colors.white));
      c.drawRect(Rect.fromLTWH(x - 8, bas - 61, 16, 13), _p(const Color(0xFF15151F)));
      c.drawRect(Rect.fromLTWH(x - 13, bas - 49, 26, 3), _p(const Color(0xFF15151F)));
      c.drawCircle(Offset(x - 4, bas - 41), 1.6, _p(Colors.black));
      c.drawCircle(Offset(x + 4, bas - 41), 1.6, _p(Colors.black));
      c.drawPath(Path()..moveTo(x, bas - 38)..lineTo(x - 11, bas - 35)..lineTo(x, bas - 34)..close(), _p(Colors.orange));
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - 11, bas - 30, 22, 5), const Radius.circular(3)), _p(_rouge));
    }
    if (d.bonnet != null) _bonnet(c, d.bonnet!, d.taille);
  }

  @override
  bool shouldRepaint(_Deco o) => false;
}

class BarreNoel extends StatelessWidget {
  const BarreNoel({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => estNoel ? CustomPaint(foregroundPainter: _Plus(), child: child) : child;
}

class _Plus extends CustomPainter {
  @override
  void paint(Canvas c, Size s) => _bonnet(c, Offset(s.width / 2 - 8, -16), 40);
  @override
  bool shouldRepaint(_Plus o) => false;
}

class VillageNoel extends StatelessWidget {
  const VillageNoel({super.key});
  @override
  Widget build(BuildContext context) => estNoel ? IgnorePointer(child: CustomPaint(painter: _Village())) : const SizedBox();
}

class _Village extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final h = s.height;
    c.drawPath(Path()..moveTo(0, h - 70)..quadraticBezierTo(s.width * .3, h - 120, s.width * .6, h - 65)..quadraticBezierTo(s.width * .85, h - 30, s.width, h - 90)..lineTo(s.width, h)..lineTo(0, h)..close(), _p(const Color(0x99FFFFFF)));
    for (final x in [.06, .16, .42, .93]) {
      _sapin(c, s.width * x, h - 45, 90, const Color(0x99127A45));
    }
    final m = s.width * .68, b = h - 55;
    c.drawRect(Rect.fromLTWH(m, b - 45, 70, 45), _p(const Color(0xCC8A4B2D)));
    c.drawPath(Path()..moveTo(m - 10, b - 45)..lineTo(m + 35, b - 82)..lineTo(m + 80, b - 45)..close(), _p(Colors.white));
    c.drawRect(Rect.fromLTWH(m + 10, b - 32, 15, 15), _p(_or));
    c.drawRect(Rect.fromLTWH(m + 45, b - 32, 15, 15), _p(_or));
  }

  @override
  bool shouldRepaint(_Village o) => false;
}
