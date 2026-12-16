import 'package:flutter/material.dart';
import 'langue.dart';
import 'profil.dart';
import 'anim.dart';
export 'anim.dart';
export 'langue.dart';
export 'donnees.dart';

TextStyle st(double s, [Color c = Colors.white]) =>
    TextStyle(fontSize: s, color: c, fontWeight: FontWeight.w800);
BoxDecoration neon(Color c) => deg(c).copyWith(boxShadow: [
      BoxShadow(color: c.withOpacity(0.45), blurRadius: 22, offset: const Offset(0, 8))
    ]);
BoxDecoration blanc() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: bleu.withOpacity(0.12), blurRadius: 18)]);
Widget boite(Widget w) => Apparait(Container(
    margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
    decoration: blanc(), child: w));
Widget titre(String s) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12), child: Text(s, style: st(19, nuit)));
Widget entete() => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      TextButton(
          onPressed: () => langue.value = langue.value == 'fr' ? 'en' : 'fr',
          child: Text(t('EN', 'FR'), style: st(14, bleu))),
      ShaderMask(
          shaderCallback: (r) => const LinearGradient(colors: [nuit, bleu, violet]).createShader(r),
          child: Text('☄️ FUN-SPACE', style: st(24))),
      Builder(builder: (c) => IconButton(icon: const Icon(Icons.notifications, color: nuit), onPressed: () { recharger(); ouvrir(c, () => t('Nouveautés', 'What’s new'), () => fil(posts.value.take(20))); })),
    ]));

Future<void> saisir(BuildContext context, String label, void Function(String) ok) async {
  var s = '';
  await showDialog(
      context: context,
      builder: (d) => AlertDialog(
              title: Text(label),
              content: TextField(autofocus: true, maxLines: 3, minLines: 1, onChanged: (v) => s = v),
              actions: [
                FilledButton(
                    onPressed: () {
                      if (s.trim().isNotEmpty) ok(s.trim());
                      Navigator.pop(d);
                    },
                    child: const Text('OK'))
              ]));
}
