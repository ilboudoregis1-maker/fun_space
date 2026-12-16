import 'package:flutter/material.dart';
import 'commun.dart';

class Barre extends StatelessWidget {
  final int i;
  final ValueChanged<int> aller;
  final VoidCallback creer;
  const Barre(this.i, this.aller, this.creer, {super.key});

  Widget item(int k, IconData ic, String nom) => Expanded(
      child: Presse(
          onTap: () => aller(k),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutBack,
                width: i == k ? 54 : 34,
                height: 32,
                decoration: BoxDecoration(
                    gradient: LinearGradient(colors: i == k ? [bleu, violet] : [Colors.white, Colors.white]),
                    borderRadius: BorderRadius.circular(16)),
                child: Icon(ic, size: 22, color: i == k ? Colors.white : const Color(0xFF8A94B8))),
            const SizedBox(height: 3),
            Text(nom, maxLines: 1, style: st(10, i == k ? bleu : const Color(0xFF8A94B8))),
          ])));

  @override
  Widget build(BuildContext context) => SafeArea(
      child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: SizedBox(
              height: 94,
              child: Stack(alignment: Alignment.topCenter, children: [
                Positioned(
                    left: 0, right: 0, bottom: 0, height: 72,
                    child: Container(
                        decoration: blanc().copyWith(borderRadius: BorderRadius.circular(36)),
                        child: Row(children: [
                          item(0, Icons.home_rounded, t('Accueil', 'Home')),
                          item(1, Icons.sports_esports_rounded, t('Jouer', 'Play')),
                          const SizedBox(width: 70),
                          item(3, Icons.groups_rounded, t('Groupe', 'Social')),
                          item(4, Icons.person_rounded, t('Profil', 'Profile')),
                        ]))),
                Presse(
                    onTap: creer,
                    child: Container(
                        width: 66, height: 66,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(colors: [Color(0xFF22D3EE), bleu, violet]),
                            border: Border.all(color: Colors.white, width: 4),
                            boxShadow: [BoxShadow(color: bleu.withOpacity(0.55), blurRadius: 22, offset: const Offset(0, 8))]),
                        child: const Icon(Icons.add_rounded, color: Colors.white, size: 36))),
              ]))));
}
