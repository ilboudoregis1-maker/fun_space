import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'commun.dart';
import 'compte.dart';
import 'distant.dart';

/// Numéro de la version installée (donné à la compilation).
const versionInstallee = int.fromEnvironment('BUILD');

/// Réglages décidés dans FUN-SPACE Admin.
final etatApp = ValueNotifier<Map<String, dynamic>>({});

Future<bool> chargerEtat() async {
  await chargerContenus();
  try {
    final r = await base.rpc('app_etat');
    etatApp.value = Map<String, dynamic>.from(r as Map);
    return true;
  } catch (_) {
    return false;
  }
}

bool get majDisponible => versionInstallee > 0 && ((etatApp.value['version'] as num?) ?? 0) > versionInstallee;

Future<void> ouvrirMaj() async {
  final u = Uri.tryParse('${etatApp.value['lien'] ?? ''}');
  if (u == null || u.scheme != 'https') {
    message(t('Lien de mise à jour indisponible', 'Update link unavailable'));
    return;
  }
  await essayer(() async {
    await launchUrl(u, mode: LaunchMode.externalApplication);
  });
}

Future<void> verifierMaj() async {
  if (!await chargerEtat()) {
    message(t('Vérification impossible', 'Cannot check'));
  } else if (majDisponible) {
    await ouvrirMaj();
  } else {
    message(t('Tu as la dernière version', 'You are up to date'));
  }
}

/// Annonce et mise à jour, affichées sur l'accueil.
Widget bandeaux() => ValueListenableBuilder<Map<String, dynamic>>(
    valueListenable: etatApp,
    builder: (_, e, __) => Column(children: [
          if (majDisponible)
            Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: neon(vert),
                    child: Row(children: [
                      const Icon(Icons.system_update_rounded, color: Colors.white, size: 34),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(t('Nouvelle version', 'New version'), style: st(16)),
                        if ('${e['notes'] ?? ''}'.isNotEmpty) Text('${e['notes']}', style: const TextStyle(color: Colors.white70)),
                      ])),
                      FilledButton(onPressed: ouvrirMaj, child: Text(t('Installer', 'Install'))),
                    ]))),
          if ('${e['annonce'] ?? ''}'.isNotEmpty)
            boite(
                Row(children: [
                  Icon(Icons.campaign_rounded, color: dore, size: 30),
                  const SizedBox(width: 12),
                  Expanded(child: Text('${e['annonce']}', style: TextStyle(color: clair))),
                ]),
                dore),
        ]));

/// Bloque l'application en cas de suspension, maintenance ou mise à jour obligatoire.
class Verrou extends StatefulWidget {
  final Widget child;
  const Verrou(this.child, {super.key});
  @override
  State<Verrou> createState() => _V();
}

class _V extends State<Verrou> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    chargerEtat();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) chargerEtat();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Widget page(IconData ic, String titreP, String texte, String bouton, VoidCallback f) => Scaffold(
      body: SafeArea(
          child: Center(
              child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(ic, size: 90, color: accent),
                    const SizedBox(height: 18),
                    Text(titreP, textAlign: TextAlign.center, style: st(22, clair)),
                    const SizedBox(height: 10),
                    Text(texte, textAlign: TextAlign.center, style: TextStyle(color: doux)),
                    const SizedBox(height: 24),
                    FilledButton(onPressed: f, child: Text(bouton)),
                  ])))));

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Map<String, dynamic>>(
      valueListenable: etatApp,
      builder: (_, e, __) {
        if (e['banni'] == true) {
          return page(Icons.block_rounded, t('Compte suspendu', 'Account suspended'), t('Ce compte a été suspendu par la modération.', 'This account was suspended by moderators.'), t('Se déconnecter', 'Log out'), () {
            etatApp.value = {};
            deconnecter();
          });
        }
        if (e['maintenance'] == true) {
          return page(Icons.build_circle_rounded, t('Maintenance', 'Maintenance'), '${e['annonce'] ?? ''}'.isEmpty ? t('FUN-SPACE revient très vite.', 'FUN-SPACE will be back soon.') : '${e['annonce']}', t('Réessayer', 'Retry'), chargerEtat);
        }
        if (majDisponible && e['obligatoire'] == true) {
          return page(Icons.system_update_rounded, t('Mise à jour nécessaire', 'Update required'), '${e['notes'] ?? ''}', t('Installer', 'Install'), ouvrirMaj);
        }
        return widget.child;
      });
}
