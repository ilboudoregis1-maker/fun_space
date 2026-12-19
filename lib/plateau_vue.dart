import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'commun.dart';
import 'sons.dart';

const _lieux = <(String, String)>[
  ('Camp de base', 'Base camp'), ('Forêt', 'Forest'), ('Coffre d’or', 'Gold chest'), ('Temple', 'Temple'),
  ('Volcan', 'Volcano'), ('Rivière', 'River'), ('Portail', 'Portal'), ('Grotte', 'Cave'),
  ('Tempête', 'Storm'), ('Falaise', 'Cliff'), ('Oasis', 'Oasis'), ('Marais', 'Swamp'),
  ('Sables', 'Quicksand'), ('Ruines', 'Ruins'), ('Pont', 'Bridge'), ('Boussole', 'Compass'),
  ('Diamants', 'Diamonds'), ('Jungle', 'Jungle'), ('Brouillard', 'Fog'), ('Oracle', 'Oracle'),
  ('Montagne', 'Mountain'), ('Serpents', 'Snakes'), ('Pirates', 'Pirates'), ('Gué', 'Ford'),
];
const _teintes = <String, Color>{
  'depart': Color(0xFF14B86A), 'defi': Color(0xFFF0309A), 'question': Color(0xFF3B82F6),
  'bonus': Color(0xFFF5B301), 'piege': Color(0xFFE5484D), 'rejoue': Color(0xFF9D5CFF), 'passe': Color(0xFF64748B),
};
const _leg = <(String, String, String, String, String)>[
  ('depart', 'Départ', 'Start', 'Départ pile : +3 points', 'Land on it: +3 points'),
  ('defi', 'Épreuve', 'Trial', 'Aventure : gain ou perte au hasard', 'Adventure: random gain or loss'),
  ('bonus', 'Trésor', 'Treasure', '+2 points et 2 cases en avant', '+2 points and 2 steps forward'),
  ('question', 'Mystère', 'Mystery', 'Rencontre surprise, bonne ou mauvaise', 'Surprise encounter, good or bad'),
  ('piege', 'Piège', 'Trap', 'Recule de 3 cases et -1 point', 'Back 3 steps and -1 point'),
  ('rejoue', 'Rejoue', 'Again', 'Tu relances le dé', 'Roll the dice again'),
  ('passe', 'Tempête', 'Storm', 'Tu passes ton prochain tour', 'Skip your next turn'),
];

Color _sombre(Color c) => HSLColor.fromColor(c).withLightness(0.25).toColor();

const _cols = 6, _rows = 8, _cell = 108.0;

Offset _pt(int i) {
  if (i < 6) return Offset(i.toDouble(), 0);
  if (i < 13) return Offset(5, (i - 5).toDouble());
  if (i < 18) return Offset(5 - (i - 12).toDouble(), 7);
  return Offset(0, 6 - (i - 18).toDouble());
}

void ouvrirLegende(BuildContext ctx) => showModalBottomSheet(
    context: ctx,
    backgroundColor: Colors.transparent,
    builder: (_) => Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: const Color(0xFF0B1230), borderRadius: BorderRadius.circular(26), border: Border.all(color: const Color(0xFF22D3EE), width: 1.5)),
        child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(t('LÉGENDE', 'LEGEND'), style: const TextStyle(color: Color(0xFF22D3EE), letterSpacing: 4, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          for (final x in _leg)
            Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(children: [
                  SizedBox(width: 42, height: 42, child: CustomPaint(painter: _Icone(x.$1, _teintes[x.$1]!, Colors.white54, 0))),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t(x.$2, x.$3), style: TextStyle(color: _teintes[x.$1], fontWeight: FontWeight.w800, fontSize: 17)),
                    Text(t(x.$4, x.$5), style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ])),
                ])),
        ]))));

class PlateauVue extends StatefulWidget {
  final List<String> types;
  final List<int> pos;
  final int idx;
  final bool fin;
  final Widget fond;
  final Widget centre;
  final Widget Function(int, double) pion;
  const PlateauVue({super.key, required this.types, required this.pos, required this.idx, required this.fin, required this.fond, required this.centre, required this.pion});
  @override
  State<PlateauVue> createState() => _PVState();
}

