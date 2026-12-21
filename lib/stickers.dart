import 'dart:math';
import 'package:flutter/material.dart';

/// Un sticker voyage comme un message texte : [stk:n]
int? stickerDe(String t) {
  final m = RegExp(r'^\[stk:(\d+)\]$').firstMatch(t);
  final i = m == null ? null : int.parse(m.group(1)!);
  return i != null && i < _noms.length ? i : null;
}

String apercu(String t) {
  final i = stickerDe(t);
  return i == null ? t : 'Sticker : ${_noms[i]}';
}

const _noms = [
  'Salut', 'Bonjour', 'Au revoir', 'Bonne nuit',
  'Joie', 'Triste', 'Surpris', 'Fâché',
  'Je t’aime', 'Bisou', 'Merci', 'Timide',
  'Bravo', 'Fête', 'Trop drôle', 'Courage',
];

class MascotteSticker extends StatefulWidget {
  final int n;
  final double taille;
  const MascotteSticker(this.n, {super.key, this.taille = 130});
  @override
  State<MascotteSticker> createState() => _MascotteState();
}

class _MascotteState extends State<MascotteSticker> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();
  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
      label: _noms[widget.n],
      child: RepaintBoundary(child: CustomPaint(size: Size.square(widget.taille), painter: _Mascotte(widget.n, _a))));
}

class _Mascotte extends CustomPainter {
  final int n;
  final Animation<double> a;
  _Mascotte(this.n, this.a) : super(repaint: a);

  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 100);
    final t = a.value * 2 * pi;
    final section = n ~/ 4;
    final habit = const [Color(0xFF7B2FFF), Color(0xFFFF8A00), Color(0xFFF0309A), Color(0xFF00A88F)][section];
    const peau = Color(0xFFB9774A), noir = Color(0xFF24150F);
    Paint p(Color col) => Paint()..color = col;
    Paint trait(Color col, double w) => Paint()
      ..color = col
      ..strokeWidth = w
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final saut = (n == 4 || n == 12 || n == 13) ? -sin(t).abs() * 6 : sin(t) * 1.5;
    c.drawOval(const Rect.fromLTWH(28, 93, 44, 5), p(Colors.black26));
    c.translate(0, saut);
    c.drawLine(const Offset(42, 80), const Offset(40, 93), trait(const Color(0xFF2B2D5B), 8));
    c.drawLine(const Offset(58, 80), const Offset(60, 93), trait(const Color(0xFF2B2D5B), 8));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(33, 56, 34, 28), const Radius.circular(13)), p(habit));

    // bras
    var g = const Offset(22, 76), d = const Offset(78, 76);
    if (n <= 2) d = Offset(83 + sin(t * 2) * 6, 40);
    if (n == 4 || n == 12 || n == 13) {
      g = Offset(17, 40 + sin(t * 2) * 5);
      d = Offset(83, 40 + sin(t * 2) * 5);
    }
    if (n == 8 || n == 10 || n == 11) {
      g = const Offset(45, 68);
      d = const Offset(55, 68);
    }
    if (n == 15) d = Offset(80, 46 - sin(t * 2).abs() * 8);
    for (final b in [(const Offset(36, 63), g), (const Offset(64, 63), d)]) {
      c.drawLine(b.$1, b.$2, trait(habit, 7));
      c.drawCircle(b.$2, 5, p(peau));
    }

    // tête
    c.save();
    c.translate(50, 36);
    c.rotate(n == 3 ? 0.2 : sin(t) * 0.07);
    c.drawCircle(const Offset(0, -3), 26, p(noir));
    c.drawCircle(const Offset(0, 1), 23, p(peau));
    final ferme = n == 3 || n == 4 || n == 9 || n == 14 || (a.value > 0.9);
    for (final x in [-9.0, 9.0]) {
      if (ferme) {
        c.drawArc(Rect.fromCircle(center: Offset(x, -1), radius: 4), pi, pi, false, trait(noir, 2.2));
      } else {
        c.drawCircle(Offset(x, -2), n == 6 ? 5 : 3.6, p(noir));
        c.drawCircle(Offset(x + 1.2, -3.4), 1.2, p(Colors.white));
      }
      if (n == 7) c.drawLine(Offset(x * 1.5, -11), Offset(x * 0.4, -7), trait(noir, 2.5));
      if (n == 8 || n == 9 || n == 11) c.drawCircle(Offset(x * 1.6, 7), 3.5, p(const Color(0x88FF4D6D)));
    }
    if (n == 5 || n == 7) {
      c.drawArc(const Rect.fromLTWH(-7, 10, 14, 10), pi, pi, false, trait(noir, 2.4));
    } else if (n == 6 || n == 9) {
      c.drawCircle(const Offset(0, 12), n == 6 ? 5 : 3, p(const Color(0xFF6B1F2A)));
    } else if (n == 0 || n == 4 || n >= 12) {
      c.drawArc(const Rect.fromLTWH(-10, 1, 20, 17), 0, pi, true, p(const Color(0xFF6B1F2A)));
    } else {
      c.drawArc(const Rect.fromLTWH(-8, 3, 16, 11), 0.2, pi - 0.4, false, trait(noir, 2.4));
    }
    if (n == 5) c.drawCircle(Offset(-10, 5 + a.value * 14), 3, p(const Color(0xFF3BB8FF)));
    c.restore();

    // effets autour
    void icone(IconData i, Offset o, double taille, Color col) {
      final tp = TextPainter(
          textDirection: TextDirection.ltr,
          text: TextSpan(text: String.fromCharCode(i.codePoint), style: TextStyle(fontFamily: i.fontFamily, package: i.fontPackage, fontSize: taille, color: col)))
        ..layout();
      tp.paint(c, o - Offset(tp.width / 2, tp.height / 2));
    }

    final monte = a.value * 16;
    if (n == 1) icone(Icons.wb_sunny_rounded, const Offset(86, 14), 18 + sin(t) * 3, const Color(0xFFFFB300));
    if (n == 3) icone(Icons.bedtime_rounded, Offset(84, 24 - monte), 16, const Color(0xFF6D7CFF));
    if (n == 6) icone(Icons.priority_high_rounded, const Offset(84, 16), 22, const Color(0xFFFF8A00));
    if (n == 7) icone(Icons.local_fire_department_rounded, const Offset(83, 16), 18 + sin(t * 3) * 3, Colors.deepOrange);
    if (n >= 8 && n <= 10) {
      icone(Icons.favorite_rounded, Offset(16, 30 - monte), 15, const Color(0xFFFF2D6B));
      icone(Icons.favorite_rounded, Offset(86, 42 - monte), 11, const Color(0xFFFF2D6B));
    }
    if (n == 12 || n == 13) {
      for (var i = 0; i < 8; i++) {
        final x = 8.0 + i * 12, y = (a.value * 70 + i * 23) % 70;
        c.drawCircle(Offset(x, y), 2.4, p(Colors.primaries[i * 2]));
      }
    }
    if (n == 15) icone(Icons.bolt_rounded, Offset(14, 30 + sin(t * 2) * 3), 22, const Color(0xFFFFB300));
  }

  @override
  bool shouldRepaint(_Mascotte o) => o.n != n;
}

