import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'commun.dart';
import 'etat.dart';

class InviterAmis extends StatelessWidget {
  const InviterAmis({super.key});

  void _dire(BuildContext c, String x) => ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(x)));

  Future<void> _envoyer(BuildContext context, String canal) async {
    final lien = '${etatApp.value['lien'] ?? ''}'.trim();
    if (!lien.startsWith('https://')) {
      _dire(context, t('Lien de téléchargement pas encore disponible', 'Download link not available yet'));
      return;
    }
    final texte = '${t('Rejoins-moi sur FUN-SPACE ! Télécharge ici :', 'Join me on FUN-SPACE! Download here:')} $lien';
    final m = Uri.encodeComponent(texte);
    final adresse = canal == 'whatsapp'
        ? 'whatsapp://send?text=$m'
        : canal == 'sms'
            ? 'sms:?body=$m'
            : 'fb-messenger://share?link=${Uri.encodeComponent(lien)}';
    var ok = false;
    try {
      ok = await launchUrl(Uri.parse(adresse), mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok) {
      await Clipboard.setData(ClipboardData(text: texte));
      await SharePlus.instance.share(ShareParams(text: texte));
    }
  }

  Widget _bouton(BuildContext context, String canal, String nom, IconData ic, Color c) => Expanded(
      child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Material(
              color: c,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _envoyer(context, canal),
                  child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(children: [
                        Icon(ic, color: Colors.white, size: 28),
                        const SizedBox(height: 4),
                        FittedBox(child: Text(nom, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
                      ]))))));

  @override
  Widget build(BuildContext context) => Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF2A0B5E), Color(0xFF8B2C9E), Color(0xFFFF5FA2)])),
      child: Column(children: [
        Text(t('Invite tes amis', 'Invite your friends'), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Row(children: [
          _bouton(context, 'whatsapp', 'WhatsApp', Icons.chat_rounded, const Color(0xFF1FAF54)),
          _bouton(context, 'sms', t('Message', 'Text'), Icons.sms_rounded, const Color(0xFF2F6BFF)),
          _bouton(context, 'messenger', 'Messenger', Icons.send_rounded, const Color(0xFF9B3CFF)),
        ]),
      ]));
}
