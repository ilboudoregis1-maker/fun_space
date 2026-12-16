import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'commun.dart';
import 'accueil.dart';
import 'roue.dart';
import 'commu.dart';
import 'profil.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: adresse, publishableKey: cle);
  recharger();
  runApp(MaterialApp(
    scaffoldMessengerKey: messager,
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: bleu, primary: bleu), scaffoldBackgroundColor: const Color(0xFFF3F6FF)),
    home: const Racine()));
}

class Racine extends StatefulWidget {
  const Racine({super.key});
  @override
  State<Racine> createState() => _S();
}

class _S extends State<Racine> {
  int i = 0;
  void aller(int n) {
    setState(() => i = n);
    if (n == 0 || n == 3) recharger();
  }
  Widget item(int k, IconData ic, String nom) => Expanded(
      child: InkWell(
          onTap: () => aller(k),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(ic, color: i == k ? bleu : Colors.blueGrey),
            Text(nom, style: st(10, i == k ? bleu : Colors.blueGrey)),
          ])));

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: Listenable.merge([langue, posts, pseudo]),
      builder: (context, _) => Scaffold(
          body: SafeArea(child: IndexedStack(index: i, children: [PageAccueil(aller), PageRoue(), const SizedBox(), PageCommu(), PageProfil()])),
          bottomNavigationBar: SafeArea(
              child: Container(
                  margin: const EdgeInsets.all(10),
                  padding: const EdgeInsets.all(8),
                  decoration: blanc(),
                  child: Row(children: [
                    item(0, Icons.home, t('Accueil', 'Home')),
                    item(1, Icons.sports_esports, t('Jouer', 'Play')),
                    GestureDetector(
                        onTap: () => saisir(context, t('Nouvelle publication', 'New post'), (s) {
                              publier(s);
                              aller(3);
                            }),
                        child: Container(width: 54, height: 54, decoration: neon(bleu), child: const Icon(Icons.add, color: Colors.white, size: 32))),
                    item(3, Icons.groups, t('Communauté', 'Community')),
                    item(4, Icons.person, t('Profil', 'Profile')),
                  ])))));
}
