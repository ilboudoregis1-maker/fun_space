import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'langue.dart';
import 'donnees.dart';
import 'gages.dart';
import 'commun.dart' show sombre;

late SharedPreferences memoire;
final points = ValueNotifier<int>(0);
final Map<String, List<String>> origine = {for (final e in gages.entries) e.key: [...e.value]};

Future<void> ouvrirStock() async {
  memoire = await SharedPreferences.getInstance();
  // copie les gages d'origine AVANT d'appliquer les changements sauvegardés
  if (origine.isEmpty) return;
  pseudo.value = memoire.getString('pseudo') ?? pseudo.value;
  langue.value = memoire.getString('langue') ?? 'fr';
  points.value = memoire.getInt('points') ?? 0;
  sombre.value = memoire.getBool('sombre') ?? false;
  final s = memoire.getString('gages');
  if (s != null) {
    try {
      final m = jsonDecode(s) as Map<String, dynamic>;
      for (final e in m.entries) {
        gages[e.key] = List<String>.from(e.value as List);
      }
    } catch (_) {
      memoire.remove('gages');
    }
  }
}

void changerLangue() {
  langue.value = langue.value == 'fr' ? 'en' : 'fr';
  memoire.setString('langue', langue.value);
}

void changerTheme() {
  sombre.value = !sombre.value;
  memoire.setBool('sombre', sombre.value);
}

void changerPseudo(String s) {
  pseudo.value = couper(s, 30);
  memoire.setString('pseudo', pseudo.value);
}

void gagner(int n) {
  points.value += n;
  memoire.setInt('points', points.value);
}

int get niveau => 1 + points.value ~/ 100;

/// Sauvegarde uniquement les catégories modifiées ou créées.
void garderGages() {
  final m = {
    for (final e in gages.entries)
      if (origine[e.key]?.join('\n') != e.value.join('\n')) e.key: e.value
  };
  memoire.setString('gages', jsonEncode(m));
}

void reinitialiser(String cat) {
  final o = origine[cat];
  if (o != null) gages[cat] = [...o];
  garderGages();
}

void toutReinitialiser() {
  gages
    ..clear()
    ..addAll({for (final e in origine.entries) e.key: [...e.value]});
  memoire.remove('gages');
}
