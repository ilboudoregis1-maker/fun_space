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
  late final a = AnimationController(vsync: this, duration: const Duration(milliseconds: 5200));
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
    (Icons.handshake_rounded, 'Amitié', Color(0xFF2563FF)),
    (Icons.favorite_rounded, 'Amour', Color(0xFFFF3DA8)),
    (Icons.home_rounded, 'Famille', Color(0xFF12B76A)),
  ];

  Widget centre() {
    final i = (a.value / .2).floor();
    if (i >= 3) {
      return Column(key: const ValueKey(3), mainAxisSize: MainAxisSize.min, children: [
        degrade('FUN-SPACE', 34, a.value),
        degrade('2027', 68, a.value),
      ]);
    }
    final (icone, nom, couleur) = scenes[i];
    return Column(key: ValueKey(i), mainAxisSize: MainAxisSize.min, children: [
      Icon(icone, size: 88, color: couleur),
      const SizedBox(height: 10),
      Text(nom, style: TextStyle(color: couleur, fontSize: 30, fontWeight: FontWeight.w900, decoration: TextDecoration.none)),
    ]);
  }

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
                  decoration: const BoxDecoration(gradient: RadialGradient(radius: 1.1, colors: [Colors.white, Color(0xFFEAF2FF), Color(0xFFF6E9FF)])),
                  child: AnimatedBuilder(
                      animation: a,
                      builder: (_, __) => CustomPaint(
                          painter: Orbites(a.value * 1.5),
                          child: Center(
                              child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 380),
                                  transitionBuilder: (w, an) => FadeTransition(opacity: an, child: ScaleTransition(scale: Tween(begin: .6, end: 1.0).animate(an), child: w)),
                                  child: centre())))))));
}