class _PVState extends State<PlateauVue> with TickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);
  late final AnimationController cam = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
  late final Animation<double> camCourbe = CurvedAnimation(parent: cam, curve: Curves.easeInOutCubic);
  final tc = TransformationController();
  Matrix4Tween? tw;
  late List<int> aff = [...widget.pos];
  Timer? tm;
  Size vue = Size.zero;
  String? cleCam;

  @override
  void initState() {
    super.initState();
    camCourbe.addListener(() {
      final w = tw;
      if (w != null) tc.value = w.transform(camCourbe.value);
    });
  }

  void suivre() {
    if (!mounted || vue == Size.zero || aff.isEmpty) return;
    final p = _pt(aff[widget.idx.clamp(0, aff.length - 1)]);
    final sc = tc.value.getMaxScaleOnAxis();
    const wx = _cols * _cell, wy = _rows * _cell;
    double borne(double v, double lo, double hi) => v < lo ? lo : (v > hi ? hi : v);
    var tx = vue.width / 2 - (p.dx + 0.5) * _cell * sc;
    var ty = vue.height * 0.36 - (p.dy + 0.5) * _cell * sc;
    tx = wx * sc <= vue.width ? (vue.width - wx * sc) / 2 : borne(tx, vue.width - wx * sc, 0);
    ty = wy * sc <= vue.height ? (vue.height - wy * sc) / 2 : borne(ty, vue.height - wy * sc, 0);
    tw = Matrix4Tween(begin: tc.value.clone(), end: Matrix4(sc, 0, 0, 0, 0, sc, 0, 0, 0, 0, 1, 0, tx, ty, 0, 1));
    cam.forward(from: 0);
  }

  @override
  void didUpdateWidget(PlateauVue old) {
    super.didUpdateWidget(old);
    tm ??= Timer.periodic(const Duration(milliseconds: 260), (_) {
      if (aff.length != widget.pos.length) aff = [...widget.pos];
      var bouge = false;
      for (var p = 0; p < aff.length; p++) {
        final cible = widget.pos[p];
        if (aff[p] == cible) continue;
        final av = (cible - aff[p] + 24) % 24;
        aff[p] = av <= 12 ? (aff[p] + 1) % 24 : (aff[p] + 23) % 24;
        bouge = true;
      }
      if (bouge) jouerSon('pas');
      if (bouge && mounted) setState(() {});
      if (!bouge) {
        tm?.cancel();
        tm = null;
      }
    });
  }

  @override
  void dispose() {
    tm?.cancel();
    c.dispose();
    cam.dispose();
    tc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ps = aff.length == widget.pos.length ? aff : widget.pos;
    final actifPos = ps.isEmpty ? -1 : ps[widget.idx.clamp(0, ps.length - 1)];
    const wx = _cols * _cell, wy = _rows * _cell;
    return LayoutBuilder(builder: (ctx, bc) {
      vue = Size(bc.maxWidth, bc.maxHeight);
      final cle = '${widget.idx}:$actifPos';
      if (cle != cleCam) {
        cleCam = cle;
        WidgetsBinding.instance.addPostFrameCallback((_) => suivre());
      }
      return InteractiveViewer(
          transformationController: tc,
          constrained: false,
          minScale: 0.45,
          maxScale: 1.8,
          boundaryMargin: const EdgeInsets.all(120),
          child: SizedBox(
              width: wx,
              height: wy,
              child: Stack(children: [
                Positioned.fill(child: Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0A2540), Color(0xFF0B3B4A), Color(0xFF0A2540)])))),
                Positioned(left: _cell, top: _cell, width: _cell * 4, height: _cell * 6, child: ClipRRect(borderRadius: BorderRadius.circular(30), child: FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge, child: SizedBox(width: 560, height: 500, child: widget.fond)))),
                for (var i = 0; i < widget.types.length; i++)
                  Positioned(
                      left: _pt(i).dx * _cell,
                      top: _pt(i).dy * _cell,
                      width: _cell,
                      height: _cell,
                      child: _Case(i: i, type: widget.types[i], cell: _cell, actif: i == actifPos && !widget.fin, a: c)),
                Positioned(left: _cell, top: _cell * 2.5, width: _cell * 4, height: _cell * 3, child: widget.centre),
                for (var p = 0; p < ps.length; p++)
                  AnimatedPositioned(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.linear,
                      left: _pt(ps[p]).dx * _cell + (((p % 3) - 1) * _cell * 0.13),
                      top: _pt(ps[p]).dy * _cell + ((p ~/ 3) * _cell * 0.16) - _cell * 0.1,
                      width: _cell,
                      height: _cell,
                      child: Center(child: AnimatedScale(scale: p == widget.idx && !widget.fin ? 1.25 : 1.0, duration: const Duration(milliseconds: 300), child: widget.pion(p, _cell * 0.66)))),
              ])));
    });
  }
}

class _Case extends StatelessWidget {
  final int i;
  final String type;
  final double cell;
  final bool actif;
  final Animation<double> a;
  const _Case({required this.i, required this.type, required this.cell, required this.actif, required this.a});

