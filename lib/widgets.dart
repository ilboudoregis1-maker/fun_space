import 'package:flutter/material.dart';
import 'theme.dart';

class BoutonNeon extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color couleur;
  final IconData? icone;
  const BoutonNeon(
      {super.key,
      required this.label,
      required this.onTap,
      this.couleur = Neon.violet,
      this.icone});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: [couleur, Color.lerp(couleur, Neon.rose, 0.5)!]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: couleur.withOpacity(0.45),
                blurRadius: 16,
                offset: const Offset(0, 6)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icone != null) ...[
              Icon(icone, size: 20, color: Colors.white),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15)),
            ),
          ],
        ),
      ),
    );
  }
}

class Entete extends StatelessWidget {
  final String titre, sous;
  const Entete(this.titre, this.sous, {super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShaderMask(
            shaderCallback: (r) => Neon.degrade.createShader(r),
            child: Text(titre,
                style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.white)),
          ),
          const SizedBox(height: 4),
          Text(sous, style: const TextStyle(color: Neon.doux, fontSize: 14)),
        ],
      ),
    );
  }
}

InputDecoration champ(String hint) => InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Neon.doux),
      filled: true,
      fillColor: Neon.fond,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.all(16),
    );

class EcranJeu extends StatelessWidget {
  final String titre;
  final Widget child;
  const EcranJeu({super.key, required this.titre, required this.child});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Neon.fond,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Neon.texte,
        title: Text(titre, style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Stack(children: [
        const Positioned.fill(child: FondAura()),
        SafeArea(child: child),
      ]),
    );
  }
}
