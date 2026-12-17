import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'commun.dart';
import 'barre.dart';
import 'accueil.dart';
import 'roue.dart';
import 'commu.dart';
import 'profil.dart';
import 'compte.dart';
import 'intro.dart';
import 'etat.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ouvrirStock();
  await Supabase.initialize(url: adresse, publishableKey: cle);
  synchroniser();
  base.auth.onAuthStateChange.listen((_) => synchroniser(), onError: (_) {});
  runApp(ValueListenableBuilder<bool>(
      valueListenable: sombre,
      builder: (_, noir, __) => MaterialApp(
          scaffoldMessengerKey: messager,
          debugShowCheckedModeBanner: false,
          scrollBehavior: const MaterialScrollBehavior().copyWith(physics: const BouncingScrollPhysics()),
          theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: bleu, brightness: noir ? Brightness.dark : Brightness.light, primary: accent, surface: surface),
              filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: cyan, foregroundColor: const Color(0xFF070B1F))),
              scaffoldBackgroundColor: fond),
          home: const Intro(Porte()))));
}

/// Sans compte connecté, l'application reste fermée.
class Porte extends StatelessWidget {
  const Porte({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<AuthState>(
      stream: base.auth.onAuthStateChange,
      builder: (_, __) => base.auth.currentSession == null ? const PageCompte() : const Verrou(Racine()));
}

class Racine extends StatefulWidget {
  const Racine({super.key});
  @override
  State<Racine> createState() => _S();
}

class _S extends State<Racine> {
  int i = 0;
  @override
  void initState() {
    super.initState();
    recharger();
  }

  void changer(int n) {
    setState(() => i = n);
    if (n == 0 || n == 3) recharger();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: Listenable.merge([langue, posts, pseudo, points, sombre, photo]),
      builder: (context, _) => PopScope(
          canPop: i == 0,
          onPopInvokedWithResult: (sorti, _) {
            if (!sorti) changer(0);
          },
          child: Scaffold(
              body: SafeArea(child: Fondu(i, IndexedStack(index: i, children: [PageAccueil(changer), PageRoue(), const SizedBox(), PageCommu(), PageProfil()]))),
              bottomNavigationBar: Barre(i, changer, () => saisir(context, t('Nouvelle publication', 'New post'), (s) {
                    publier(s);
                    changer(3);
                  })))));
}
