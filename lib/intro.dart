import 'package:flutter/material.dart';
import 'magie.dart';

/// Scène fixe : les orbites tournent, le centre change (Amitié, Amour, Famille, FUN-SPACE 2027).
class Intro extends StatefulWidget {
  final Widget suite;
  const Intro(this.suite, {super.key});
  @override
  State<Intro> createState() => _In();
}

class _In extends State<Intro> with SingleTickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: const Duration(milliseconds: 5600));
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

  static const scenes = [
    (Icons.family_restroom_rounded, 'Famille', Color(0xFF0EA968)),
    (Icons.diversity_3_rounded, 'Amis', Color(0xFF2563FF)),
    (Icons.favorite_rounded, 'Couple', Color(0xFFFF2D87)),
    (Icons.work_rounded, 'Collègues', Color(0xFF8B3DFF)),
  ];

  Widget centre() {
    const part = .165;
    final i = (a.value / part).floor();
    if (i >= scenes.length) {
      final p = ((a.value - part * scenes.length) / .18).clamp(0.0, 1.0).toDouble();
      return Transform.scale(
          scale: .4 + .6 * Curves.elasticOut.transform(p),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            degrade('FUN-SPACE', 36, a.value * 3),
            degrade('2027', 82, a.value * 3),
          ]));
    }
    final (icone, nom, couleur) = scenes[i];
    final p = (a.value / part) - i;
    final e = Curves.easeOutBack.transform((p * 2.2).clamp(0.0, 1.0).toDouble());
    final o = (p * 5).clamp(0.0, 1.0).toDouble() * ((1 - p) * 6).clamp(0.0, 1.0).toDouble();
    return Opacity(
        opacity: o,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, .0015)
                ..rotateY((1 - e) * 1.6),
              child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [couleur, Color.lerp(couleur, const Color(0xFF00C8FF), .5)!]),
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: [BoxShadow(color: couleur.withOpacity(.55), blurRadius: 45, spreadRadius: 6)]),
                  child: Icon(icone, size: 82, color: Colors.white))),
          const SizedBox(height: 26),
          Transform.translate(
              offset: Offset(0, 40 * (1 - e)),
              child: Text(nom, style: TextStyle(color: couleur, fontSize: 40, fontWeight: FontWeight.w900, letterSpacing: 2, decoration: TextDecoration.none))),
        ]));
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 600),
      child: fini
          ? KeyedSubtree(key: const ValueKey('app'), child: widget.suite)
          : GestureDetector(
              key: const ValueKey('intro'),
              onTap: passer,
              child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: const BoxDecoration(gradient: RadialGradient(radius: 1.1, colors: [Colors.white, Color(0xFFEAF2FF), Color(0xFFF6E9FF)])),
                  child: AnimatedBuilder(
                      animation: a,
                      builder: (_, __) => CustomPaint(
                          painter: Orbites(a.value * 3),
                          child: Center(child: centre()))))));
}
