import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import 'commun.dart';
import 'compte.dart';

const _themes = <(String, List<Color>)>[
  ('Néon', [Color(0xFF7B2FFF), Color(0xFFF0309A), Color(0xFFFF8A1F)]),
  ('Océan', [Color(0xFF0E9FB5), Color(0xFF3B82F6), Color(0xFF4C1D95)]),
  ('Forêt', [Color(0xFF14B86A), Color(0xFF0E9FB5), Color(0xFF064E3B)]),
  ('Nuit', [Color(0xFF0B1230), Color(0xFF2E1065), Color(0xFF9D5CFF)]),
  ('Soleil', [Color(0xFFF5B301), Color(0xFFFF7A18), Color(0xFFE5484D)]),
  ('Bonbon', [Color(0xFFFF8FB8), Color(0xFFB28DFF), Color(0xFF6EC6FF)]),
];
const _stickers = [Icons.whatshot_rounded, Icons.favorite_rounded, Icons.auto_awesome_rounded, Icons.sentiment_very_satisfied_rounded, Icons.celebration_rounded, Icons.visibility_rounded, Icons.volume_off_rounded, Icons.bolt_rounded];
const _spots = <(double, double, double)>[(22, 96, -0.25), (270, 120, 0.3), (24, 470, 0.2), (268, 488, -0.3), (150, 60, 0.1), (292, 300, 0.4), (8, 290, -0.4), (160, 520, -0.1)];

Future<void> ouvrirCarte(BuildContext context, {required String texte, String? reponse, String? lien}) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _Feuille(texte: texte, reponse: reponse, lien: lien));

class _Deco extends CustomPainter {
  final int theme;
  const _Deco(this.theme);
  @override
  void paint(Canvas cv, Size sz) {
    final r = Random(theme * 31 + 7);
    for (var q = 0; q < 6; q++) {
      cv.drawCircle(Offset(r.nextDouble() * sz.width, r.nextDouble() * sz.height), 40 + r.nextDouble() * 90, Paint()..color = Colors.white.withOpacity(0.06 + r.nextDouble() * 0.08));
    }
    for (var q = 0; q < 18; q++) {
      final o = Offset(r.nextDouble() * sz.width, r.nextDouble() * sz.height);
      final s = 4 + r.nextDouble() * 9;
      final p = Path()
        ..moveTo(o.dx, o.dy - s)
        ..quadraticBezierTo(o.dx, o.dy, o.dx + s, o.dy)
        ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy + s)
        ..quadraticBezierTo(o.dx, o.dy, o.dx - s, o.dy)
        ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy - s)
        ..close();
      cv.drawPath(p, Paint()..color = Colors.white.withOpacity(0.45 + r.nextDouble() * 0.45));
    }
    final w = Path()..moveTo(0, sz.height * 0.88);
    for (var x = 0.0; x <= sz.width; x += 8) {
      w.lineTo(x, sz.height * 0.88 + sin(x / 38 + theme) * 10);
    }
    w
      ..lineTo(sz.width, sz.height)
      ..lineTo(0, sz.height)
      ..close();
    cv.drawPath(w, Paint()..color = Colors.white.withOpacity(0.12));
  }

  @override
  bool shouldRepaint(_Deco o) => o.theme != theme;
}

class _CarteVue extends StatelessWidget {
  final int theme;
  final String texte;
  final String? reponse;
  final bool lien;
  final Set<int> stickers;
  const _CarteVue({required this.theme, required this.texte, required this.reponse, required this.lien, required this.stickers});

