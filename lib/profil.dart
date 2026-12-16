import 'package:flutter/material.dart';
import 'commun.dart';

class PageProfil extends StatelessWidget {
  const PageProfil({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        entete(),
        const Center(child: CircleAvatar(radius: 56, backgroundColor: bleu, child: Text('😎', style: TextStyle(fontSize: 60)))),
        const SizedBox(height: 10),
        Center(child: Text(pseudo.value, style: st(22, nuit))),
        Center(child: Chip(label: Text(t('Niveau 12 ⭐', 'Level 12 ⭐')))),
        boite(Text('245 ${t('Amis', 'Friends')}   •   1.2K ${t('Abonnés', 'Followers')}   •   890 ${t('J’aime', 'Likes')}', textAlign: TextAlign.center, style: st(14, nuit))),
        FilledButton(onPressed: () => saisir(context, t('Ton pseudo', 'Your name'), (s) => pseudo.value = s), child: Text(t('Modifier mon profil', 'Edit profile'))),
        const SizedBox(height: 12),
        for (final m in [t('📋 Mes activités', '📋 My activity'), t('⭐ Mes favoris', '⭐ Favorites'), t('⚙️ Paramètres', '⚙️ Settings'), t('🔒 Confidentialité', '🔒 Privacy'), t('❓ Aide & Support', '❓ Help'), t('ℹ️ À propos', 'ℹ️ About')])
          boite(Text('$m   ›', style: st(15, nuit))),
      ]);
}
