import 'package:flutter/material.dart';

IconData iconeDe(String c) {
  final k = c.toLowerCase();
  if (k.contains('mus')) return Icons.music_note_rounded;
  if (k.contains('sport')) return Icons.sports_soccer_rounded;
  if (k.contains('jeu') || k.contains('game')) return Icons.sports_esports_rounded;
  if (k.contains('film') || k.contains('cin')) return Icons.movie_rounded;
  if (k.contains('cuis') || k.contains('food')) return Icons.restaurant_rounded;
  if (k.contains('voy') || k.contains('trav')) return Icons.flight_rounded;
  if (k.contains('amour') || k.contains('love')) return Icons.favorite_rounded;
  if (k.contains('fun') || k.contains('rire')) return Icons.emoji_emotions_rounded;
  if (k.contains('def') || k.contains('chal')) return Icons.bolt_rounded;
  return Icons.star_rounded;
}
