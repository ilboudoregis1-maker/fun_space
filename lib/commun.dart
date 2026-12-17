import 'package:flutter/material.dart';
import 'langue.dart';
import 'anim.dart';
import 'donnees.dart';
import 'stock.dart';
export 'anim.dart';
export 'langue.dart';
export 'donnees.dart';
export 'stock.dart';

final sombre = ValueNotifier<bool>(true);
Color get fond => sombre.value ? const Color(0xFF070B1F) : const Color(0xFFF2F5FF);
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
        gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(c, Colors.white, 0.08)!, c, Color.lerp(c, const Color(0xFF070B1F), sombre.value ? 0.45 : 0.12)!]),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
        boxShadow: [BoxShadow(color: c.withOpacity(0.32), blurRadius: 24, offset: const Offset(0, 12))]);
BoxDecoration verre([Color? teinte]) {
  final c = teinte ?? accent;
  return BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(surface, c, 0.09)!, surface]),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.withOpacity(0.2)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(sombre.value ? 0.22 : 0.06), blurRadius: 18, offset: const Offset(0, 8))]);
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
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(gradient: const LinearGradient(colors: marque), borderRadius: BorderRadius.circular(12)),
                        child: Text('FUN', style: st(20).copyWith(letterSpacing: 1))),
                    const SizedBox(width: 8),
                    Text('SPACE', style: st(19, clair).copyWith(letterSpacing: 4)),
                  ])))),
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
                      if (s.trim().isNotEmpty) ok(s.trim());
                      Navigator.pop(d);
                    },
                    child: const Text('OK'))
              ]));
}
