import 'dart:math';
import 'package:flutter/material.dart';

class Noel extends StatefulWidget {
  const Noel({super.key, required this.child});
  final Widget child;
  @override
  State<Noel> createState() => _NoelState();
}

class _NoelState extends State<Noel> with SingleTickerProviderStateMixin {
  late final AnimationController _anim =
      AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();
  bool _voeux = true;
  final bool _fete = DateTime.now().month == 12 ||
      (DateTime.now().month == 1 && DateTime.now().day <= 6);

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) setState(() => _voeux = false);
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(children: [
        Positioned.fill(child: widget.child),
        if (_fete)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(child: CustomPaint(painter: _Neige(_anim))),
            ),
          ),
        if (_fete && _voeux)
          const Positioned(
            left: 24,
            right: 24,
            bottom: 110,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0xEEB3122B),
                  borderRadius: BorderRadius.all(Radius.circular(30)),
                ),
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Text('🎄 Joyeux Noël avec FUN-SPACE ! 🎁',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.none)),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

class _Neige extends CustomPainter {
  _Neige(this.anim) : super(repaint: anim);
  final Animation<double> anim;

  @override
  void paint(Canvas canvas, Size size) {
    final alea = Random(7);
    final flocon = Paint()..color = const Color(0xCCBFE3FF);
    for (var i = 0; i < 55; i++) {
      final x0 = alea.nextDouble() * size.width;
      final y0 = alea.nextDouble();
      final tours = 1 + alea.nextInt(2);
      final y = ((y0 + anim.value * tours) % 1) * size.height;
      final x = x0 + sin(anim.value * 2 * pi * 2 + i) * 12;
      canvas.drawCircle(Offset(x, y), 1.5 + alea.nextDouble() * 2.5, flocon);
    }
    const couleurs = [Color(0xFFE0202C), Color(0xFF13A456), Color(0xFFFFC627)];
    final phase = (anim.value * 24).floor();
    for (var i = 0; i * 26 < size.width; i++) {
      canvas.drawCircle(Offset(13 + i * 26, i.isEven ? 4 : 8), 4,
          Paint()..color = couleurs[(i + phase) % 3]);
    }
  }

  @override
  bool shouldRepaint(_Neige old) => false;
}
