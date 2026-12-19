import 'sons.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'commun.dart';
import 'afrique.dart';
import 'suggestions.dart';
import 'distant.dart';

final _r = Random();
const _types = ['Vérité', 'Action'];
const _sections = ['Famille', 'Amis', 'Amour', 'Collègues', 'Proches', 'Soirée'];
final _base = <String, List<String>>{
  "Vérité Famille": ["Ton plus gros mensonge à tes parents ?", "Qui est ton préféré dans la famille ?", "Ton pire souvenir de vacances en famille ?", "Un truc jamais dit à ta mère ?", "Ta plus grosse bêtise d'enfant ?", "Qui te comprend le mieux chez toi ?"],
  "Vérité Amis": ["Ton secret gardé le plus longtemps ?", "Qui ici t'agace le plus ?", "Ton plus gros fou rire ?", "Un ami que tu as déjà déçu ?", "Qui ici est le plus drôle ?", "Ta pire honte devant un ami ?"],
  "Vérité Amour": ["Ton premier crush ?", "Déjà ghosté quelqu'un ?", "Ton plus gros râteau ?", "Le geste qui te fait craquer ?", "Tu crois au coup de foudre ?", "Déjà stalké un ex ?"],
  "Vérité Collègues": ["Un collègue que tu évites ?", "Déjà fait semblant d'être malade ?", "Ton pire moment au boulot ?", "Ton métier de rêve ?", "Une règle du boulot que tu détestes ?", "Le plus drôle de l'équipe ?"],
  "Vérité Proches": ["Qui compte le plus pour toi ?", "Une promesse non tenue ?", "Ce que tu admires chez nous ?", "Ton plus grand regret ?", "Ta dernière fois en larmes ?", "Un truc que tu caches à tous ?"],
  "Vérité Soirée": ["Ton pire moment en soirée ?", "Ta chanson honteuse préférée ?", "Dernier message envoyé tard la nuit ?", "Déjà fui une soirée ?", "Ton plus gros fail en public ?", "Déjà dansé comme un fou ?"],
  "Action Famille": ["Imite ton père 10 secondes.", "Fais un câlin à quelqu'un.", "Chante une berceuse.", "Raconte une blague nulle.", "Parle comme un bébé 1 minute.", "Fais un compliment à chacun."],
  "Action Amis": ["Danse 15 secondes sans t'arrêter.", "Imite un autre joueur.", "Parle en robot pendant 2 tours.", "Fais 10 pompes.", "Dis un truc gentil à ton voisin.", "Envoie un emoji bizarre à un ami."],
  "Action Amour": ["Dis une phrase d'amour dramatique.", "Fais un regard de film romantique.", "Invente un mini poème d'amour.", "Fais un compliment sincère.", "Mime une demande en mariage.", "Chante une chanson d'amour."],
  "Action Collègues": ["Fais ton discours de patron.", "Mime une réunion ennuyeuse.", "Imite le téléphone du bureau.", "Présente-toi comme sur un CV.", "Fais un toast à l'équipe.", "Invente une note de service drôle."],
  "Action Proches": ["Dis merci à quelqu'un ici.", "Fais rire tout le monde.", "Fais un câlin de 5 secondes.", "Montre ta photo la plus ridicule.", "Écris un mot gentil à un proche.", "Raconte un souvenir drôle."],
  "Action Soirée": ["Danse 20 secondes sans musique.", "Chante le refrain d'un tube.", "Fais un cri de victoire.", "Imite un DJ.", "Bois un verre d'eau cul sec.", "Fais un selfie moche."],
};

List<String> _perso(String cle) => memoire.getStringList('av_$cle') ?? [];
List<String> _toutes(String cle) => [..._perso(cle), ...?baseAfrique[cle], ...?distantes[cle]];

class JeuVerite extends StatefulWidget {
  const JeuVerite({super.key});
  @override
  State<JeuVerite> createState() => _Ve();
}

class _Ve extends State<JeuVerite> {
  String section = 'Amis', texte = '', nom = '', type = '', code = '';
  RealtimeChannel? canal;

  List<String> get joueurs => memoire.getStringList('joueurs') ?? [pseudo.value];

  @override
  void dispose() {
    _quitter();
    super.dispose();
  }

  void _quitter() {
    final c = canal;
    if (c != null) base.removeChannel(c);
    canal = null;
  }

  void _montrer(Map p) {
    if (!mounted) return;
    HapticFeedback.heavyImpact();
    jouerSon('gagne');
    setState(() {
      nom = '${p['nom']}';
      type = '${p['type']}';
      texte = '${p['texte']}';
    });
  }

