import 'package:flutter/material.dart';
import 'langue.dart';
import 'anim.dart';
import 'donnees.dart';
import 'stock.dart';
import 'profil.dart';
export 'anim.dart';
export 'langue.dart';
export 'donnees.dart';
export 'stock.dart';

const fond = Color(0xFF070B1F);
const surface = Color(0xFF121A3A);
const clair = Color(0xFFF1F5FF);
const doux = Color(0xFF93A0C8);
const cyan = Color(0xFF22D3EE);
const rose = Color(0xFFFF4FA3);
const ambre = Color(0xFFFFB020);

TextStyle st(double s, [Color c = Colors.white]) =>
    TextStyle(fontSize: s, color: c, fontWeight: FontWeight.w800);
BoxDecoration neon(Color c) => BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c, Color.lerp(c, fond, 0.45)!]),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.18)),
        boxShadow: [BoxShadow(color: c.withOpacity(0.35), blurRadius: 22, offset: const Offset(0, 8))]);
BoxDecoration verre([Color c = cyan]) => BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.withOpacity(0.35)),
        boxShadow: [BoxShadow(color: c.withOpacity(0.10), blurRadius: 18)]);
Widget boite(Widget w, [Color c = cyan]) => Apparait(Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: verre(c),
    child: w));
Widget titre(String s) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12), child: Text(s, style: st(18, clair)));

Widget entete() => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      TextButton(onPressed: changerLangue, child: Text(t('EN', 'FR'), style: st(14, cyan))),
      ShaderMask(
          shaderCallback: (r) => const LinearGradient(colors: [cyan, Colors.white, rose]).createShader(r),
          child: Text('☄️ FUN-SPACE', style: st(22))),
      Builder(
          builder: (c) => IconButton(
              icon: const Icon(Icons.notifications_none_rounded, color: clair),
              onPressed: () {
                recharger();
                ouvrir(c, () => t('Nouveautés', 'What’s new'), () => fil(posts.value.take(20)));
              })),
    ]));

void aller(BuildContext c, Widget page) => Navigator.push(c, MaterialPageRoute(builder: (_) => page));
void message(String s) => messager.currentState?.showSnackBar(SnackBar(content: Text(s)));

Future<void> saisir(BuildContext context, String label, void Function(String) ok, [String depart = '']) async {
  var s = depart;
  await showDialog(
      context: context,
      builder: (d) => AlertDialog(
              title: Text(label),
              content: TextFormField(initialValue: depart, autofocus: true, maxLines: 3, minLines: 1, onChanged: (v) => s = v),
              actions: [
                TextButton(onPressed: () => Navigator.pop(d), child: Text(t('Annuler', 'Cancel'))),
                FilledButton(
                    onPressed: () {
                      if (s.trim().isNotEmpty) ok(s.trim());
                      Navigator.pop(d);
                    },
                    child: const Text('OK'))
              ]));
}
