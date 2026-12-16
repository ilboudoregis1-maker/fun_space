import 'package:flutter/material.dart';
import 'langue.dart';
import 'theme.dart';
export 'theme.dart';

Widget _page(String fr, String en) => Ecoute((c) => SafeArea(
    child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(t(fr, en),
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
      const SizedBox(height: 20),
      const BoutonLangue(),
    ]))));

class PageFil extends StatelessWidget {
  final ValueChanged<int> aller;
  const PageFil({super.key, required this.aller});
  @override
  Widget build(BuildContext context) => _page('Accueil', 'Home');
}

class PageQuestions extends StatelessWidget {
  const PageQuestions({super.key});
  @override
  Widget build(BuildContext context) => _page('Questions', 'Questions');
}

class PageJeux extends StatelessWidget {
  const PageJeux({super.key});
  @override
  Widget build(BuildContext context) => _page('Jeux', 'Games');
}

class PageProfil extends StatelessWidget {
  const PageProfil({super.key});
  @override
  Widget build(BuildContext context) => _page('Profil', 'Profile');
}
