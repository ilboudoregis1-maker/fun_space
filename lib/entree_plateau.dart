import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'commun.dart';
import 'plateau.dart' show PagePlateau;

/// Écran d'accueil de « Tour de Défis » : créer une salle, rejoindre avec un code, ou jouer en local.
class PageEntreePlateau extends StatefulWidget {
  const PageEntreePlateau({super.key});
  @override
  State<PageEntreePlateau> createState() => _EntreeEtat();
}

const _violet = Color(0xFF7B2FFF);
const _rose = Color(0xFFF0309A);
const _flottants = [Icons.casino_rounded, Icons.star_rounded, Icons.gps_fixed_rounded, Icons.help_rounded, Icons.flag_rounded, Icons.replay_rounded, Icons.bolt_rounded, Icons.toll_rounded, Icons.celebration_rounded, Icons.explore_rounded];

class _EntreeEtat extends State<PageEntreePlateau> with TickerProviderStateMixin {
  late final AnimationController fond = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();
  late final AnimationController pouls = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..repeat(reverse: true);
  late final AnimationController de = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat();
  final code = TextEditingController();

  @override
  void dispose() {
    fond.dispose();
    pouls.dispose();
    de.dispose();
    code.dispose();
    super.dispose();
  }

  String nouveauCode() {
    const lettres = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random.secure();
    return List.generate(5, (_) => lettres[r.nextInt(lettres.length)]).join();
  }

  String get codeSaisi => code.text.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

  void rejoindre() {
    final c = codeSaisi;
    if (c.length != 5) {
      message(t('Le code fait 5 caractères', 'The code has 5 characters'));
      return;
    }
    aller(context, PagePlateau(code: c));
  }

  Widget bulles() => Positioned.fill(
      child: IgnorePointer(
          child: LayoutBuilder(
              builder: (_, bc) => AnimatedBuilder(
                  animation: fond,
                  builder: (_, __) => Stack(children: [
                        for (var i = 0; i < _flottants.length; i++)
                          Positioned(
                              left: ((i * 0.37) % 1.0) * (bc.maxWidth - 40) + sin(fond.value * 2 * pi * (1 + i % 2) + i) * 14,
                              top: bc.maxHeight * (1 - ((i * 0.11 + fond.value * (1 + i % 2)) % 1.0)) - 30,
                              child: Opacity(opacity: 0.22, child: Transform.rotate(angle: sin(fond.value * 2 * pi + i) * 0.5, child: Icon(_flottants[i], color: _violet, size: 24.0 + (i % 3) * 9))))
                      ])))));