  @override
  Widget build(BuildContext context) {
    final col = _teintes[type]!;
    final d = _sombre(col);
    final nom = t(_lieux[i % 24].$1, _lieux[i % 24].$2);
    return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _fiche(context, i, type),
        child: Padding(
        padding: EdgeInsets.all(i % 6 == 0 ? 1 : 2),
        child: AnimatedBuilder(
            animation: a,
            builder: (_, __) {
              final p = Curves.easeInOut.transform(a.value);
              return Container(
                  decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E7),
                      borderRadius: BorderRadius.circular(cell * 0.16),
                      border: Border.all(color: actif ? Colors.white : d, width: actif ? 3 : 1.5),
                      boxShadow: [BoxShadow(color: col.withOpacity(actif ? 0.5 + 0.4 * p : 0.35), blurRadius: actif ? 8 + 10 * p : 4), BoxShadow(color: d, offset: Offset(0, cell * 0.05))]),
                  child: ClipRRect(
                      borderRadius: BorderRadius.circular(cell * 0.13),
                      child: Column(children: [
                        Container(height: cell * 0.24, width: double.infinity, color: col, alignment: Alignment.center, child: FittedBox(fit: BoxFit.scaleDown, child: Text(i == 0 ? t('DÉPART', 'START') : '${i + 1}', style: TextStyle(color: Colors.white, fontSize: cell * 0.17, fontWeight: FontWeight.w800)))),
                        Expanded(child: Transform.scale(scale: actif ? 1.1 + 0.12 * p : 1.0, child: CustomPaint(painter: _Icone(type, col, d, actif ? p : 0), size: Size.infinite))),
                        Container(height: cell * 0.22, width: double.infinity, color: col.withOpacity(0.15), alignment: Alignment.center, child: FittedBox(fit: BoxFit.scaleDown, child: Text(nom, style: TextStyle(fontSize: cell * 0.15, color: d, fontWeight: FontWeight.w700)))),
                      ])));
            })));
  }
}

class _Icone extends CustomPainter {
  final String type;
  final Color c, d;
  final double p;
  const _Icone(this.type, this.c, this.d, this.p);

  Paint _f(Color col) => Paint()..color = col..isAntiAlias = true;
  Paint _l(Color col, double w) => Paint()..color = col..style = PaintingStyle.stroke..strokeWidth = w..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..isAntiAlias = true;

