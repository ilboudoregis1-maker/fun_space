import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'langue.dart';
import 'theme.dart';
import 'widgets.dart';
import 'donnees.dart';

class PageFil extends StatefulWidget {
  final void Function(int) aller;
  const PageFil({super.key, required this.aller});
  @override
  State<PageFil> createState() => _PageFilState();
}

class _PageFilState extends State<PageFil> {
  final _r = math.Random();
  int cat = 0;
  int idx = 0;
  static const _couleurs = [Neon.violet, Neon.rose, Neon.cyan, Neon.jaune];

  Widget _chip(int i) {
    final actif = i == cat;
    return GestureDetector(
      onTap: () => setState(() {
        cat = i;
        idx = 0;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: actif ? _couleurs[i] : Neon.carte,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _couleurs[i].withOpacity(0.6)),
        ),
        child: Text(t(catsFr[i], catsEn[i]),
            style: TextStyle(
                color: actif ? Colors.black : Neon.texte,
                fontWeight: FontWeight.w800)),
      ),
    );
  }

  Widget _rapide(IconData ic, String label, int page, Color c) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Carte(
          lueur: c,
          onTap: () => widget.aller(page),
          pad: const EdgeInsets.symmetric(vertical: 18),
          child: Column(children: [
            Icon(ic, color: c, size: 30),
            const SizedBox(height: 8),
            Text(label,
                style: const TextStyle(
                    color: Neon.texte,
                    fontWeight: FontWeight.w700,
                    fontSize: 13)),
          ]),
        ),
      ),
    );
  }

  Widget _carteIdee(List<List<String>> liste, Color couleur) {
    final courante = liste[idx % liste.length];
    return Carte(
      lueur: couleur,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.auto_awesome_rounded, color: couleur, size: 20),
          const SizedBox(width: 8),
          Text(t('Idée du moment', 'Idea of the moment'),
              style: TextStyle(color: couleur, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 14),
        Text(tr(courante),
            style: const TextStyle(
                color: Neon.texte,
                fontSize: 21,
                fontWeight: FontWeight.w800,
                height: 1.3)),
        const SizedBox(height: 18),
        BoutonNeon(
          label: t('Une autre idée', 'Another idea'),
          icone: Icons.shuffle_rounded,
          couleur: couleur,
          onTap: () => setState(() =>
              idx = (idx + 1 + _r.nextInt(liste.length - 1)) % liste.length),
        ),
      ]),
    );
  }

  Widget _ligne(List<String> texte, int i, Color couleur) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Carte(
        lueur: couleur,
        onTap: () => setState(() => idx = i),
        pad: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: couleur.withOpacity(0.2), shape: BoxShape.circle),
            child: Text('${i + 1}',
                style: TextStyle(color: couleur, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(tr(texte),
                style: const TextStyle(
                    color: Neon.texte, fontSize: 14, height: 1.3)),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Ecoute((c) {
      final liste = idees[cat];
      final couleur = _couleurs[cat];
      return SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          children: [
            ValueListenableBuilder<String>(
              valueListenable: Donnees.pseudo,
              builder: (c2, p, _) => Text(t('Salut $p 👋', 'Hi $p 👋'),
                  style: const TextStyle(color: Neon.doux, fontSize: 15)),
            ),
            ShaderMask(
              shaderCallback: (r) => Neon.degrade.createShader(r),
              child: const Text('FUN-SPACE',
                  style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1.5)),
            ),
            const SizedBox(height: 18),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (var i = 0; i < catsFr.length; i++) _chip(i),
              ]),
            ),
            const SizedBox(height: 16),
            _carteIdee(liste, couleur),
            const SizedBox(height: 18),
            Row(children: [
              _rapide(Icons.question_answer_rounded, t('Questions', 'Questions'), 1, Neon.rose),
              _rapide(Icons.sports_esports_rounded, t('Jeux', 'Games'), 2, Neon.cyan),
              _rapide(Icons.person_rounded, t('Profil', 'Profile'), 3, Neon.vert),
            ]),
            const SizedBox(height: 22),
            Text(t('Toutes les idées', 'All ideas'),
                style: const TextStyle(
                    color: Neon.texte, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            for (var i = 0; i < liste.length; i++) _ligne(liste[i], i, couleur),
          ],
        ),
      );
    });
  }
}
