import 'package:flutter/material.dart';
import 'accueil.dart';
import 'sections.dart';

void main() => runApp(const FunSpace());

class FunSpace extends StatelessWidget {
  const FunSpace({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FUN-SPACE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Neon.fond,
        colorScheme: ColorScheme.fromSeed(
            seedColor: Neon.violet, brightness: Brightness.dark),
      ),
      home: const Accueil(),
    );
  }
}
