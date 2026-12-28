import 'package:flutter/material.dart';
import 'langue.dart';
import 'anim.dart';
import 'donnees.dart';
import 'stock.dart';
export 'anim.dart';
export 'langue.dart';
export 'donnees.dart';
export 'stock.dart';

final sombre = ValueNotifier<bool>(false);
Color get fond => sombre.value ? const Color(0xFF070B1F) : const Color(0xFFF5F8FF);
Color get surface => sombre.value ? const Color(0xFF121A3A) : Colors.white;
Color get clair => sombre.value ? const Color(0xFFF1F5FF) : const Color(0xFF0A1440);
Color get doux => sombre.value ? const Color(0xFF93A0C8) : const Color(0xFF5B668F);
Color get accent => sombre.value ? cyan : bleu;
Color get dore => sombre.value ? ambre : const Color(0xFF9A5B00);
const cyan = Color(0xFF22D3EE);
const rose = Color(0xFFFF4FA3);
const ambre = Color(0xFFFFB020);

TextStyle st(double s, [Color c = Colors.white]) =>
    TextStyle(fontSize: s, color: c, fontWeight: FontWeight.w800);
const orange = Color(0xFFFF8A1F);
const marque = [Color(0xFF7B2FFF), Color(0xFFF0309A), orange];

BoxDecoration neon(Color c) => BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c, Color.lerp(c, const Color(0xFF8B3DFF), 0.55)!]),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFF7DF3FF).withOpacity(0.8), width: 1.5),
        boxShadow: [BoxShadow(color: c.withOpacity(0.38), blurRadius: 28, offset: const Offset(0, 12))]);
BoxDecoration verre([Color? teinte]) {
  final c = teinte ?? accent;
  return BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [surface, Color.lerp(surface, c, 0.08)!]),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: c.withOpacity(0.38), width: 1.4),
        boxShadow: [BoxShadow(color: c.withOpacity(sombre.value ? 0.2 : 0.16), blurRadius: 22, offset: const Offset(0, 8))]);
}
Widget boite(Widget w, [Color? c]) => Apparait(Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: verre(c),
    child: w));
Widget titre(String s) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 16, 2, 10),
    child: Row(children: [
      Container(width: 4, height: 18, decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: marque), borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 8),
      Expanded(child: Text(s, style: st(18, clair))),
    ]));

/// Halo de couleur en haut des onglets principaux.
Widget halo(Widget w) => DecoratedBox(
    decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.center, colors: [Color.lerp(fond, const Color(0xFF7B2FFF), sombre.value ? 0.22 : 0.1)!, fond])),
    child: w);

Widget _rond(Widget enfant, VoidCallback f) => Presse(
    onTap: f,
    child: Container(width: 42, height: 42, alignment: Alignment.center, decoration: BoxDecoration(color: surface, shape: BoxShape.circle, border: Border.all(color: accent.withOpacity(0.25))), child: enfant));

Widget entete() => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(children: [
      Expanded(
          child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ShaderMask(
                      shaderCallback: (z) => const LinearGradient(colors: marque).createShader(z),
                      child: Text('FUN · SPACE', style: st(24).copyWith(letterSpacing: 3)))))),
      _rond(Text(t('EN', 'FR'), style: st(13, accent)), changerLangue),
      const SizedBox(width: 8),
      _rond(Icon(sombre.value ? Icons.light_mode_rounded : Icons.dark_mode_rounded, color: clair, size: 20), changerTheme),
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
                      Navigator.pop(d);
                      if (s.trim().isNotEmpty) ok(s.trim());
                    },
                    child: const Text('OK'))
              ]));
}
