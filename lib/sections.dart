import 'dart:async';
import 'package:flutter/material.dart' hide Text;
import 'langue.dart';
import 'main.dart';

final fils = <String, List<String>>{};
final faits = <String>{};
String pseudo = 'Moi';

Widget boite(Widget w) => Card(color: Colors.white, margin: const EdgeInsets.only(bottom: 12),
  child: Padding(padding: const EdgeInsets.all(8), child: w));

class Questions extends StatefulWidget {
  const Questions({super.key});
  @override
  State<Questions> createState() => _QuestionsState();
}

class _QuestionsState extends State<Questions> {
  @override
  Widget build(BuildContext context) => fond('Questions', ListView(padding: const EdgeInsets.all(16), children: [
    for (final q in ['Ton super-pouvoir préféré ?', 'Ton plat préféré ?', 'Ton plus grand fou rire ?', 'Où partirais-tu demain ?', 'Ta chanson du moment ?'])
      boite(ListTile(
        leading: const Icon(Icons.chat_bubble_rounded, color: bleu),
        title: Text(q, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text('${fils[q]?.length ?? 0} réponses'),
        onTap: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => Discussion(q)));
          setState(() {});
        },
      )),
  ]));
}

class Discussion extends StatefulWidget {
  final String sujet;
  const Discussion(this.sujet, {super.key});
  @override
  State<Discussion> createState() => _DiscussionState();
}

class _DiscussionState extends State<Discussion> {
  final champ = TextEditingController();
  void envoyer() {
    if (champ.text.trim().isEmpty) return;
    setState(() => (fils[widget.sujet] ??= []).add(champ.text.trim()));
    champ.clear();
  }

  @override
  Widget build(BuildContext context) {
    final liste = fils[widget.sujet] ?? [];
    return fond('FUN-SPACE', Padding(padding: const EdgeInsets.all(16), child: Column(children: [
      boite(Padding(padding: const EdgeInsets.all(14), child: Text(widget.sujet,
        textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: bleu)))),
      Expanded(child: liste.isEmpty
        ? const Center(child: Text('Sois le premier à répondre !', style: TextStyle(color: Colors.white, fontSize: 18)))
        : ListView(children: [for (final r in liste) boite(ListTile(leading: const CircleAvatar(child: Icon(Icons.person)), title: Text(pseudo), subtitle: Text(r)))])),
      ValueListenableBuilder(valueListenable: anglais, builder: (_, __, ___) => TextField(
        controller: champ,
        onSubmitted: (_) => envoyer(),
        decoration: InputDecoration(hintText: tr('Écris ta réponse'), filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
          suffixIcon: IconButton(icon: const Icon(Icons.send, color: bleu), onPressed: envoyer)),
      )),
    ])));
  }
}

class Defis extends StatelessWidget {
  const Defis({super.key});
  @override
  Widget build(BuildContext context) => fond('Défis', ListView(padding: const EdgeInsets.all(16), children: const [
    Defi('Imite un animal'), Defi('Fais un compliment'), Defi('Chante 10 secondes'), Defi('Fais 10 sauts'),
  ]));
}

class Defi extends StatefulWidget {
  final String nom;
  const Defi(this.nom, {super.key});
  @override
  State<Defi> createState() => _DefiState();
}

class _DefiState extends State<Defi> {
  Timer? chrono;
  int reste = 30;
  @override
  void dispose() {
    chrono?.cancel();
    super.dispose();
  }

  void lancer() => setState(() {
    reste = 30;
    chrono = Timer.periodic(const Duration(seconds: 1), (c) => setState(() {
      if (--reste == 0) {
        c.cancel();
        chrono = null;
      }
    }));
  });

  @override
  Widget build(BuildContext context) {
    final fait = faits.contains(widget.nom), actif = chrono != null;
    return boite(Column(children: [
      ListTile(
        leading: const Icon(Icons.emoji_events, color: Colors.orange, size: 36),
        title: Text(widget.nom, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(actif ? '⏱ $reste s' : '+20 pts'),
        trailing: fait ? const Text('Réussi ✅') : FilledButton(
          onPressed: actif ? () => setState(() {
            chrono!.cancel();
            faits.add(widget.nom);
          }) : lancer,
          child: Text(actif ? 'J’ai réussi !' : 'Relever')),
      ),
      if (actif && !fait) LinearProgressIndicator(value: reste / 30),
    ]));
  }
}

class Profil extends StatefulWidget {
  const Profil({super.key});
  @override
  State<Profil> createState() => _ProfilState();
}

class _ProfilState extends State<Profil> {
  @override
  Widget build(BuildContext context) {
    final points = faits.length * 20;
    final miens = posts.where((p) => p.auteur == 'Moi');
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(32), gradient: const LinearGradient(colors: [bleu, violet])),
        child: Column(children: [
          const CircleAvatar(radius: 48, backgroundColor: Colors.white, child: Text('😎', style: TextStyle(fontSize: 50))),
          Text(pseudo, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
          Text('Niveau ${1 + points ~/ 40} • $points pts', style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 10),
          LinearProgressIndicator(value: (points % 40) / 40, color: Colors.amber),
        ])),
      const SizedBox(height: 12),
      ValueListenableBuilder(valueListenable: anglais, builder: (_, en, __) => boite(Column(children: [
        TextField(
          decoration: InputDecoration(labelText: tr('Mon pseudo'), prefixIcon: const Icon(Icons.edit)),
          onSubmitted: (v) => setState(() {
            if (v.trim().isNotEmpty) pseudo = v.trim();
          })),
        SwitchListTile(title: const Text('English'), value: en, onChanged: (v) => anglais.value = v),
        ListTile(leading: const Icon(Icons.article), title: const Text('Mes publications'), trailing: Text('${miens.length}')),
      ]))),
      for (final p in miens) boite(ListTile(title: Text(p.texte), subtitle: Text('❤️ ${p.likes}'))),
    ]);
  }
}