  void tirer(String ty) {
    final liste = _toutes('$ty $section');
    if (liste.isEmpty) {
      setState(() {
        nom = '';
        type = '';
        texte = t('Rien pour l’instant : ajoute les tiens avec les boutons « Ajouter » en bas.', 'Nothing yet: add your own with the “Add” buttons below.');
      });
      return;
    }
    final j = joueurs.isEmpty ? [pseudo.value] : joueurs;
    final p = {'nom': j[_r.nextInt(j.length)], 'type': ty, 'texte': liste[_r.nextInt(liste.length)]};
    _montrer(p);
    canal?.sendBroadcastMessage(event: 'tirage', payload: p);
  }

  void enLigne() => saisir(context, t('Code de partie (le même pour vous deux)', 'Game code (same for both)'), (s) {
        _quitter();
        final c = base.channel('duo-${s.toUpperCase()}');
        c.onBroadcast(event: 'tirage', callback: (p) => _montrer(p['payload'] is Map ? p['payload'] as Map : p)).subscribe();
        setState(() {
          canal = c;
          code = s.toUpperCase();
        });
      });

  void ajouterJoueur() => saisir(context, t('Prénom du joueur', 'Player name'), (s) {
        memoire.setStringList('joueurs', [...joueurs, s]);
        setState(() {});
      });

  void ajouter(String ty) => saisir(context, '$ty · $section (une par ligne)', (s) {
        final neuves = s.split('\n').map((x) => x.trim()).where((x) => x.isNotEmpty);
        memoire.setStringList('av_$ty $section', [..._perso('$ty $section'), ...neuves]);
        setState(() {});
      });

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        Wrap(spacing: 8, children: [
          for (final s in _sections) ChoiceChip(label: Text(nomsSection[s] ?? s), selected: s == section, onSelected: (_) async {
            if (await autorise(context, s) && mounted) setState(() => section = s);
          }),
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 8, children: [
          for (final j in joueurs)
            InputChip(
                label: Text(j),
                onDeleted: () {
                  memoire.setStringList('joueurs', [...joueurs]..remove(j));
                  setState(() {});
                }),
          ActionChip(avatar: const Icon(Icons.person_add_rounded, size: 18), label: Text(t('Joueur', 'Player')), onPressed: ajouterJoueur),
        ]),
        const SizedBox(height: 12),
        Container(
            constraints: const BoxConstraints(minHeight: 240),
            padding: const EdgeInsets.all(24),
            alignment: Alignment.center,
            decoration: neon(type == 'Action' ? const Color(0xFFE11D72) : const Color(0xFF7B2FFF)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (nom.isNotEmpty) Text('$nom · $type', textAlign: TextAlign.center, style: st(16, ambre)),
              const SizedBox(height: 12),
              AnimatedSwitcher(duration: const Duration(milliseconds: 400), transitionBuilder: (c, a) => ScaleTransition(scale: CurvedAnimation(parent: a, curve: Curves.elasticOut), child: FadeTransition(opacity: a, child: c)), child: Text(texte.isEmpty ? t('Vérité ou action ?', 'Truth or dare?') : texte, key: ValueKey(texte + nom), textAlign: TextAlign.center, style: st(texte.length > 50 ? 22 : 28))),
            ])),
        const SizedBox(height: 14),
        Row(children: [
          for (final ty in _types)
            Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: FilledButton(style: FilledButton.styleFrom(backgroundColor: ty == 'Action' ? const Color(0xFFE11D72) : const Color(0xFF7B2FFF), padding: const EdgeInsets.symmetric(vertical: 18)), onPressed: () { jouerSon(ty == 'Action' ? 'defi' : 'question'); tirer(ty); }, child: Text(ty, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))))),
        ]),
        const SizedBox(height: 10),
        OutlinedButton.icon(onPressed: enLigne, icon: const Icon(Icons.wifi_rounded), label: Text(canal == null ? t('Jouer en ligne', 'Play online') : '${t('En ligne', 'Online')} : $code')),
        const SizedBox(height: 10),
        for (final ty in _types) ...[
          TextButton.icon(onPressed: () => ajouter(ty), icon: const Icon(Icons.add), label: Text('${t('Ajouter', 'Add')} : $ty')),
          for (final x in _perso('$ty $section'))
            ListTile(
                dense: true,
                title: Text(x, style: TextStyle(color: clair)),
                trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () {
                      memoire.setStringList('av_$ty $section', _perso('$ty $section')..remove(x));
                      setState(() {});
                    })),
        ],
      ]);
}