  Widget heros(double h) => Apparait(
      Container(
          height: h,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: _violet.withOpacity(0.28), blurRadius: 24, offset: const Offset(0, 10))]),
          child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Stack(fit: StackFit.expand, children: [
                AnimatedBuilder(
                    animation: fond,
                    builder: (_, child) => Transform.scale(scale: 1.08 + 0.05 * sin(fond.value * 2 * pi), child: child),
                    child: Image.asset('assets/jeu/plateau.webp', fit: BoxFit.cover)),
                DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withOpacity(0.05), _violet.withOpacity(0.75)]))),
                Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      Expanded(
                          child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.4, end: 1),
                            duration: const Duration(milliseconds: 900),
                            curve: Curves.elasticOut,
                            builder: (_, v, w) => Transform.scale(scale: v, alignment: Alignment.bottomLeft, child: w),
                            child: const FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text('TOUR DE DÉFIS', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 2, shadows: [Shadow(color: Colors.black54, blurRadius: 10)])))),
                        const SizedBox(height: 4),
                        Text(t('Défis, questions et pièges entre amis, en famille ou à deux', 'Dares, questions and traps with friends, family or your partner'), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 13, shadows: [Shadow(color: Colors.black54, blurRadius: 6)])),
                      ])),
                      AnimatedBuilder(
                          animation: de,
                          builder: (_, __) {
                            final v = de.value;
                            final saut = (sin(v * pi * 2 * 2).abs()) * 14;
                            return Transform.translate(offset: Offset(0, -saut), child: Transform.rotate(angle: v * 2 * pi, child: const Text('🎲', style: TextStyle(fontSize: 56))));
                          }),
                    ])),
              ]))));

  Widget actionPrincipale() => Apparait(
      Presse(
          onTap: () => aller(context, PagePlateau(code: nouveauCode())),
          child: AnimatedBuilder(
              animation: pouls,
              builder: (_, child) {
                final p = Curves.easeInOut.transform(pouls.value);
                return Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [_rose, _violet]),
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [BoxShadow(color: _rose.withOpacity(0.25 + 0.25 * p), blurRadius: 14 + 14 * p, offset: const Offset(0, 8))]),
                    child: child);
              },
              child: Row(children: [
                Container(width: 54, height: 54, decoration: BoxDecoration(color: Colors.white.withOpacity(0.22), shape: BoxShape.circle), child: const Icon(Icons.add_rounded, color: Colors.white, size: 34)),
                const SizedBox(width: 14),
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t('Créer une salle', 'Create a room'), style: st(20)),
                  Text(t('Reçois un code et invite tes amis', 'Get a code and invite your friends'), style: const TextStyle(color: Colors.white70, fontSize: 13)),
                ])),
                const Icon(Icons.arrow_forward_rounded, color: Colors.white),
              ]))),
      delai: 120);

  Widget rejoindreCarte() => Apparait(
      Container(
          padding: const EdgeInsets.all(16),
          decoration: verre(_violet),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              const Icon(Icons.login_rounded, color: _violet),
              const SizedBox(width: 8),
              Text(t('Rejoindre une salle', 'Join a room'), style: st(17, clair)),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                  child: TextField(
                      controller: code,
                      maxLength: 5,
                      textAlign: TextAlign.center,
                      textCapitalization: TextCapitalization.characters,
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')), TextInputFormatter.withFunction((o, n) => n.copyWith(text: n.text.toUpperCase()))],
                      style: TextStyle(color: clair, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 10),
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => rejoindre(),
                      decoration: InputDecoration(counterText: '', hintText: '• • • • •', hintStyle: TextStyle(color: doux.withOpacity(0.5), letterSpacing: 6), contentPadding: const EdgeInsets.symmetric(vertical: 12)))),
              const SizedBox(width: 10),
              AnimatedScale(
                  scale: codeSaisi.length == 5 ? 1.0 : 0.9,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutBack,
                  child: FilledButton(onPressed: codeSaisi.length == 5 ? rejoindre : null, child: const Icon(Icons.arrow_forward_rounded))),
            ]),
          ])),
      delai: 240);

  Widget localCarte() => Apparait(
      Presse(
          onTap: () => aller(context, PagePlateau(locaux: <String>[])),
          child: Container(
              padding: const EdgeInsets.all(16),
              decoration: verre(const Color(0xFF14B86A)),
              child: Row(children: [
                const Flotte(Icon(Icons.phone_android_rounded, color: Color(0xFF14B86A), size: 40)),
                const SizedBox(width: 14),
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t('Jouer en local', 'Play locally'), style: st(17, clair)),
                  Text(t('Un seul téléphone, on se le passe', 'One phone, passed around'), style: TextStyle(color: doux, fontSize: 13)),
                ])),
                Icon(Icons.arrow_forward_rounded, color: doux),
              ]))),
      delai: 360);

  Widget pastilles() => Apparait(
      Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
        for (final p in [(Icons.celebration_rounded, t('Amis', 'Friends')), (Icons.family_restroom_rounded, t('Famille', 'Family')), (Icons.favorite_rounded, t('Couple', 'Couple')), (Icons.groups_rounded, t('2 à 5 joueurs', '2 to 5 players'))])
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: _violet.withOpacity(0.2))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(p.$1, size: 16, color: _violet), const SizedBox(width: 6), Text(p.$2, style: TextStyle(color: clair, fontWeight: FontWeight.w700, fontSize: 13))])),
      ]),
      delai: 480);

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    return Scaffold(
        appBar: AppBar(title: Text(t('Jouer à plusieurs', 'Play together')), backgroundColor: Colors.transparent),
        extendBodyBehindAppBar: false,
        body: DecoratedBox(
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [fond_(), Color.lerp(fond_(), _violet, sombre.value ? 0.2 : 0.09)!])),
            child: Stack(children: [
              bulles(),
              SafeArea(
                  child: Center(
                      child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
                            heros((h * 0.24).clamp(130.0, 210.0).toDouble()),
                            const SizedBox(height: 16),
                            actionPrincipale(),
                            const SizedBox(height: 12),
                            rejoindreCarte(),
                            const SizedBox(height: 12),
                            localCarte(),
                            const SizedBox(height: 16),
                            pastilles(),
                          ])))),
            ])));
  }
}

Color fond_() => fond;
