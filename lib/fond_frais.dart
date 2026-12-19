import 'dart:math';
import 'package:flutter/material.dart';
import 'commun.dart';

/// Fond vivant : grands halos colorés qui dérivent doucement + petites bulles qui montent.
/// [palettes] : une liste de couleurs par page ; avec [page] (ex. TabController.animation)
/// la couleur glisse en douceur d'un onglet à l'autre.
class FondFrais extends StatefulWidget {
  final List<List<Color>> palettes;
  final Animation<double>? page;
  const FondFrais({super.key, required this.palettes, this.page});

  /// Raccourci : une seule palette.
  FondFrais.simple(List<Color> couleurs, {Key? key}) : this(key: key, palettes: [couleurs]);

  @override
  State<FondFrais> createState() => _FondEtat();
}

class _FondEtat extends State<FondFrais> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 28))..repeat();

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  List<Color> palette() {
    final p = widget.palettes;
    final pos = (widget.page?.value ?? 0.0).clamp(0.0, (p.length - 1).toDouble()).toDouble();
    final i = pos.floor();
    final j = min(i + 1, p.length - 1);
    final f = pos - i;
    final n = min(p[i].length, p[j].length);
    return [for (var k = 0; k < n; k++) Color.lerp(p[i][k], p[j][k], f)!];
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
      child: RepaintBoundary(
          child: AnimatedBuilder(
              animation: Listenable.merge([c, if (widget.page != null) widget.page!]),
              builder: (_, __) => CustomPaint(painter: _Peintre(c.value, palette(), sombre.value), size: Size.infinite))));
}

class _Peintre extends CustomPainter {
  final double t;
  final List<Color> cols;
  final bool noir;
  _Peintre(this.t, this.cols, this.noir);

  @override
  void paint(Canvas cv, Size sz) {
    final r = Offset.zero & sz;
    cv.drawRect(r, Paint()..color = fond);
    final force = noir ? 0.30 : 0.20;
    for (var k = 0; k < cols.length; k++) {
      final a = t * 2 * pi + k * 2.1;
      final o = Offset(sz.width * (0.5 + 0.42 * sin(a * (1 + k * 0.23))), sz.height * (0.5 + 0.38 * cos(a * (0.8 + k * 0.17) + k)));
      final rayon = sz.shortestSide * (0.75 + 0.12 * sin(a * 1.7));
      cv.drawCircle(o, rayon, Paint()..shader = RadialGradient(colors: [cols[k].withOpacity(force), cols[k].withOpacity(0)]).createShader(Rect.fromCircle(center: o, radius: rayon)));
    }
    for (var q = 0; q < 26; q++) {
      final x = (sin(q * 12.9898) * 0.5 + 0.5) * sz.width + sin(t * 2 * pi * (1 + q % 3) + q) * 10;
      final y = sz.height * (1 - ((q * 0.071 + t * (1 + q % 4)) % 1.0));
      final col = cols[q % cols.length];
      cv.drawCircle(Offset(x, y), 1.6 + (q % 4) * 1.3, Paint()..color = col.withOpacity((noir ? 0.30 : 0.22) + (q % 3) * 0.05));
    }
  }

  @override
  bool shouldRepaint(_Peintre o) => o.t != t || o.noir != noir || o.cols != cols;
}

/// Barre d'onglets en pastille : tous les onglets sont visibles (aucun défilement),
/// l'onglet actif glisse et se colore.
class OngletsFrais extends StatelessWidget {
  final TabController controller;
  final List<(IconData, String, Color)> items;
  const OngletsFrais({super.key, required this.controller, required this.items});

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: Container(
          height: 58,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
              color: surface.withOpacity(sombre.value ? 0.75 : 0.85),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: accent.withOpacity(0.18)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(sombre.value ? 0.25 : 0.07), blurRadius: 16, offset: const Offset(0, 6))]),
          child: LayoutBuilder(builder: (_, bc) {
            final w = bc.maxWidth / items.length;
            return AnimatedBuilder(
                animation: controller.animation!,
                builder: (_, __) {
                  final pos = controller.animation!.value;
                  final i = pos.round().clamp(0, items.length - 1).toInt();
                  return Stack(children: [
                    Positioned(
                        left: pos * w,
                        width: w,
                        top: 0,
                        bottom: 0,
                        child: Container(
                            decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [items[i].$3, Color.lerp(items[i].$3, const Color(0xFF7B2FFF), 0.5)!]),
                                borderRadius: BorderRadius.circular(25),
                                boxShadow: [BoxShadow(color: items[i].$3.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4))]))),
                    Row(children: [
                      for (var k = 0; k < items.length; k++)
                        Expanded(
                            child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => controller.animateTo(k, duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic),
                                child: Center(
                                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  AnimatedScale(scale: i == k ? 1.15 : 1, duration: const Duration(milliseconds: 250), child: Icon(items[k].$1, size: 20, color: i == k ? Colors.white : doux)),
                                  const SizedBox(height: 2),
                                  Text(items[k].$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: i == k ? Colors.white : doux)),
                                ])))),
                    ]),
                  ]);
                });
          })));
}
