import 'package:flutter/material.dart';
import 'langue.dart';
export 'langue.dart';

TextStyle st(double s, [Color c = Colors.white]) =>
    TextStyle(fontSize: s, color: c, fontWeight: FontWeight.w800);
BoxDecoration neon(Color c) => deg(c).copyWith(boxShadow: [
      BoxShadow(color: c.withOpacity(0.45), blurRadius: 22, offset: const Offset(0, 8))
    ]);
BoxDecoration blanc() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: bleu.withOpacity(0.12), blurRadius: 18)]);
Widget boite(Widget w) => Container(
    margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
    decoration: blanc(), child: w);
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
      const Icon(Icons.notifications, color: nuit),
    ]));

class Post {
  final String auteur, texte;
  int likes;
  bool aime = false;
  final List<String> com = [];
  Post(this.auteur, this.texte, this.likes);
}

final pseudo = ValueNotifier<String>('Régis_Officiel');
final posts = ValueNotifier<List<Post>>([
  Post('Moussa_22', 'Quel est ton plat préféré ?', 245),
  Post('Cool_Gamer', 'Un bon fou rire entre amis, c’est la vie ! 😄❤️', 250),
]);
void publier(String s) =>
    posts.value = [Post(pseudo.value, s, 0), ...posts.value];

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
