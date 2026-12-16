import 'dart:math';
import 'package:flutter/material.dart';
import 'langue.dart' show anglais;
import 'main.dart';
import 'sections.dart';

class HomeHD extends StatefulWidget {
  final void Function(int) aller;
  final void Function(Widget) ouvrir;
  const HomeHD(this.aller, this.ouvrir, {super.key});
  @override
  State<HomeHD> createState() => _HomeHDState();
}

class _HomeHDState extends State<HomeHD> with SingleTickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
  @override
  void dispose() {
    a.dispose();
    super.dispose();
  }

  String t(String fr, String en) => anglais.value ? en : fr;

  Widget halo(Color c, double taille) => Container(width: taille, height: taille,
    decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [c.withAlpha(90), c.withAlpha(0)])));

  Widget tuile(String img, String titre, String info, Color c, VoidCallback action) => Presse(action, Container(
    height: 178,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white.withAlpha(225),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: c.withAlpha(90), width: 1.5),
      boxShadow: [BoxShadow(color: c.withAlpha(60), blurRadius: 24, offset: const Offset(0, 12))]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(colors: [c.withAlpha(60), c.withAlpha(15)])),
        child: pic(img, 56)),
      const Spacer(),
      Text(titre, maxLines: 1, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0A1F5C))),
      Text(info, maxLines: 1, style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 12)),
    ]),
  ));

  Widget heros() => Presse(() => widget.aller(1), Container(
    height: 230,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(36),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFF07145C), Color(0xFF0B4DFF), Color(0xFF8B4DFF)]),
      boxShadow: const [BoxShadow(color: Color(0x770B4DFF), blurRadius: 30, offset: Offset(0, 16))]),
    child: Stack(children: [
      Positioned.fill(child: CustomPaint(painter: Orbites(a))),
      Positioned(right: 14, top: 40, child: AnimatedBuilder(animation: a, child: pic('🚀', 120),
        builder: (_, w) => Transform.translate(offset: Offset(0, 10 * sin(a.value * 4 * pi)), child: w))),
      Padding(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t('Bienvenue dans\nton univers', 'Welcome to\nyour universe'),
          style: const TextStyle(color: Colors.white, fontSize: 25, height: 1.2, fontWeight: FontWeight.w900)),
        const Spacer(),
        Container(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
          child: Text(t('▶  Lancer la roue', '▶  Spin the wheel'), style: const TextStyle(color: bleu, fontWeight: FontWeight.w900))),
      ])),
    ]),
  ));

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(valueListenable: anglais, builder: (_, en, __) => Stack(children: [
    Positioned(top: -80, left: -90, child: halo(const Color(0xFF00C2FF), 300)),
    Positioned(top: 260, right: -120, child: halo(const Color(0xFF8B4DFF), 320)),
    Positioned(bottom: -60, left: -40, child: halo(const Color(0xFFFF4FA3), 260)),
    SafeArea(child: ListView(padding: const EdgeInsets.all(18), children: [
      Row(children: [
        Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: ShaderMask(
          shaderCallback: (r) => const LinearGradient(colors: [bleu, violet, Color(0xFFFF4FA3)]).createShader(r),
          child: const Text('✦ FUN-SPACE', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, color: Colors.white))))),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [ButtonSegment(value: false, label: Text('FR')), ButtonSegment(value: true, label: Text('EN'))],
          selected: {en},
          onSelectionChanged: (s) => anglais.value = s.first),
      ]),
      const SizedBox(height: 18),
      heros(),
      const SizedBox(height: 18),
      Row(children: [
        Expanded(child: tuile('💬', 'Questions', t('Réponds', 'Answer'), bleu, () => widget.ouvrir(const Questions()))),
        const SizedBox(width: 14),
        Expanded(child: tuile('🏆', t('Défis', 'Challenges'), '+20 pts', const Color(0xFFFF6B35), () => widget.ouvrir(const Defis()))),
      ]),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: tuile('🎮', t('Jeux', 'Games'), t('À deux', 'Two players'), violet, () => widget.ouvrir(const Morpion()))),
        const SizedBox(width: 14),
        Expanded(child: tuile('👥', t('Communauté', 'Community'), t('Partage', 'Share'), vert, () => widget.aller(3))),
      ]),
    ])),
  ]));
}

class Orbites extends CustomPainter {
  final Animation<double> a;
  Orbites(this.a) : super(repaint: a);
  @override
  void paint(Canvas canvas, Size s) {
    final centre = Offset(s.width - 74, 100);
    for (var i = 1; i <= 3; i++) {
      final r = 40.0 + i * 30, angle = a.value * 2 * pi * (4 - i) + i;
      canvas.drawCircle(centre, r, Paint()..style = PaintingStyle.stroke..color = Colors.white24);
      canvas.drawCircle(centre + Offset(cos(angle), sin(angle)) * r, 3.0 + i, Paint()..color = const Color(0xFF7DF3FF));
    }
  }
  @override
  bool shouldRepaint(Orbites old) => false;
}

class Presse extends StatefulWidget {
  final VoidCallback action;
  final Widget child;
  const Presse(this.action, this.child, {super.key});
  @override
  State<Presse> createState() => _PresseState();
}

class _PresseState extends State<Presse> {
  bool bas = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: (_) => setState(() => bas = true),
    onTapCancel: () => setState(() => bas = false),
    onTapUp: (_) => setState(() => bas = false),
    onTap: widget.action,
    child: AnimatedScale(scale: bas ? .94 : 1, duration: const Duration(milliseconds: 120), child: widget.child));
}
