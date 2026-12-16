import 'package:flutter/material.dart';
import 'sections.dart';

final ValueNotifier<String> langue = ValueNotifier<String>('fr');
String t(String fr, String en) => langue.value == 'fr' ? fr : en;
String tr(List<String> p) => langue.value == 'fr' ? p[0] : p[1];

class Ecoute extends StatelessWidget {
  final Widget Function(BuildContext) construire;
  const Ecoute(this.construire, {super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
      valueListenable: langue, builder: (c, _, __) => construire(c));
}

class BoutonLangue extends StatelessWidget {
  const BoutonLangue({super.key});
  Widget _p(String label, String code, String cur) {
    final actif = cur == code;
    return GestureDetector(
      onTap: () => langue.value = code,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 11),
        decoration: BoxDecoration(
            gradient: actif ? Neon.degrade : null,
            borderRadius: BorderRadius.circular(20)),
        child: Text(label,
            style: TextStyle(
                color: actif ? Colors.white : Neon.doux,
                fontWeight: FontWeight.w800)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langue,
      builder: (c, v, _) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
            color: Neon.fond,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Neon.violet.withOpacity(0.4))),
        child: Row(mainAxisSize: MainAxisSize.min,
            children: [_p('FR', 'fr', v), _p('EN', 'en', v)]),
      ),
    );
  }
}