/// Rangée d'icônes : chaque section ouvre ses stickers.
class BarreStickers extends StatelessWidget {
  final void Function(String) envoyer;
  const BarreStickers(this.envoyer, {super.key});

  static const _sections = [
    (Icons.waving_hand_rounded, 'Salutations'),
    (Icons.sentiment_satisfied_alt_rounded, 'Émotions'),
    (Icons.favorite_rounded, 'Amour'),
    (Icons.celebration_rounded, 'Fête'),
  ];

  void _ouvrir(BuildContext context, int k) {
    showModalBottomSheet(
        context: context,
        showDragHandle: true,
        builder: (d) => SafeArea(
            child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(_sections[k].$2, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
                    for (var i = k * 4; i < k * 4 + 4; i++)
                      InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            Navigator.pop(d);
                            envoyer('[stk:$i]');
                          },
                          child: SizedBox(width: 130, child: Column(children: [MascotteSticker(i, taille: 110), Text(_noms[i])]))),
                  ]),
                ]))));
  }

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        for (var k = 0; k < 4; k++)
          IconButton.filledTonal(tooltip: _sections[k].$2, icon: Icon(_sections[k].$1), onPressed: () => _ouvrir(context, k)),
      ]));
}

/// Balayage : vers la droite = répondre, vers la gauche = actions.
class Balayage extends StatefulWidget {
  final Widget child;
  final VoidCallback droite, gauche;
  const Balayage({super.key, required this.child, required this.droite, required this.gauche});
  @override
  State<Balayage> createState() => _BalayageState();
}

class _BalayageState extends State<Balayage> {
  double _x = 0;
  @override
  Widget build(BuildContext context) => GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragUpdate: (e) => setState(() => _x = (_x + e.delta.dx).clamp(-80.0, 80.0).toDouble()),
      onHorizontalDragEnd: (_) {
        final x = _x;
        setState(() => _x = 0);
        if (x > 50) widget.droite();
        if (x < -50) widget.gauche();
      },
      onHorizontalDragCancel: () => setState(() => _x = 0),
      child: Stack(alignment: Alignment.center, children: [
        if (_x.abs() > 12)
          Positioned(
              left: _x > 0 ? 6 : null,
              right: _x < 0 ? 6 : null,
              child: Icon(_x > 0 ? Icons.reply_rounded : Icons.edit_rounded, color: const Color(0xFF7B2FFF))),
        Transform.translate(offset: Offset(_x, 0), child: widget.child),
      ]));
}
