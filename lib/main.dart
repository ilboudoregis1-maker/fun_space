import 'package:flutter/material.dart';

void main() => runApp(MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: ThemeData.dark(useMaterial3: true),
  home: Scaffold(
    appBar: AppBar(title: const Text('FUN-SPACE 🎉')),
    body: GridView.count(
      crossAxisCount: 2,
      padding: const EdgeInsets.all(16),
      children: [
        for (final (nom, couleur) in [
          ('🎮 Jeux', Colors.purple), ('❓ Questions', Colors.blue),
          ('🔥 Défis', Colors.deepOrange), ('🎲 Tirage', Colors.teal),
          ('📊 Sondages', Colors.pink), ('💬 Communauté', Colors.indigo),
        ])
          Card(color: couleur, child: Center(
            child: Text(nom, style: const TextStyle(fontSize: 20)))),
      ],
    ),
  ),
));
