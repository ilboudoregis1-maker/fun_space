import 'package:flutter/material.dart';

class Neon {
  static const fond = Color(0xFF07060F);
  static const carte = Color(0xFF14122A);
  static const violet = Color(0xFF8B5CF6);
  static const rose = Color(0xFFFF3D9A);
  static const cyan = Color(0xFF22D3EE);
  static const jaune = Color(0xFFFACC15);
  static const vert = Color(0xFF34D399);
  static const rouge = Color(0xFFEF4444);
  static const texte = Color(0xFFF4F2FF);
  static const doux = Color(0xFF9A96B8);
  static const degrade = LinearGradient(
    colors: [violet, rose],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class Recue {
  final List<String> q;
  String r;
  Recue(this.q, [this.r = '']);
}

class Mode {
  final List<String> nom;
  final Color couleur;
  final List<List<String>> textes;
  const Mode(this.nom, this.couleur, this.textes);
}

class FondAura extends StatelessWidget {
  const FondAura({super.key});
  Widget _halo(Color c, double d) => Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
              colors: [c.withOpacity(0.28), c.withOpacity(0.0)]),
        ),
      );
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(children: [
        Positioned(top: -120, right: -100, child: _halo(Neon.violet, 340)),
        Positioned(bottom: 100, left: -150, child: _halo(Neon.rose, 320)),
      ]),
    );
  }
}

class Carte extends StatelessWidget {
  final Widget child;
  final EdgeInsets pad;
  final Color? lueur;
  final VoidCallback? onTap;
  const Carte(
      {super.key,
      required this.child,
      this.pad = const EdgeInsets.all(16),
      this.lueur,
      this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = lueur ?? Neon.violet;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: pad,
        decoration: BoxDecoration(
          color: Neon.carte,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: c.withOpacity(0.35)),
          boxShadow: [
            BoxShadow(
                color: c.withOpacity(0.18),
                blurRadius: 18,
                offset: const Offset(0, 6)),
          ],
        ),
        child: child,
      ),
    );
  }
}
