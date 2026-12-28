import 'package:flutter/material.dart';
import 'an_deco.dart';

class BanniereSociale extends StatelessWidget {
  const BanniereSociale({super.key});
  @override
  Widget build(BuildContext context) => estAn
      ? Image.asset('assets/jeu/an_social.webp', width: double.infinity, fit: BoxFit.fitWidth)
      : const SizedBox.shrink();
}
