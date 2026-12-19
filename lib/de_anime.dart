import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Dé animé dessiné en vectoriel : il saute, tourne dans les trois axes, rebondit
/// puis se pose sur la face [valeur]. Une nouvelle animation démarre à chaque
/// changement de [jet] (compteur de lancers).
class DeAnime extends StatefulWidget {
  final int valeur; // 0 = pas encore lancé
  final int jet;
  final double taille;
  const DeAnime({super.key, required this.valeur, required this.jet, this.taille = 64});
  @override
  State<DeAnime> createState() => _DeEtat();
}

class _DeEtat extends State<DeAnime> with TickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300), value: 1);
  late final AnimationController repos = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat(reverse: true);

  @override
  void didUpdateWidget(DeAnime old) {
    super.didUpdateWidget(old);
    if (widget.jet > old.jet) {
      HapticFeedback.mediumImpact();
      c.forward(from: 0).then((_) {
        if (mounted) HapticFeedback.heavyImpact();
      });
    }
  }

  @override
  void dispose() {
    c.dispose();
    repos.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.taille;
    return SizedBox(
        width: s * 1.6,
        height: s * 1.75,
        child: AnimatedBuilder(
            animation: Listenable.merge([c, repos]),
            builder: (_, __) {
              final t = c.value;
              final roule = t < 1;
              final e = Curves.easeOutCubic.transform(t);
              final rebond = roule ? (sin(t * pi * 3).abs()) * (1 - t) * s * 0.85 : 0.0;
              final haut = roule ? rebond + sin(t * pi).clamp(0.0, 1.0) * s * 0.25 : 0.0;
              final repose = roule ? 0.0 : sin(repos.value * pi) * 3;
              final reste = 1 - e;
              final face = widget.valeur == 0 ? 5 : (t < 0.82 ? 1 + ((t * 24).floor() * 5 + widget.jet) % 6 : widget.valeur);
              final pop = (t > 0.88 && roule) ? 1 + 0.18 * sin(((t - 0.88) / 0.12) * pi) : 1.0;
              final m = Matrix4.identity()
                ..setEntry(3, 2, 0.0016)
                ..rotateX(reste * pi * 5)
                ..rotateY(reste * pi * 4)
                ..rotateZ(reste * pi * 3)
                ..scale(pop);
              final ombre = (1 - (haut / (s * 1.1)).clamp(0.0, 1.0));
              return Stack(alignment: Alignment.bottomCenter, children: [
                Positioned(
                    bottom: 2,
                    child: Container(
                        width: s * (0.45 + 0.4 * ombre),
                        height: s * 0.12,
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(s), color: Colors.black.withOpacity(0.10 + 0.28 * ombre)))),
                Positioned(
                    bottom: s * 0.12 + haut + repose,
                    child: Transform(
                        alignment: Alignment.center,
                        transform: m,
                        child: Container(
                            width: s,
                            height: s,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(s * 0.22),
                                boxShadow: [BoxShadow(color: const Color(0xFF7B2FFF).withOpacity(roule ? 0.55 : 0.3), blurRadius: roule ? 22 : 12)]),
                            child: CustomPaint(painter: _FaceDe(face))))),
              ]);
            }));
  }
}

class _FaceDe extends CustomPainter {
  final int n;
  const _FaceDe(this.n);

  static const _a = 0.26, _b = 0.5, _c = 0.74;
  List<Offset> get _pips {
    switch (n) {
      case 1:
        return const [Offset(_b, _b)];
      case 2:
        return const [Offset(_a, _a), Offset(_c, _c)];
      case 3:
        return const [Offset(_a, _a), Offset(_b, _b), Offset(_c, _c)];
      case 4:
        return const [Offset(_a, _a), Offset(_c, _a), Offset(_a, _c), Offset(_c, _c)];
      case 5:
        return const [Offset(_a, _a), Offset(_c, _a), Offset(_b, _b), Offset(_a, _c), Offset(_c, _c)];
      default:
        return const [Offset(_a, _a), Offset(_c, _a), Offset(_a, _b), Offset(_c, _b), Offset(_a, _c), Offset(_c, _c)];
    }
  }

  @override
  void paint(Canvas cv, Size sz) {
    final r = RRect.fromRectAndRadius(Offset.zero & sz, Radius.circular(sz.width * 0.22));
    cv.drawRRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.white, Color(0xFFE6E9FF)]).createShader(Offset.zero & sz));
    cv.drawRRect(r.deflate(sz.width * 0.03), Paint()..color = const Color(0xFF7B2FFF).withOpacity(0.10)..style = PaintingStyle.stroke..strokeWidth = sz.width * 0.04);
    cv.drawRRect(r, Paint()..color = const Color(0xFF7B2FFF).withOpacity(0.5)..style = PaintingStyle.stroke..strokeWidth = 2);
    final rayon = sz.width * (n == 1 ? 0.15 : 0.085);
    for (final p in _pips) {
      final o = Offset(p.dx * sz.width, p.dy * sz.height);
      cv.drawCircle(o + Offset(0, rayon * 0.2), rayon, Paint()..color = Colors.black.withOpacity(0.18));
      cv.drawCircle(o, rayon, Paint()..color = n == 1 ? const Color(0xFFE5484D) : const Color(0xFF1B1F4B));
      cv.drawCircle(o - Offset(rayon * 0.3, rayon * 0.3), rayon * 0.28, Paint()..color = Colors.white.withOpacity(0.45));
    }
  }

  @override
  bool shouldRepaint(_FaceDe o) => o.n != n;
}
