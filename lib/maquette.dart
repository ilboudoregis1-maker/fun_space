import 'package:flutter/material.dart';
import 'effets.dart';

const _nuit = Color(0xFF12105E), _violet = Color(0xFF4B1FE0);

class MaquetteAn extends StatelessWidget {
  const MaquetteAn({super.key, required this.nom, required this.fr, required this.duos, required this.salut, required this.jouer, required this.membres});
  final String nom, salut;
  final bool fr;
  final Widget duos, jouer;
  final VoidCallback membres;

  Widget _texte(String s, double taille, [Color c = Colors.white, FontWeight g = FontWeight.w800]) =>
      Text(s, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: taille, color: c, fontWeight: g, height: 1.2));

  Widget _carte(List<Color> couleurs, Widget enfant) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: couleurs),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white54, width: 1.5),
          boxShadow: const [BoxShadow(color: Color(0x553B25B8), blurRadius: 18, offset: Offset(0, 8))]),
      child: enfant);

  // La carte visible, avec l'ancien widget invisible par-dessus pour garder son action.
  Widget _avecAction(Widget visible, Widget action) => Stack(children: [
        visible,
        Positioned.fill(child: Opacity(opacity: 0, child: FittedBox(fit: BoxFit.fill, child: SizedBox(width: 360, child: action)))),
      ]);

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ClipRRect(borderRadius: BorderRadius.circular(24), child: Image.asset('assets/jeu/an_accueil.webp', fit: BoxFit.fitWidth)),
        const SizedBox(height: 6),
        _avecAction(
            _carte(const [Color(0xFFFF8A1F), Color(0xFFF0148C)], Row(children: [
              const Text('🤝', style: TextStyle(fontSize: 38)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _texte(fr ? 'MEILLEURS AMIS' : 'BEST FRIENDS', 12, Colors.white70),
                _texte(fr ? 'Classement des duos →' : 'Top duos →', 19),
                _texte(fr ? 'Qui sera au sommet ?' : 'Who will be on top?', 13, Colors.white, FontWeight.w500),
              ])),
              const Text('🏆', style: TextStyle(fontSize: 46)),
            ])),
            duos),
        const SizedBox(height: 14),
        _carte(const [Color(0xFF1226B8), Color(0xFF2A55F0)], Column(children: [
          Row(children: [
            Stack(clipBehavior: Clip.none, children: [
              Container(
                  width: 68,
                  height: 68,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3), gradient: const LinearGradient(colors: [Color(0xFF7B2FFF), Color(0xFFF0309A)])),
                  child: _texte(nom.isEmpty ? '?' : nom.characters.first.toUpperCase(), 30)),
              const Positioned(left: -6, top: -18, child: Text('👑', style: TextStyle(fontSize: 28))),
            ]),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _texte(fr ? 'Bienvenue,' : 'Welcome,', 15, Colors.white, FontWeight.w500),
              _texte(nom.isEmpty ? 'FUN-SPACE' : nom, 27),
            ])),
            const Text('🚀', style: TextStyle(fontSize: 36)),
          ]),
          const Divider(color: Colors.white30, height: 22),
          Row(children: [
            const SizedBox(width: 30),
            Expanded(child: Text('$salut 💛', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 17, fontStyle: FontStyle.italic, fontWeight: FontWeight.w600))),
            ValueListenableBuilder<bool>(
                valueListenable: sonActif,
                builder: (_, on, __) => GestureDetector(onTap: basculerSon, child: SizedBox(width: 30, height: 30, child: Icon(on ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: Colors.white, size: 22)))),
          ]),
        ])),
        const SizedBox(height: 14),
        _avecAction(
            _carte(const [Colors.white, Color(0xFFF1EEFF)], Row(children: [
              const Icon(Icons.groups_rounded, color: _violet, size: 46),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _texte(fr ? 'Jouer à plusieurs' : 'Play together', 19, _nuit),
                _texte(fr ? 'En local ou en ligne' : 'Local or online', 14, _violet, FontWeight.w500),
              ])),
              const CircleAvatar(radius: 24, backgroundColor: Color(0xFFD9D2FF), child: Icon(Icons.play_arrow_rounded, color: _violet, size: 30)),
            ])),
            jouer),
        Padding(padding: const EdgeInsets.fromLTRB(4, 18, 4, 10), child: _texte(fr ? '▍Pour toi 📣' : '▍For you 📣', 19, _nuit)),
        GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: membres,
            child: _carte(const [Colors.white, Color(0xFFF1EEFF)], Row(children: [
              const CircleAvatar(radius: 24, backgroundColor: Color(0xFFDDE3FF), child: Icon(Icons.groups_rounded, color: _violet)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _texte(fr ? 'Membres' : 'Members', 17, _nuit),
                _texte(fr ? 'Trouve et écris aux gens' : 'Find and message people', 13, _violet, FontWeight.w500),
              ])),
              const Icon(Icons.chevron_right_rounded, color: _nuit),
            ]))),
        const SizedBox(height: 14),
      ]);
}