  Path _etoile(Offset o, double r1, double r2, int n, double rot) {
    final path = Path();
    for (var q = 0; q < n * 2; q++) {
      final r = q.isEven ? r1 : r2;
      final an = rot + q * pi / n;
      final pt = Offset(o.dx + r * cos(an), o.dy + r * sin(an));
      if (q == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    return path;
  }

  void _texte(Canvas cv, String s, Offset o, double taille, Color col) {
    final tp = TextPainter(text: TextSpan(text: s, style: TextStyle(color: col, fontSize: taille, fontWeight: FontWeight.w900)), textDirection: TextDirection.ltr)..layout();
    tp.paint(cv, o - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  void paint(Canvas cv, Size sz) {
    final s = min(sz.width, sz.height);
    final o = Offset(sz.width / 2, sz.height / 2);
    final k = s * (1 + 0.08 * p);
    switch (type) {
      case 'depart':
        cv.drawLine(Offset(o.dx - k * 0.28, o.dy + k * 0.45), Offset(o.dx - k * 0.28, o.dy - k * 0.45), _l(d, k * 0.09));
        final fl = Path()..moveTo(o.dx - k * 0.28, o.dy - k * 0.45)..lineTo(o.dx + k * 0.42, o.dy - k * 0.22)..lineTo(o.dx - k * 0.28, o.dy + k * 0.02)..close();
        cv.drawPath(fl, _f(c));
        cv.drawPath(fl, _l(d, k * 0.04));
        break;
      case 'defi':
        for (final sg in [1, -1]) {
          final a = Offset(o.dx - sg * k * 0.4, o.dy - k * 0.4);
          final b = Offset(o.dx + sg * k * 0.4, o.dy + k * 0.4);
          final g = Offset.lerp(a, b, 0.68)!;
          final pp = Offset(1, -sg * 1.0) * (k * 0.11);
          cv.drawLine(a, g, _l(const Color(0xFF64748B), k * 0.1));
          cv.drawLine(g, b, _l(c, k * 0.09));
          cv.drawLine(g + pp, g - pp, _l(d, k * 0.09));
          cv.drawCircle(b, k * 0.07, _f(d));
        }
        break;
      case 'bonus':
        final et = _etoile(Offset(o.dx, o.dy + k * 0.03), k * 0.48, k * 0.21, 5, -pi / 2);
        cv.drawPath(et, _f(c));
        cv.drawPath(et, _l(d, k * 0.05));
        cv.drawCircle(Offset(o.dx - k * 0.1, o.dy - k * 0.1), k * 0.05, _f(Colors.white70));
        break;
      case 'question':
        cv.drawCircle(o, k * 0.44, _f(c));
        cv.drawCircle(o, k * 0.44, _l(d, k * 0.05));
        _texte(cv, '?', o, k * 0.64, Colors.white);
        break;
      case 'piege':
        cv.save();
        cv.translate(o.dx, o.dy);
        cv.rotate(p * 0.35);
        cv.translate(-o.dx, -o.dy);
        cv.drawPath(_etoile(o, k * 0.5, k * 0.27, 9, 0), _f(c));
        cv.drawPath(_etoile(o, k * 0.3, k * 0.14, 9, 0.2), _f(const Color(0xFFFFC53D)));
        cv.restore();
        _texte(cv, '!', o, k * 0.36, d);
        break;
      case 'rejoue':
        cv.save();
        cv.translate(o.dx, o.dy);
        cv.rotate(p * 0.8);
        cv.translate(-o.dx, -o.dy);
        for (final a0 in [0.0, pi]) {
          final r = k * 0.33;
          cv.drawArc(Rect.fromCircle(center: o, radius: r), a0 + 0.3, pi * 0.7, false, _l(c, k * 0.11));
          final e = a0 + 0.3 + pi * 0.7;
          final ep = o + Offset(cos(e), sin(e)) * r;
          final tg = Offset(-sin(e), cos(e));
          final nm = Offset(cos(e), sin(e));
          final ah = Path()
            ..moveTo(ep.dx + tg.dx * k * 0.2, ep.dy + tg.dy * k * 0.2)
            ..lineTo(ep.dx + nm.dx * k * 0.15, ep.dy + nm.dy * k * 0.15)
            ..lineTo(ep.dx - nm.dx * k * 0.15, ep.dy - nm.dy * k * 0.15)
            ..close();
          cv.drawPath(ah, _f(c));
        }
        cv.restore();
        break;
      case 'passe':
        final w = k * 0.3, h = k * 0.42;
        final top = Path()..moveTo(o.dx - w, o.dy - h)..lineTo(o.dx + w, o.dy - h)..lineTo(o.dx, o.dy)..close();
        final bas = Path()..moveTo(o.dx - w, o.dy + h)..lineTo(o.dx + w, o.dy + h)..lineTo(o.dx, o.dy)..close();
        cv.drawPath(top, _f(c.withOpacity(0.35)));
        cv.drawPath(bas, _f(c));
        cv.drawPath(top, _l(d, k * 0.05));
        cv.drawPath(bas, _l(d, k * 0.05));
        cv.drawLine(Offset(o.dx - w * 1.2, o.dy - h), Offset(o.dx + w * 1.2, o.dy - h), _l(d, k * 0.08));
        cv.drawLine(Offset(o.dx - w * 1.2, o.dy + h), Offset(o.dx + w * 1.2, o.dy + h), _l(d, k * 0.08));
        break;
    }
  }

  @override
  bool shouldRepaint(_Icone old) => old.p != p || old.type != type;
}

void _fiche(BuildContext ctx, int i, String type) {
  final col = _teintes[type]!;
  final x = _leg.firstWhere((e) => e.$1 == type);
  showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [const Color(0xFF0B1230), _sombre(col)]),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: col, width: 2),
              boxShadow: [BoxShadow(color: col.withOpacity(0.5), blurRadius: 24)]),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Container(
                  width: 96,
                  height: 96,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(shape: BoxShape.circle, color: col.withOpacity(0.2), border: Border.all(color: col, width: 2)),
                  child: CustomPaint(painter: _Icone(type, col, Colors.white70, 0.6))),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${t('CASE', 'TILE')} ${i + 1}', style: const TextStyle(color: Color(0xFF22D3EE), letterSpacing: 3, fontSize: 11, fontWeight: FontWeight.w700)),
                Text(t(_lieux[i % 24].$1, _lieux[i % 24].$2), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                Text(t(x.$2, x.$3).toUpperCase(), style: TextStyle(color: col, letterSpacing: 2, fontWeight: FontWeight.w800)),
              ])),
            ]),
            const SizedBox(height: 14),
            Text(t(x.$4, x.$5), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16)),
          ])));
}