  @override
  Widget build(BuildContext context) {
    const encre = Color(0xFF1B1430);
    final avecRep = reponse != null;
    return SizedBox(
        width: 340,
        height: 600,
        child: Container(
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: _themes[theme].$2)),
            child: Stack(children: [
              Positioned.fill(child: CustomPaint(painter: _Deco(theme))),
              Padding(
                  padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
                  child: Column(children: [
                    Row(children: [
                      Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                          child: const Text('FUN-SPACE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 3, fontSize: 12))),
                      const Spacer(),
                      const Icon(Icons.visibility_off_rounded, color: Colors.white, size: 26),
                    ]),
                    const Spacer(),
                    Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 24, offset: Offset(0, 10))]),
                        child: Column(children: [
                          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            avatar(pseudo.value, 18),
                            const SizedBox(width: 8),
                            Flexible(child: Text('@${pseudo.value}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: encre, fontWeight: FontWeight.w800))),
                          ]),
                          const SizedBox(height: 4),
                          Text(avecRep ? 'QUESTION' : t('envoie-moi des messages anonymes', 'send me anonymous messages'), textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF9C95B5), fontSize: 12, letterSpacing: 1)),
                          const Divider(height: 22),
                          Text(texte, textAlign: TextAlign.center, maxLines: avecRep ? 4 : 6, overflow: TextOverflow.ellipsis, style: TextStyle(color: encre, fontSize: avecRep ? 16 : (texte.length > 90 ? 18 : 24), fontWeight: FontWeight.w900, height: 1.2)),
                        ])),
                    const SizedBox(height: 16),
                    if (avecRep)
                      Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(color: Colors.black.withOpacity(0.35), borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.white30, width: 1.5)),
                          child: Column(children: [
                            Text(t('RÉPONSE ANONYME', 'ANONYMOUS REPLY'), style: const TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 8),
                            Text(reponse!, textAlign: TextAlign.center, maxLines: 7, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, height: 1.25)),
                          ]))
                    else
                      Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.white54)),
                          child: Text(t('Réponds-moi en anonyme', 'Reply anonymously'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15))),
                    const Spacer(),
                    Text(lien ? t('Le lien est dans le message', 'The link is in the message') : 'FUN-SPACE', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700, letterSpacing: 2, fontSize: 11)),
                  ])),
              for (final k in stickers) Positioned(left: _spots[k].$1, top: _spots[k].$2, child: Transform.rotate(angle: _spots[k].$3, child: Icon(_stickers[k], size: 44, color: Colors.white))),
            ])));
  }
}

class _Feuille extends StatefulWidget {
  final String texte;
  final String? reponse, lien;
  const _Feuille({required this.texte, this.reponse, this.lien});
  @override
  State<_Feuille> createState() => _FeuilleE();
}

class _FeuilleE extends State<_Feuille> {
  int theme = 0;
  final Set<int> stickers = {};
  final cle = GlobalKey();
  bool occupe = false;

  Future<void> partager() async {
    setState(() => occupe = true);
    try {
      final b = cle.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await b.toImage(pixelRatio: 3.2);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      final f = File('${Directory.systemTemp.path}/funspace_${DateTime.now().millisecondsSinceEpoch}.png');
      await f.writeAsBytes(data!.buffer.asUint8List());
      final msg = widget.lien == null ? 'FUN-SPACE' : '${t('Réponds-moi anonymement', 'Answer me anonymously')}\n${widget.lien}';
      await SharePlus.instance.share(ShareParams(files: [XFile(f.path, mimeType: 'image/png')], text: msg));
    } catch (e) {
      message(t('Partage impossible : $e', 'Could not share: $e'));
    }
    if (mounted) setState(() => occupe = false);
  }

  @override
  Widget build(BuildContext context) => Container(
      decoration: const BoxDecoration(color: Color(0xFF120A33), borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 44, height: 5, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(3))),
        const SizedBox(height: 12),
        ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.52),
            child: FittedBox(child: RepaintBoundary(key: cle, child: _CarteVue(theme: theme, texte: widget.texte, reponse: widget.reponse, lien: widget.lien != null, stickers: stickers)))),
        const SizedBox(height: 14),
        Align(alignment: Alignment.centerLeft, child: Text(t('Fond', 'Background'), style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700))),
        const SizedBox(height: 8),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (var k = 0; k < _themes.length; k++)
            GestureDetector(
                onTap: () => setState(() => theme = k),
                child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: _themes[k].$2), border: Border.all(color: k == theme ? Colors.white : Colors.transparent, width: 3)))),
        ]),
        const SizedBox(height: 12),
        Align(alignment: Alignment.centerLeft, child: Text(t('Autocollants', 'Stickers'), style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700))),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (var k = 0; k < _stickers.length; k++)
            GestureDetector(
                onTap: () => setState(() => stickers.contains(k) ? stickers.remove(k) : stickers.add(k)),
                child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: stickers.contains(k) ? Colors.white30 : Colors.white10, borderRadius: BorderRadius.circular(14)),
                    child: Icon(_stickers[k], size: 24, color: Colors.white))),
        ]),
        const SizedBox(height: 16),
        SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
                style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
                onPressed: occupe ? null : partager,
                icon: const Icon(Icons.ios_share_rounded),
                label: Text(t('Partager la carte', 'Share the card'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)))),
      ])));
}
