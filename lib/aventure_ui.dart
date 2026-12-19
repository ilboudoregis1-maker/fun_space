import 'dart:math';
import 'package:flutter/material.dart';
import 'commun.dart';
import 'sons.dart';

class FondAventure extends StatefulWidget {
  const FondAventure({super.key});
  @override
  State<FondAventure> createState() => _FondE();
}

class _FondE extends State<FondAventure> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 24))..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(child: AnimatedBuilder(animation: c, builder: (_, __) => CustomPaint(painter: _Fond(c.value), size: Size.infinite)));
}

class _Fond extends CustomPainter {
  final double t;
  _Fond(this.t);
  @override
  void paint(Canvas cv, Size sz) {
    final r = Offset.zero & sz;
    final noir = sombre.value;
    cv.drawRect(r, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: noir ? const [Color(0xFF050818), Color(0xFF120A33), Color(0xFF062A3A)] : const [Color(0xFFF7F9FF), Color(0xFFEFE9FF), Color(0xFFE2F5FA)]).createShader(r));
    final g = Paint()..color = (noir ? const Color(0xFF22D3EE) : const Color(0xFF7B2FFF)).withOpacity(noir ? 0.06 : 0.05)..strokeWidth = 1;
    const pas = 36.0;
    final dy = (t * pas * 4) % pas;
    for (var x = 0.0; x < sz.width; x += pas) {
      cv.drawLine(Offset(x, 0), Offset(x, sz.height), g);
    }
    for (var y = -pas + dy; y < sz.height; y += pas) {
      cv.drawLine(Offset(0, y), Offset(sz.width, y), g);
    }
    for (var q = 0; q < 40; q++) {
      final x = (sin(q * 12.9898) * 0.5 + 0.5) * sz.width;
      final y = sz.height * (1 - ((q * 0.137 + t * (1 + q % 3)) % 1.0));
      final col = q.isEven ? (noir ? const Color(0xFF22D3EE) : const Color(0xFF7B2FFF)) : const Color(0xFFF0309A);
      cv.drawCircle(Offset(x, y), 1.5 + (q % 3) * 1.2, Paint()..color = col.withOpacity((noir ? 0.15 : 0.12) + (q % 4) * 0.06));
    }
  }

  @override
  bool shouldRepaint(_Fond o) => o.t != t;
}

class _Anneau extends CustomPainter {
  final Color c;
  const _Anneau(this.c);
  @override
  void paint(Canvas cv, Size sz) {
    final o = sz.center(Offset.zero);
    final r = sz.width / 2 - 4;
    cv.drawCircle(o, r - 10, Paint()..color = c.withOpacity(0.15));
    final pa = Paint()..color = c..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round;
    for (var q = 0; q < 12; q++) {
      cv.drawArc(Rect.fromCircle(center: o, radius: r), q * pi / 6, pi / 9, false, pa);
    }
  }

  @override
  bool shouldRepaint(_Anneau o) => false;
}

class EvenementVue extends StatefulWidget {
  final String icone, titre, question, a, b, joueur;
  final int risque;
  final bool mien, defi;
  final void Function(int) onChoix;
  const EvenementVue({super.key, required this.icone, required this.titre, required this.question, required this.a, required this.b, required this.joueur, required this.risque, required this.mien, required this.defi, required this.onChoix});
  @override
  State<EvenementVue> createState() => _EvE();
}

class _EvE extends State<EvenementVue> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();

  @override
  void initState() {
    super.initState();
    jouerSon(widget.defi ? 'defi' : 'question');
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Widget bouton(IconData ico, String titre, String sous, List<Color> cols, int k) => Opacity(
      opacity: widget.mien ? 1 : 0.45,
      child: GestureDetector(
          onTap: widget.mien ? () => widget.onChoix(k) : null,
          child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              decoration: BoxDecoration(gradient: LinearGradient(colors: cols), borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: cols[0].withOpacity(0.5), blurRadius: 12)]),
              child: Row(children: [
                Icon(ico, color: Colors.white, size: 30),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(titre, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                  Text(sous, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ])),
                const Icon(Icons.chevron_right_rounded, color: Colors.white),
              ]))));

  @override
  Widget build(BuildContext context) {
    final couleur = widget.defi ? const Color(0xFFF0309A) : const Color(0xFF3B82F6);
    return Container(
        color: Colors.black.withOpacity(0.5),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(16),
        child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.6, end: 1.0),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutBack,
            builder: (_, v, w) => Opacity(opacity: v.clamp(0.0, 1.0), child: Transform.scale(scale: v, child: w)),
            child: AnimatedBuilder(
                animation: c,
                builder: (_, __) {
                  final p = (sin(c.value * 2 * pi) + 1) / 2;
                  return SingleChildScrollView(
                      child: Container(
                          constraints: const BoxConstraints(maxWidth: 420),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [surface, Color.lerp(surface, couleur, 0.12)!]),
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: couleur.withOpacity(0.6 + 0.4 * p), width: 2),
                              boxShadow: [BoxShadow(color: couleur.withOpacity(0.3 + 0.3 * p), blurRadius: 20 + 20 * p)]),
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            Text('◢ ${t('AVENTURE', 'ADVENTURE')} ◣', style: TextStyle(color: accent, letterSpacing: 4, fontSize: 11, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(widget.joueur.toUpperCase(), style: TextStyle(color: doux, letterSpacing: 3, fontSize: 11)),
                            const SizedBox(height: 10),
                            Stack(alignment: Alignment.center, children: [
                              Transform.rotate(angle: c.value * 2 * pi, child: CustomPaint(size: const Size(150, 150), painter: _Anneau(couleur))),
                              Text(widget.icone, style: const TextStyle(fontSize: 76)),
                            ]),
                            const SizedBox(height: 10),
                            Text(widget.titre, textAlign: TextAlign.center, style: TextStyle(color: clair, fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: 3, shadows: [Shadow(color: couleur.withOpacity(0.35), blurRadius: 10)])),
                            const SizedBox(height: 10),
                            Text(widget.question, textAlign: TextAlign.center, style: TextStyle(color: clair, fontSize: 21, height: 1.25)),
                            const SizedBox(height: 6),
                            bouton(Icons.casino_rounded, widget.a, '${t('Risque', 'Risk')} · ${widget.risque}% ${t('de réussite', 'success')}', [couleur, const Color(0xFF7B2FFF)], 0),
                            bouton(Icons.shield_rounded, widget.b, t('Sans risque', 'Safe'), [const Color(0xFF0E9FB5), const Color(0xFF14B86A)], 1),
                            if (!widget.mien) Padding(padding: const EdgeInsets.only(top: 12), child: Text('${widget.joueur} ${t('réfléchit…', 'is thinking…')}', style: TextStyle(color: doux, fontStyle: FontStyle.italic))),
                          ])));
                })));
  }
}
