import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'commun.dart';

const lien = 'https://github.com/ilboudoregis1-maker/funspace-download/raw/main/FunSpace.apk';

class InviterAmis extends StatelessWidget {
  const InviterAmis({super.key});

  void _dire(BuildContext c, String x) => ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(x)));

  Future<void> _envoyer(BuildContext context, String canal) async {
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

  Widget _bouton(BuildContext context, String canal, String nom, IconData ic, Color c) => Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Tooltip(
          message: nom,
          child: Material(
              color: c.withOpacity(0.14),
              shape: const CircleBorder(),
              child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => _envoyer(context, canal),
                  child: Padding(padding: const EdgeInsets.all(10), child: Icon(ic, color: c, size: 22))))));

  @override
  Widget build(BuildContext context) => Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(40), border: Border.all(color: accent.withOpacity(0.25)), color: accent.withOpacity(0.05)),
      child: Row(children: [
        Expanded(child: Text(t('Inviter des amis', 'Invite friends'), maxLines: 1, overflow: TextOverflow.ellipsis, style: st(15, clair))),
        _bouton(context, 'whatsapp', 'WhatsApp', Icons.chat_rounded, const Color(0xFF1FAF54)),
        _bouton(context, 'sms', t('Message', 'Text'), Icons.sms_rounded, const Color(0xFF2F6BFF)),
        _bouton(context, 'messenger', 'Messenger', Icons.send_rounded, const Color(0xFF9B3CFF)),
      ]));
}
