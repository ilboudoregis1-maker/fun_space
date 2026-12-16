import 'package:flutter/material.dart';
import 'langue.dart';
import 'sections.dart';

class Accueil extends StatefulWidget {
  const Accueil({super.key});
  @override
  State<Accueil> createState() => _AccueilState();
}

class _AccueilState extends State<Accueil> {
  int _i = 0;
  void _aller(int i) => setState(() => _i = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: Neon.fond,
      body: Stack(children: [
        const Positioned.fill(child: FondAura()),
        IndexedStack(index: _i, children: [
          PageFil(aller: _aller),
          const PageQuestions(),
          const PageJeux(),
          const PageProfil(),
        ]),
      ]),
      bottomNavigationBar: BarreBas(index: _i, onTap: _aller),
    );
  }
}

class BarreBas extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const BarreBas({super.key, required this.index, required this.onTap});

  static const items = <List<Object>>[
    [Icons.home_rounded, 'Accueil', 'Home'],
    [Icons.question_answer_rounded, 'Questions', 'Questions'],
    [Icons.sports_esports_rounded, 'Jeux', 'Games'],
    [Icons.person_rounded, 'Profil', 'Profile'],
  ];

  Widget _item(int i) {
    final sel = i == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: sel ? Neon.degrade : null,
            borderRadius: BorderRadius.circular(20),
            boxShadow: sel
                ? [BoxShadow(color: Neon.rose.withOpacity(0.45), blurRadius: 14)]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(items[i][0] as IconData,
                  size: 24, color: sel ? Colors.white : Neon.doux),
              Text(t(items[i][1] as String, items[i][2] as String),
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: sel ? Colors.white : Neon.doux)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).viewInsets.bottom > 0) {
      return const SizedBox.shrink();
    }
    return Ecoute((c) => SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                color: Neon.carte.withOpacity(0.95),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Neon.violet.withOpacity(0.4)),
                boxShadow: [
                  BoxShadow(
                      color: Neon.violet.withOpacity(0.25),
                      blurRadius: 24,
                      offset: const Offset(0, 8)),
                ],
              ),
              child: Row(children: [for (var i = 0; i < items.length; i++) _item(i)]),
            ),
          ),
        ));
  }
}
