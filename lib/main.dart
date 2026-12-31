import 'minuit.dart';
import 'wow_notif.dart';
import 'noel.dart';
import 'messages_locaux.dart' show preparerMessages;
import 'conditions.dart' show Conditions;
import 'chat_wow.dart' show CwFond;
import 'sondages.dart';
import 'sons.dart';
import 'effets.dart';
import 'alertes.dart';
import 'push.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'communaute.dart' show PageCommunaute;
import 'commun.dart';
import 'masques.dart';
import 'barre.dart';
import 'accueil.dart';
import 'jouer.dart';
import 'commu.dart';
import 'profil.dart';
import 'compte.dart';
import 'intro.dart';
import 'etat.dart';
import 'polices.dart';

ThemeData theme(bool noir) {
  final schema = ColorScheme.fromSeed(seedColor: const Color(0xFF7B2FFF), brightness: noir ? Brightness.dark : Brightness.light, primary: accent, surface: surface);
  final rond = RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));
  OutlineInputBorder bord(Color c, [double e = 1]) => OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: c, width: e));
  return ThemeData(
      colorScheme: schema,
      scaffoldBackgroundColor: fond,
      appBarTheme: AppBarTheme(backgroundColor: fond, foregroundColor: clair, elevation: 0, scrolledUnderElevation: 0, centerTitle: true, titleTextStyle: st(18, clair)),
      filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF7B2FFF), foregroundColor: Colors.white, minimumSize: const Size(48, 52), shape: rond, textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800))),
      outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(minimumSize: const Size(48, 50), shape: rond, side: BorderSide(color: accent.withOpacity(0.5)), textStyle: const TextStyle(fontWeight: FontWeight.w800))),
      chipTheme: ChipThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), side: BorderSide(color: accent.withOpacity(0.25))),
      inputDecorationTheme: InputDecorationTheme(enabledBorder: bord(accent.withOpacity(0.25)), focusedBorder: bord(accent, 2), border: bord(accent.withOpacity(0.25))),
      dialogTheme: DialogThemeData(backgroundColor: surface, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)), titleTextStyle: st(19, clair)),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: surface, showDragHandle: true, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30)))),
      snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: rond),
      tabBarTheme: TabBarThemeData(dividerColor: Colors.transparent, indicatorSize: TabBarIndicatorSize.label, labelStyle: const TextStyle(fontWeight: FontWeight.w800)));
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorWidget.builder = (d) => Padding(
      padding: const EdgeInsets.all(12),
      child: Text('Erreur : ${d.exceptionAsString()}', maxLines: 6, textDirection: TextDirection.ltr, style: const TextStyle(color: Colors.red, fontSize: 12)));
  await ouvrirStock();
  await preparerMessages();
  await Supabase.initialize(url: adresse, publishableKey: cle);
  synchroniser();
  demarrerPush();
  surveillerWow();
  demarrerAlertes();
  base.auth.onAuthStateChange.listen((_) => synchroniser(), onError: (_) {});
  runApp(Noel(child: ValueListenableBuilder<bool>(
      valueListenable: sombre,
      builder: (_, noir, __) => MaterialApp(builder: (ctx, enfant) => Minuit(child: Etincelles(child: enfant ?? const SizedBox())), navigatorKey: cleNav, 
          scaffoldMessengerKey: messager,
          debugShowCheckedModeBanner: false,
          scrollBehavior: const MaterialScrollBehavior().copyWith(physics: const BouncingScrollPhysics()),
          theme: theme(noir),
          home: const Conditions(Intro(Porte()))))));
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
    ecouterMessages();
    activerClicGlobal();
    verifierSondages();
  }

  void changer(int n) {
    setState(() => i = n);
    if (n == 0 || n == 3) recharger();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: Listenable.merge([langue, posts, pseudo, points, sombre, photo, deco]),
      builder: (context, _) => PopScope(
          canPop: i == 0,
          onPopInvokedWithResult: (sorti, _) {
            if (!sorti) changer(0);
          },
          child: Scaffold(
              body: halo(Stack(children: [
                const Positioned.fill(child: FondVivant()),
                if (i == 0) const Positioned.fill(child: CwFond()),
                SafeArea(
                  child: Column(children: [
                Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 0), child: entete()),
                Expanded(child: Fondu(i, IndexedStack(index: i, children: [PageAccueil(changer), PageJeux(), const SizedBox(), PageCommunaute(), PageProfil()]))),
              ])),
              ])),
              bottomNavigationBar: Barre(i, changer, () => saisirPublication(context, (s) {
                    publier(s);
                    changer(3);
                  })))));
}
