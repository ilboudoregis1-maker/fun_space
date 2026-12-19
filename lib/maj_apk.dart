import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'commun.dart';

/// Télécharge la nouvelle APK dans l'appli, puis ouvre l'écran d'installation Android.
Future<void> installerMaj(String url) async {
  message(t('Téléchargement de la mise à jour…', 'Downloading update…'));
  try {
    final dir = await getTemporaryDirectory();
    final fichier = File('${dir.path}/fun-space-maj.apk');
    final rep = await http.Client().send(http.Request('GET', Uri.parse(url)));
    if (rep.statusCode != 200) throw 'HTTP ${rep.statusCode}';
    final sortie = fichier.openWrite();
    await rep.stream.pipe(sortie);
    final r = await OpenFilex.open(fichier.path, type: 'application/vnd.android.package-archive');
    if (r.type != ResultType.done) {
      message(t('Autorise l’installation depuis FUN-SPACE dans les réglages, puis réessaie', 'Allow installs from FUN-SPACE in settings, then retry'));
    }
  } catch (_) {
    message(t('Téléchargement impossible, vérifie ta connexion', 'Download failed, check your connection'));
  }
}
