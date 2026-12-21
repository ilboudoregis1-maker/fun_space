import 'package:flutter/material.dart';

/// Petite signature animée « By CNS.corp », en bas de l'écran.
class Signature extends StatefulWidget {
  const Signature({super.key});
  @override
  State<Signature> createState() => _SigEtat();
}

class _SigEtat extends State<Signature> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final v = Curves.easeInOut.transform(_c.value);
        return Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Opacity(
                opacity: 0.55 + 0.45 * v,
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Transform.rotate(
                      angle: (v - 0.5) * 0.3,
                      child: const Icon(Icons.auto_awesome_rounded, size: 14, color: Color(0xFF9D5CFF))),
                  const SizedBox(width: 6),
                  ShaderMask(
                      shaderCallback: (r) => LinearGradient(
                          colors: const [Color(0xFF7B2FFF), Color(0xFFF0309A), Color(0xFF3B82F6)],
                          begin: Alignment(-1 + 2 * v, 0),
                          end: Alignment(1 + 2 * v, 0)).createShader(r),
                      child: const Text('By CNS.corp', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: Colors.white))),
                ])));
      });
}
