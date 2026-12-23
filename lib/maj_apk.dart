import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'commun.dart';

enum PhaseMaj { pret, telechargement, termine }

final phaseMaj = ValueNotifier<PhaseMaj>(PhaseMaj.pret);
final partMaj = ValueNotifier<double?>(0); // null : taille inconnue
final erreurMaj = ValueNotifier<String>('');

/// Heure (en ms) jusqu'à laquelle l'écran reste caché. 0 : pas de rappel en attente.
final rappelMaj = ValueNotifier<int>(0);
Timer? _minuteur;
String _adresseFichier = '';
File? _fichier;

bool get majRepoussee => DateTime.now().millisecondsSinceEpoch < rappelMaj.value;

void _programmer(int jusqua) {
  _minuteur?.cancel();
  rappelMaj.value = jusqua;
  final reste = jusqua - DateTime.now().millisecondsSinceEpoch;
  if (reste > 0) _minuteur = Timer(Duration(milliseconds: reste), () => rappelMaj.value = 0);
}

/// Reprend le rappel enregistré avant la fermeture de l'appli.
void reprendreRappel() => _programmer(memoire.getInt('majPlusTard') ?? 0);

void repousserMaj() {
  final jusqua = DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch;
  memoire.setInt('majPlusTard', jusqua);
  _programmer(jusqua);
}

void montrerMaj() {
  memoire.remove('majPlusTard');
  _programmer(0);
}

Future<void> _ouvrirInstallation() async {
  final r = await OpenFilex.open(_fichier!.path, type: 'application/vnd.android.package-archive');
  erreurMaj.value = r.type == ResultType.done
      ? ''
      : t('Autorise l’installation depuis FUN-SPACE dans les réglages, puis réessaie', 'Allow installs from FUN-SPACE in settings, then retry');
}

/// Télécharge la nouvelle APK dans l'appli, puis ouvre l'écran d'installation Android.
Future<void> installerMaj(String url) async {
  if (phaseMaj.value == PhaseMaj.telechargement) return;
  erreurMaj.value = '';
  final adresseApk = Uri.tryParse(url);
  if (adresseApk == null || adresseApk.scheme != 'https') {
    erreurMaj.value = t('Lien de mise à jour indisponible', 'Update link unavailable');
    return;
  }
  // Déjà téléchargée : on relance seulement l'installation.
  if (phaseMaj.value == PhaseMaj.termine && url == _adresseFichier && _fichier != null && _fichier!.existsSync()) {
    await _ouvrirInstallation();
    return;
  }
  phaseMaj.value = PhaseMaj.telechargement;
  partMaj.value = 0;
  final client = http.Client();
  IOSink? sortie;
  try {
    final dir = await getTemporaryDirectory();
    final fichier = File('${dir.path}/fun-space-maj.apk');
    final rep = await client.send(http.Request('GET', adresseApk)).timeout(const Duration(seconds: 30));
    if (rep.statusCode != 200) throw 'HTTP ${rep.statusCode}';
    final total = rep.contentLength ?? 0;
    var recu = 0;
    if (total <= 0) partMaj.value = null;
    sortie = fichier.openWrite();
    await for (final morceau in rep.stream.timeout(const Duration(seconds: 30))) {
      sortie.add(morceau);
      recu += morceau.length;
      if (total > 0) partMaj.value = math.min(1.0, recu / total);
    }
    await sortie.close();
    sortie = null;
    if (total > 0 && recu != total) throw 'incomplet';
    _fichier = fichier;
    _adresseFichier = url;
    partMaj.value = 1;
    phaseMaj.value = PhaseMaj.termine;
    await _ouvrirInstallation();
  } catch (_) {
    try {
      await sortie?.close();
    } catch (_) {}
    phaseMaj.value = PhaseMaj.pret;
    partMaj.value = 0;
    erreurMaj.value = t('Téléchargement impossible, vérifie ta connexion', 'Download failed, check your connection');
  } finally {
    client.close();
  }
}

