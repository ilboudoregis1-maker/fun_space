import 'package:flutter/material.dart';

final langue = ValueNotifier<String>('fr');
String t(String fr, String en) => langue.value == 'fr' ? fr : en;

const bleu = Color(0xFF0B4DEB);
const nuit = Color(0xFF0A1F6B);
const vert = Color(0xFF14B86A);
const violet = Color(0xFF7C4DEF);

BoxDecoration deg(Color c) => BoxDecoration(
    gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [c, Color.lerp(c, Colors.white, 0.3)!]),
    borderRadius: BorderRadius.circular(24));
