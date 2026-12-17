import 'package:flutter/material.dart';
import 'commun.dart';

class Barre extends StatelessWidget {
  final int i;
  final ValueChanged<int> aller;
  final VoidCallback creer;
  const Barre(this.i, this.aller, this.creer, {super.key});

  Widget item(int k, IconData ic, String nom) {
    final choisi = i == k;
    return Expanded(
        child: Presse(
            onTap: () => aller(k),
            child: Container(
                color: Colors.transparent,
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutBack,
                      width: choisi ? 52 : 34,
                      height: 32,
                      decoration: BoxDecoration(color: choisi ? accent.withOpacity(0.18) : Colors.transparent, borderRadius: BorderRadius.circular(16)),
                      child: Icon(ic, size: choisi ? 25 : 23, color: choisi ? accent : doux)),
                  const SizedBox(height: 3),
                  Text(nom, maxLines: 1, style: st(10, choisi ? clair : doux)),
                ]))));
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
      color: fond,
      child: SafeArea(
          top: false,
          child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: SizedBox(
                  height: 90,
                  child: Stack(alignment: Alignment.topCenter, children: [
                    Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 70,
                        child: Container(
                            decoration: verre().copyWith(borderRadius: BorderRadius.circular(35)),
                            child: Row(children: [
                              item(0, Icons.home_rounded, t('Accueil', 'Home')),
                              item(1, Icons.sports_esports_rounded, t('Jeux', 'Games')),
                              const SizedBox(width: 74),
                              item(3, Icons.groups_rounded, t('Social', 'Social')),
                              item(4, Icons.person_rounded, t('Profil', 'Profile')),
                            ]))),
                    Presse(
                        onTap: creer,
                        child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: marque),
                                border: Border.all(color: fond, width: 4),
                                boxShadow: [BoxShadow(color: rose.withOpacity(0.55), blurRadius: 22, offset: const Offset(0, 8))]),
                            child: const Icon(Icons.add_rounded, color: Colors.white, size: 34))),
                  ])))));
}