const _or = Color(0xFFFFD27A);
const _encre = Color(0xFF0B2A66);

/// Écran plein « Mise à jour disponible ».
class PageMaj extends StatelessWidget {
  final int version;
  final String notes;
  final String lien;
  final bool obligatoire;
  const PageMaj({super.key, required this.version, required this.notes, required this.lien, required this.obligatoire});

  List<String> get _points {
    final l = notes.split(RegExp(r'[\n;•]')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    return l.isEmpty ? [t('Plus rapide', 'Faster'), t('Corrections', 'Fixes')] : l;
  }

  @override
  Widget build(BuildContext context) => Material(
      child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment(-0.6, -1),
                  end: Alignment(0.6, 1),
                  colors: [Color(0xFF00C2E0), Color(0xFF2F6FE4), Color(0xFF07122E)],
                  stops: [0, 0.48, 1])),
          child: SafeArea(
              child: LayoutBuilder(
                  builder: (_, c) => SingleChildScrollView(
                      child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: c.maxHeight),
                          child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: AnimatedBuilder(animation: Listenable.merge([phaseMaj, partMaj, erreurMaj]), builder: (_, __) => _contenu()))))))));

  Widget _contenu() {
    final phase = phaseMaj.value;
    final part = partMaj.value;
    final enCours = phase == PhaseMaj.telechargement;
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      _anneau(phase, part),
      const SizedBox(height: 32),
      Text(t('Mise à jour disponible', 'Update available'), textAlign: TextAlign.center, style: st(26)),
      const SizedBox(height: 8),
      Text('FUN-SPACE · version $version', style: const TextStyle(color: _or, fontSize: 16)),
      const SizedBox(height: 22),
      Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.13), borderRadius: BorderRadius.circular(22)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final p in _points)
              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('•   ', style: TextStyle(color: Colors.white, fontSize: 16)),
                    Expanded(child: Text(p, style: const TextStyle(color: Colors.white, fontSize: 16))),
                  ])),
          ])),
      const SizedBox(height: 44),
      SizedBox(
          width: double.infinity,
          height: 54,
          child: FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: _or,
                  foregroundColor: _encre,
                  disabledBackgroundColor: const Color(0x99B9A985),
                  disabledForegroundColor: _encre,
                  shape: const StadiumBorder()),
              onPressed: enCours ? null : () => installerMaj(lien),
              child: Text(
                  enCours
                      ? t('Téléchargement…', 'Downloading…')
                      : phase == PhaseMaj.termine
                          ? t('Installer', 'Install')
                          : t('Mettre à jour', 'Update'),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)))),
      if (erreurMaj.value.isNotEmpty)
        Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(erreurMaj.value, textAlign: TextAlign.center, style: const TextStyle(color: _or))),
      const SizedBox(height: 10),
      if (!obligatoire)
        TextButton(
            onPressed: repousserMaj,
            child: Text(t('⏰ Me rappeler dans 1 heure', '⏰ Remind me in 1 hour'), style: const TextStyle(color: Colors.white, fontSize: 15))),
    ]);
  }

  Widget _anneau(PhaseMaj phase, double? part) => Container(
      width: 160,
      height: 160,
      decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: _or.withOpacity(0.35), blurRadius: 55, spreadRadius: 6)]),
      child: Stack(alignment: Alignment.center, children: [
        SizedBox.expand(
            child: Padding(
                padding: const EdgeInsets.all(5),
                child: CircularProgressIndicator(
                    value: phase == PhaseMaj.telechargement ? part : (phase == PhaseMaj.termine ? 1 : 0),
                    strokeWidth: 10,
                    color: _or,
                    backgroundColor: const Color(0xFF4A9FE6)))),
        Container(
            width: 140,
            height: 140,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: phase == PhaseMaj.pret || part == null
                ? const Icon(Icons.arrow_downward_rounded, size: 58, color: _encre)
                : Text('${(part * 100).floor()} %', style: st(32, _encre))),
      ]));
}
