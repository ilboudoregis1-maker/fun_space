import 'package:flutter/material.dart';
import 'langue.dart';
import 'accueil.dart';

void main() => runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: bleu),
        scaffoldBackgroundColor: const Color(0xFFF5F7FF)),
    home: const Racine()));

class Racine extends StatefulWidget {
  const Racine({super.key});
  @override
  State<Racine> createState() => _RacineState();
}

class _RacineState extends State<Racine> {
  int i = 0;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
      valueListenable: langue,
      builder: (c, v, _) {
        final noms = [t('Accueil', 'Home'), t('Jouer', 'Play'), t('Créer', 'Create'), t('Communauté', 'Community'), t('Profil', 'Profile')];
        const icones = [Icons.home, Icons.sports_esports, Icons.add_circle, Icons.groups, Icons.person];
        return Scaffold(
            body: i == 0
                ? PageAccueil()
                : Center(child: Text('${noms[i]} : ${t('bientôt', 'soon')}')),
            bottomNavigationBar: BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                currentIndex: i,
                selectedItemColor: bleu,
                onTap: (n) => setState(() => i = n),
                items: [
                  for (var k = 0; k < 5; k++)
                    BottomNavigationBarItem(
                        icon: Icon(icones[k], size: k == 2 ? 40 : 26),
                        label: noms[k])
                ]));
      });
}
