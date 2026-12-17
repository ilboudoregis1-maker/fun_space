import 'langue.dart';

String l(String s) {
  final p = s.split('|');
  final x = p.length > 1 && langue.value == 'en' ? p[1] : p[0];
  return x.replaceFirst(RegExp(r'^[^A-Za-zÀ-ÿ0-9]+'), '');
}

List<String> g(String bloc) => bloc.trim().split('\n');

final gages = <String, List<String>>{
  '⭐ Ma roue|⭐ My wheel': ['-|Choix 1|Choice 1', '-|Choix 2|Choice 2'],
};

// Répertoire commun qui complète les roues de gages jusqu'à 50 cases
final reserve = <String>[];
