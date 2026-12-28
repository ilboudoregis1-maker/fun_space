import 'dart:async';
import 'de_anime.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'aventure_ui.dart';
import 'sons.dart';
import 'plateau_vue.dart';
import 'sons.dart';
import 'icones.dart';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'commun.dart';
import 'contenu.dart';
import 'gages.dart';
import 'roue.dart';
import 'compte.dart';
import 'prefere.dart';
import 'dart:convert';
import 'dart:math' show Random, max, min;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _n = 24;
const _faces = '⚀⚁⚂⚃⚄⚅';
const _typesCases = ['depart', 'defi', 'bonus', 'question', 'piege', 'defi', 'rejoue', 'question', 'passe', 'defi', 'bonus', 'defi', 'piege', 'question', 'defi', 'rejoue', 'bonus', 'defi', 'passe', 'question', 'defi', 'piege', 'bonus', 'defi'];
const _emoji = {'depart': '🏁', 'defi': '🎯', 'question': '❓', 'bonus': '⭐', 'piege': '💥', 'rejoue': '🔁', 'passe': '⏭️'};
const _teinte = {'depart': Color(0xFF14B86A), 'defi': Color(0xFFF0309A), 'question': Color(0xFF3B82F6), 'bonus': Color(0xFFF5B301), 'piege': Color(0xFFE5484D), 'rejoue': Color(0xFF9D5CFF), 'passe': Color(0xFF64748B)};
const _couleurs = [Color(0xFFE5484D), Color(0xFF3B82F6), Color(0xFF14B86A), Color(0xFFF5B301), Color(0xFF9D5CFF)];
const _choixTours = [10, 15, 25, 50, 75, 100];

const _iw = 1536.0, _ih = 1024.0;
const _mapC = [1, 0, 2, 3, 4];
const _pionsXY = [[45.0, 195.0], [205.0, 350.0], [360.0, 505.0], [515.0, 660.0], [672.0, 820.0]];
const _avatarsXY = [[20.0, 203.0], [207.0, 392.0], [398.0, 582.0], [586.0, 768.0], [770.0, 955.0]];

Widget _sp(double x0, double y0, double x1, double y1, double h) {
  final w = (x1 - x0) / _iw, hh = (y1 - y0) / _ih;
  final ax = 2 * (x0 / _iw) / (1 - w) - 1;
  final ay = 2 * (y0 / _ih) / (1 - hh) - 1;
  return SizedBox(
      height: h,
      width: h * (x1 - x0) / (y1 - y0),
      child: FittedBox(
          fit: BoxFit.fill,
          child: ClipRect(
              child: Align(
                  alignment: Alignment(ax, ay),
                  widthFactor: w,
                  heightFactor: hh,
                  child: SizedBox(width: _iw, height: _ih, child: Image.asset('assets/jeu/elements.webp', fit: BoxFit.fill))))));
}

Widget _pion(int i, double h) {
  final r = _pionsXY[_mapC[i % 5]];
  return _sp(r[0], 25, r[1], 225, h);
}

Widget _avatar(int i, double h) {
  final r = _avatarsXY[_mapC[i % 5]];
  return _sp(r[0], 258, r[1], 455, h);
}

const _degrades = {
  'amis': [Color(0xFF7B2FFF), Color(0xFFF0309A)],
  'famille': [Color(0xFF14B86A), Color(0xFF0EA5B7)],
  'couple': [Color(0xFFF0309A), Color(0xFFFF6B6B)],
};
const _icones = {'amis': Icons.celebration_rounded, 'famille': Icons.family_restroom_rounded, 'couple': Icons.favorite_rounded};

Widget _ile(String mode) {
  final b = mode == 'couple' ? const [940.0, 60.0, 1500.0, 560.0] : mode == 'famille' ? const [500.0, 400.0, 1060.0, 900.0] : const [140.0, 60.0, 700.0, 560.0];
  final w = (b[2] - b[0]) / _iw, hh = (b[3] - b[1]) / _ih;
  final ax = 2 * (b[0] / _iw) / (1 - w) - 1, ay = 2 * (b[1] / _ih) / (1 - hh) - 1;
  return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(fit: StackFit.expand, children: [
        FittedBox(
            fit: BoxFit.fill,
            child: ClipRect(
                child: Align(
                    alignment: Alignment(ax, ay),
                    widthFactor: w,
                    heightFactor: hh,
                    child: SizedBox(width: _iw, height: _ih, child: Image.asset('assets/jeu/plateau.webp', fit: BoxFit.fill))))),
        DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withOpacity(0.12), Colors.black.withOpacity(0.5)]))),
      ]));
}

class _Bob extends StatefulWidget {
  final Widget child;
  final bool actif;
  const _Bob({required this.child, this.actif = false});
  @override
  State<_Bob> createState() => _BobE();
}

class _BobE extends State<_Bob> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: c,
      builder: (_, ch) => Transform.translate(offset: Offset(0, -(widget.actif ? 6.0 : 2.0) * Curves.easeInOut.transform(c.value)), child: ch),
      child: widget.child);
}

Widget _face(int n, double h) {
  final c = (n - 1) % 3, r = (n - 1) ~/ 3;
  final x = 1228.0 + c * 100, y = 318.0 + r * 100;
  return _sp(x, y, x + 85, y + 85, h);
}

const _defisAmis = [
  "Imite un animal pendant 10 secondes.",
  "Fais ton meilleur pas de danse.",
  "Chante le refrain de ta chanson préférée.",
  "Raconte une blague : si personne ne rit, tu perds ton point.",
  "Parle avec un accent étranger jusqu'à ton prochain tour.",
  "Fais 10 pompes ou 15 squats.",
  "Mime un métier, les autres devinent.",
  "Fais un compliment sincère à chaque joueur.",
  "Dis l'alphabet à l'envers le plus loin possible.",
  "Prends un selfie avec la grimace la plus drôle.",
];
const _questionsAmis = [
  "Quelle est ta plus grande honte (petite) ?",
  "Qui est le plus drôle ici et pourquoi ?",
  "Le pire cadeau que tu aies reçu ?",
  "Ton rêve le plus fou ?",
  "La chose la plus gênante qui te soit arrivée ?",
  "Si tu gagnais 1 million, tu ferais quoi en premier ?",
  "Quel super-pouvoir choisirais-tu ?",
  "Un talent caché que personne ne connaît ?",
];
const _defisFamille = [
  "Fais rire le joueur à ta gauche.",
  "Fais un câlin à la personne de ton choix.",
  "Dis merci à quelqu'un pour une chose précise.",
  "Chante une berceuse.",
  "Imite gentiment un membre de la famille.",
  "Mime ton plat préféré, les autres devinent.",
  "Dis trois qualités de la personne à ta droite.",
  "Invente une histoire de 30 secondes avec les mots soleil, vélo et gâteau.",
  "Fais le tour de la pièce comme un robot.",
  "Danse 15 secondes sur une musique chantée par les autres.",
];
const _questionsFamille = [
  "Quel est ton plat préféré fait à la maison ?",
  "Quelles ont été tes plus belles vacances ?",
  "Quelle tradition familiale aimes-tu le plus ?",
  "Qui t'a le plus appris dans la famille ?",
  "Quel métier rêvais-tu de faire enfant ?",
  "Le meilleur conseil que tu aies reçu ?",
  "Un souvenir qui te fait toujours sourire ?",
  "Ton dimanche idéal en famille ?",
];
const _defisCouple = [
  "Un geste tendre|Un câlin de 20 secondes|Un baiser sur le front",
  "Complicité|Dites-vous 3 qualités l'un de l'autre|Racontez votre premier rendez-vous",
  "Ensemble|Dansez un slow 30 secondes|Chantez un refrain ensemble",
  "Cadeau imaginaire|Offrez-vous un voyage rêvé : décrivez-le|Offrez-vous un dîner rêvé : décrivez-le",
  "Regards|Regardez-vous dans les yeux 20 secondes sans rire|Faites un selfie d'amoureux",
  "Mot doux|Écrivez-vous un mot doux à lire plus tard|Dites ce que vous admirez chez l'autre",
  "Attention|Un massage des mains d'une minute|Un compliment sincère chacun",
  "Projet à deux|Choisissez votre prochaine sortie en amoureux|Choisissez le prochain film à voir ensemble",
];
const _questionsCouple = [
  "Un week-end idéal|À la mer|À la campagne",
  "Un dîner|Cuisiner ensemble|Restaurant",
  "Un animal|Un chien|Un chat",
  "Vos vacances|Découvrir une ville|Se reposer à la plage",
  "Un soir de pluie|Film et popcorn|Jeu de société",
  "Le matin|Petit-déjeuner au lit|Balade au lever du soleil",
  "Un cadeau|Un objet qui dure|Un souvenir vécu",
  "Un projet|Apprendre quelque chose ensemble|Créer quelque chose ensemble",
];

const _regles = "🎯 Chacun lance le dé à son tour et avance sur le plateau de 24 cases.\n"
    "🏁 Départ : chaque passage compte 1 tour de plateau. Tomber pile dessus : +3 points.\n"
    "🎯 Défi : relève-le (+2 points) ou passe (−1 point).\n"
    "❓ Question : réponds honnêtement (+1 point) ou passe (−1 point).\n"
    "⭐ Bonus : +2 points et avance de 2 cases.\n"
    "💥 Piège : recule de 3 cases et perds 1 point.\n"
    "🔁 Rejoue : relance le dé.\n"
    "⏭️ Case à passer : tu passes ton prochain tour.\n"
    "🏆 La partie dure le nombre de tours de table choisi. Gagne celui qui a fait le plus de tours de plateau ; en cas d'égalité, celui qui a le plus de points.\n"
    "💞 Couple : à deux obligatoirement, un seul pion, des choix à faire ensemble. Le chef de salle valide pour vous deux.";

Map<String, dynamic> _copie(Map<String, dynamic> e) => jsonDecode(jsonEncode(e)) as Map<String, dynamic>;
int _g(Map e, String k, int i) => ((e[k] as List)[i] as num).toInt();
void _s(Map e, String k, int i, int v) => (e[k] as List)[i] = v;

void _deplacer(Map<String, dynamic> e, int i, int pas) {
  final p = _g(e, 'pos', i) + pas;
  _s(e, 'laps', i, _g(e, 'laps', i) + p ~/ _n);
  _s(e, 'pos', i, p % _n);
}

void _suivant(Map<String, dynamic> e) {
  final ns = e['noms'] as List;
  var i = (e['idx'] as num).toInt();
  for (var k = 0; k < ns.length; k++) {
    i++;
    if (i >= ns.length) {
      i = 0;
      e['tour'] = (e['tour'] as num).toInt() + 1;
    }
    if (_g(e, 'saute', i) == 1) {
      _s(e, 'saute', i, 0);
      continue;
    }
    break;
  }
  e['idx'] = i;
  e['phase'] = (e['tour'] as num).toInt() > (e['tours'] as num).toInt() ? 'fin' : 'des';
}

Offset _xy(int i) {
  final s = i ~/ 6, j = (i % 6).toDouble();
  switch (s) {
    case 0:
      return Offset(j, 0);
    case 1:
      return Offset(6, j);
    case 2:
      return Offset(6 - j, 6);
    default:
      return Offset(0, 6 - j);
  }
}

const _evDefis = <(String, int, int)>[
  ('🌊 Tu traverses la rivière à la nage', 2, 0),
  ('🧗 Tu escalades la falaise', 2, 1),
  ('🐊 Un crocodile te poursuit', 0, -2),
  ('🪤 Tu tombes dans un filet', -1, 0),
  ('🌿 Raccourci dans la jungle', 1, 3),
  ('🏹 Tu rates ta cible', 0, -1),
  ('🔥 Tu allumes un feu de camp', 1, 0),
  ('🦜 Un perroquet te guide', 1, 2),
];
const _evMystere = <(String, int, int)>[
  ('🗝️ Tu trouves une clé ancienne', 2, 0),
  ('🧙 Un sage te donne une potion', 1, 2),
  ('👻 Un fantôme te fait fuir', 0, -2),
  ('📜 Une carte au trésor', 3, 0),
  ('🌀 Un portail te téléporte', 0, 4),
  ('🦇 Des chauves-souris te sèment', -1, -1),
];

String _aventure(Map<String, dynamic> e, int i, String type, Random r) {
  final l = type == 'defi' ? _evDefis : _evMystere;
  final v = l[r.nextInt(l.length)];
  _s(e, 'pts', i, max(0, _g(e, 'pts', i) + v.$2));
  if (v.$3 > 0) {
    _deplacer(e, i, v.$3);
  } else if (v.$3 < 0) {
    _s(e, 'pos', i, max(0, _g(e, 'pos', i) + v.$3));
  }
  final g = v.$2 > 0 ? ' (+${v.$2} pts)' : v.$2 < 0 ? ' (${v.$2} pt)' : '';
  final m = v.$3 > 0 ? ' · +${v.$3} cases' : v.$3 < 0 ? ' · ${v.$3} cases' : '';
  return '${v.$1}$g$m';
}

const _evD = <List<Object>>[
  ['🌉', 'PONT SUSPENDU', 'Les planches craquent sous tes pieds. Que fais-tu ?', 'Traverser en courant', 'Contourner', 60, 3, 2, 'Tu bondis de planche en planche !', -1, -2, 'Une planche cède, tu tombes !', 1, 0, 'Tu contournes sans risque.'],
  ['🐊', 'RIVIÈRE AUX CROCODILES', 'Un crocodile guette sur la rive.', 'Tenter la traversée', 'Attendre sur la berge', 55, 3, 1, 'Tu traverses sans un bruit !', -1, -2, 'Il te poursuit, tu recules !', 1, 0, 'Tu patientes en sécurité.'],
  ['🧗', 'FALAISE VERTICALE', 'La falaise est raide mais le sommet brille.', 'Escalader', 'Prendre le sentier', 50, 3, 3, 'Tu atteins le sommet !', 0, -3, 'Tu glisses, retour en bas !', 1, 1, 'Le sentier est long mais sûr.'],
  ['🔥', 'FORÊT EN FEU', 'Un incendie menace la forêt.', 'Éteindre le feu', 'Fuir vers l’ouest', 65, 2, 1, 'Tu sauves la forêt, bravo !', -1, 0, 'Les flammes te repoussent !', 0, 1, 'Tu fuis à toute vitesse.'],
  ['🏹', 'CIBLE DES ANCIENS', 'Une cible magique s’illumine devant toi.', 'Tirer à l’arc', 'Garder ta flèche', 45, 4, 0, 'En plein dans le mille !', 0, -1, 'Ta flèche part trop loin.', 1, 0, 'Tu gardes ta flèche.'],
];
const _evM = <List<Object>>[
  ['🗝️', 'COFFRE VERROUILLÉ', 'Un vieux coffre brille dans l’ombre.', 'Forcer la serrure', 'Chercher la clé', 50, 4, 0, 'Le coffre s’ouvre sur de l’or !', -1, 0, 'Piégé ! Il explose.', 2, 0, 'Tu trouves une clé cachée.'],
  ['🌀', 'PORTAIL INSTABLE', 'Un portail tourbillonne devant toi.', 'Entrer dedans', 'Le contourner', 55, 0, 4, 'Il te téléporte en avant !', 0, -3, 'Il te renvoie en arrière !', 1, 0, 'Tu gardes tes distances.'],
  ['🧙', 'SAGE MYSTÉRIEUX', 'Un sage te tend deux fioles.', 'Boire la bleue', 'Boire la rouge', 60, 3, 1, 'Une force magique t’envahit !', -1, -1, 'Elle est amère… tu ralentis.', 2, 2, 'La rouge te pousse en avant !'],
  ['👻', 'MANOIR HANTÉ', 'Des chuchotements sortent du manoir.', 'Entrer', 'Fuir', 45, 4, 0, 'Tu trouves un trésor oublié !', -1, -2, 'Un fantôme te fait fuir !', 0, 1, 'Tu files sans te retourner.'],
  ['📜', 'CARTE DU TRÉSOR', 'Une carte déchirée indique deux chemins.', 'Suivre la croix rouge', 'Suivre la rivière', 50, 3, 2, 'Tu déterres un trésor !', 0, -2, 'C’était un faux chemin !', 2, 0, 'Tu ramasses des pièces.'],
];

class PagePlateau extends StatefulWidget {
  final String? code; // en ligne
  final List<String>? locaux; // un seul téléphone
  const PagePlateau({super.key, this.code, this.locaux});
  @override
  State<PagePlateau> createState() => _PlateauEtat();
}

class _PlateauEtat extends State<PagePlateau> {
  dynamic _sec;
  DateTime _dernierSec = DateTime(2000);
  bool _imm = false;
  int? _jetVu;
  bool _roule = false;
  Timer? _tmRoule;

  @override
  void deactivate() {
    _sec?.cancel();
    _sec = null;
    _imm = false;
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.deactivate();
  }

  void _ecouter() {
    _sec ??= accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval).listen((ev) {
      final m = sqrt(ev.x * ev.x + ev.y * ev.y + ev.z * ev.z);
      if (m > 25 && mounted && monTour && phase == 'des' && DateTime.now().difference(_dernierSec).inMilliseconds > 1500) {
        _dernierSec = DateTime.now();
        HapticFeedback.mediumImpact();
        lancerDe();
      }
    }, onError: (_) {});
  }

  Widget? _evenement() {
    final c = etat['carte'] as Map?;
    if (phase != 'carte' || c == null || c['ev'] == null) return null;
    final liste = c['k'] == 'defi' ? _evD : _evM;
    final ev = liste[(c['ev'] as num).toInt() % liste.length];
    return EvenementVue(
        key: ValueKey('ev${etat['tour']}${etat['idx']}'),
        icone: ev[0] as String,
        titre: ev[1] as String,
        question: ev[2] as String,
        a: ev[3] as String,
        b: ev[4] as String,
        risque: ev[5] as int,
        joueur: '$actif',
        mien: monTour,
        defi: c['k'] == 'defi',
        onChoix: choisirEv);
  }


  final _r = Random();
  RealtimeChannel? canal;
  bool connecte = false;
  List<String> presents = [];
  final recherche = TextEditingController();
  List<Map<String, dynamic>> amis = [];
  Map<String, dynamic> etat = {'v': 0, 'phase': 'salon', 'mode': 'amis', 'tours': 25};

  Map<String, dynamic> _vu = {};

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    try {
      _sonsJeu();
    } catch (_) {}
  }

  void _sonsJeu() {
    final e = etat;
    final ph = '${e['phase']}';
    final de = (e['de'] as num?)?.toInt() ?? 0;
    final pos = '${e['pos']}';
    final info = '${e['info'] ?? ''}';
    final carte = e['carte'] as Map?;
    var tp = 0;
    if (e['pts'] is List) {
      for (final x in e['pts'] as List) {
        tp += (x as num).toInt();
      }
    }
    final v = _vu;
    _vu = {'ph': ph, 'de': de, 'pos': pos, 'tp': tp};
    if (v.isEmpty || v['ph'] == 'salon' || ph == 'salon') return;
    final bouge = pos != v['pos'] || (de > 0 && de != v['de']);
    if (bouge) {
      jouerSon('de');
      Future.delayed(const Duration(milliseconds: 550), () => jouerSon('pas'));
      Future.delayed(const Duration(milliseconds: 1150), () {
        if (ph == 'fin') {
          jouerSon('victoire');
        } else if (carte != null && ph == 'carte') {
          jouerSon(mode == 'couple' ? 'coeur' : (carte['k'] == 'defi' ? 'defi' : 'question'));
        } else if (info.contains('💥')) {
          jouerSon('piege');
        } else if (info.contains('⭐') || info.contains('🏁')) {
          jouerSon('bonus');
        } else if (info.contains('🔁')) {
          jouerSon('rejoue');
        } else if (info.contains('⏭')) {
          jouerSon('passe');
        }
      });
    } else if (ph == 'fin' && v['ph'] != 'fin') {
      jouerSon('victoire');
    } else if (tp > (v['tp'] as int)) {
      jouerSon('gagne');
    } else if (tp < (v['tp'] as int)) {
      jouerSon('piege');
    }
  }

  bool get enLigne => widget.code != null;
  String get moi => pseudo.value;
  late final List<String> _locaux = [...?widget.locaux];
  final nomLocal = TextEditingController();
  List<String> get joueursSalon => enLigne ? presents.take(5).toList() : _locaux;
  bool get chef => !enLigne || (presents.isNotEmpty && presents.first == moi);
  String get phase => etat['phase'] as String;
  String get mode => etat['mode'] as String;
  int get tours => (etat['tours'] as num).toInt();
  int get tour => (etat['tour'] as num?)?.toInt() ?? 1;
  int get idx => (etat['idx'] as num?)?.toInt() ?? 0;
  List get noms => (etat['noms'] as List?) ?? const [];
  String get actif => noms.isEmpty ? '' : '${noms[idx % noms.length]}';
  bool get monTour => !enLigne || (mode == 'couple' ? chef : actif == moi);
  int _gi(String k, int i) => ((etat[k] as List)[i] as num).toInt();

  @override
  void initState() {
    super.initState();
    if (enLigne) {
      connecter();
      chercher('');
    }
  }

  @override
  void dispose() {
    _tmRoule?.cancel();
    canal?.unsubscribe();
    recherche.dispose();
    nomLocal.dispose();
    super.dispose();
  }

  void connecter() {
    final c = base.channel('plateau-${widget.code}');
    canal = c;
    Timer.periodic(const Duration(seconds: 4), (tm) {
      if (!mounted || canal != c) {
        tm.cancel();
      } else if (connecte && (etat['v'] as num) > 0) {
        envoyer();
      }
    });
    final arrivee = DateTime.now().millisecondsSinceEpoch;
    c.onBroadcast(
        event: 'etat',
        callback: (p) {
          final brut = p['payload'] is Map ? p['payload'] as Map : p;
          final e = Map<String, dynamic>.from(brut);
          if (mounted && e['v'] is num && (e['v'] as num) > (etat['v'] as num)) setState(() => etat = e);
        }).onPresenceSync((_) {
      final l = <Map<String, dynamic>>[
        for (final s in c.presenceState())
          for (final p in s.presences) p.payload
      ]..sort((a, b) => (a['t'] as num).compareTo(b['t'] as num));
      final liste = {for (final p in l) p['nom'] as String}.toList();
      final nouveau = liste.any((x) => !presents.contains(x));
      if (!mounted) return;
      setState(() => presents = liste);
      if (nouveau && chef && (etat['v'] as num) > 0) envoyer();
    }).subscribe((status, [erreur]) async {
      if (!mounted) return;
      final ok = status == RealtimeSubscribeStatus.subscribed;
      setState(() => connecte = ok);
      if (ok) await c.track({'nom': moi, 't': arrivee});
    });
  }

  void envoyer() => canal?.sendBroadcastMessage(event: 'etat', payload: etat);

  void pousser(Map<String, dynamic> e) {
    e['v'] = (etat['v'] as num).toInt() + 1;
    setState(() => etat = e);
    envoyer();
  }

  void reglage(String k, dynamic v) {
    if (!chef) return;
    final e = _copie(etat);
    e[k] = v;
    pousser(e);
  }

  Future<void> chercher(String q) async {
    try {
      final moiId = base.auth.currentUser?.id ?? '';
      var req = base.from('fs_profiles').select('id,pseudo,cache').neq('id', moiId);
      if (q.trim().isNotEmpty) req = req.ilike('pseudo', '%${q.trim()}%');
      final r = await req.order('pseudo').limit(20);
      if (!mounted) return;
      setState(() => amis = [for (final m in r) Map<String, dynamic>.from(m)].where((m) => m['cache'] != true).toList());
    } catch (_) {}
  }

  Future<void> inviter(Map<String, dynamic> a) async {
    final uid = base.auth.currentUser?.id;
    if (uid == null) {
      message(t('Connecte-toi pour inviter', 'Sign in to invite'));
      return;
    }
    try {
      await base.from('fs_messages').insert({
        'sender_id': uid,
        'receiver_id': a['id'],
        'sender_name': moi,
        'receiver_name': a['pseudo'],
        'content': '🎲 Rejoins ma partie de Tour de Défis ! Code : ${widget.code}',
      });
      message(t('Invitation envoyée à ${a['pseudo']}', 'Invitation sent to ${a['pseudo']}'));
    } catch (_) {
      message(t('Envoi impossible', 'Could not send'));
    }
  }

  void ajouterLocal() {
    final x = nomLocal.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (x.isEmpty) return;
    if (_locaux.length >= 5) {
      message(t('5 joueurs maximum', '5 players max'));
      return;
    }
    if (_locaux.any((n) => n.toLowerCase() == x.toLowerCase())) {
      message(t('Ce nom existe déjà', 'This name already exists'));
      return;
    }
    setState(() => _locaux.add(x.length > 20 ? x.substring(0, 20) : x));
    nomLocal.clear();
  }

  void lancerPartie() {
    final js = joueursSalon;
    final couple = mode == 'couple';
    if (couple ? js.length != 2 : js.length < 2) {
      message(couple ? t('Le mode Couple se joue à deux exactement', 'Couple mode needs exactly 2 players') : t('Il faut au moins 2 joueurs', 'At least 2 players'));
      return;
    }
    final e = _copie(etat);
    final liste = couple ? ['${js[0]} & ${js[1]}'] : [...js];
    e['equipe'] = couple ? js : <String>[];
    e['noms'] = liste;
    e['sexes'] = {for (var k = 0; k < js.length; k++) js[k]: _sexeDe(js[k], k)};
    e['pos'] = List<int>.filled(liste.length, 0);
    e['laps'] = List<int>.filled(liste.length, 0);
    e['pts'] = List<int>.filled(liste.length, 0);
    e['saute'] = List<int>.filled(liste.length, 0);
    e['idx'] = 0;
    e['tour'] = 1;
    e['de'] = 0;
    e['carte'] = null;
    e['info'] = "C'est parti !";
    e['phase'] = 'des';
    pousser(e);
  }

  Map<String, dynamic> tirer(String type) {
    final defi = type == 'defi';
    final List<String> l = mode == 'famille'
        ? (defi ? _defisFamille : _questionsFamille)
        : mode == 'couple'
            ? (defi ? _defisCouple : _questionsCouple)
            : (defi ? _defisAmis : _questionsAmis);
    final p = l[_r.nextInt(l.length)].split('|');
    return {'k': type, 'texte': p[0], 'ch': p.length > 2 ? [p[1], p[2]] : null, 'sel': -1};
  }

  void lancerDe() {
    if (!monTour || phase != 'des') return;
    final e = _copie(etat);
    final i = (e['idx'] as num).toInt();
    final d = _r.nextInt(6) + 1;
    e['de'] = d;
    e['jet'] = ((e['jet'] as num?)?.toInt() ?? 0) + 1;
    final nom = '${(e['noms'] as List)[i]}';
    _deplacer(e, i, d);
    final type = _typesCases[_g(e, 'pos', i)];
    var info = '$nom : $d';
    switch (type) {
      case 'depart':
        _s(e, 'pts', i, _g(e, 'pts', i) + 3);
        info += ' · 🏁 Départ pile : +3 points';
        break;
      case 'bonus':
        _s(e, 'pts', i, _g(e, 'pts', i) + 2);
        _deplacer(e, i, 2);
        info += ' · ⭐ Bonus : +2 points et 2 cases en avant';
        break;
      case 'piege':
        _s(e, 'pos', i, max(0, _g(e, 'pos', i) - 3));
        _s(e, 'pts', i, max(0, _g(e, 'pts', i) - 1));
        info += ' · 💥 Piège : recule de 3 cases';
        break;
      case 'rejoue':
        info += ' · 🔁 Rejoue !';
        break;
      case 'passe':
        _s(e, 'saute', i, 1);
        info += ' · ⏭️ Passera son prochain tour';
        break;
      default:
        info += type == 'defi' ? ' · 🎯 Défi !' : ' · ❓ Question !';
    }
    e['info'] = info;
    if (type == 'defi' || type == 'question') {
      e['phase'] = 'carte';
      e['carte'] = {'k': type, 'ev': _r.nextInt(type == 'defi' ? _evD.length : _evM.length), 'sel': -1};
    } else if (type == 'rejoue') {
      e['phase'] = 'des';
    } else {
      _suivant(e);
    }
    pousser(e);
  }

  void choisir(int k) {
    if (!monTour || phase != 'carte') return;
    final e = _copie(etat);
    (e['carte'] as Map)['sel'] = k;
    pousser(e);
  }

  void choisirEv(int k) {
    if (!monTour || phase != 'carte') return;
    final e = _copie(etat);
    final i = idx;
    final c = e['carte'] as Map?;
    if (c == null || c['ev'] == null) return;
    final liste = c['k'] == 'defi' ? _evD : _evM;
    final ev = liste[(c['ev'] as num).toInt() % liste.length];
    var pts = ev[12] as int;
    var pas = ev[13] as int;
    var txt = ev[14] as String;
    var pref = '🛡️';
    if (k == 0) {
      final ok = _r.nextInt(100) < (ev[5] as int);
      pts = (ok ? ev[6] : ev[9]) as int;
      pas = (ok ? ev[7] : ev[10]) as int;
      txt = (ok ? ev[8] : ev[11]) as String;
      pref = ok ? '✅' : '💥';
    }
    jouerSon(pts > 0 ? 'bonus' : (pts < 0 || pas < 0) ? 'piege' : 'pas');
    _s(e, 'pts', i, max(0, _g(e, 'pts', i) + pts));
    if (pas > 0) {
      _deplacer(e, i, pas);
    } else if (pas < 0) {
      _s(e, 'pos', i, max(0, _g(e, 'pos', i) + pas));
    }
    final sg = pts > 0 ? '+' : '';
    final sp = pas > 0 ? '+' : '';
    final dep = pas != 0 ? ' · $sp$pas cases' : '';
    e['info'] = '$pref ${noms[i]} : $txt ($sg$pts pt$dep)';
    e['carte'] = null;
    _suivant(e);
    pousser(e);
  }

  void terminerCarte(bool fait) {
    if (!monTour || phase != 'carte') return;
    final e = _copie(etat);
    final i = idx;
    final c = e['carte'] as Map;
    final gain = c['k'] == 'defi' ? 2 : 1;
    _s(e, 'pts', i, fait ? _g(e, 'pts', i) + gain : max(0, _g(e, 'pts', i) - 1));
    e['info'] = fait ? '✅ ${noms[i]} : +$gain' : '⏭️ ${noms[i]} passe (−1)';
    e['carte'] = null;
    _suivant(e);
    pousser(e);
  }

  void sauterAbsent() {
    final e = _copie(etat);
    e['info'] = '$actif est absent : on passe';
    e['carte'] = null;
    _suivant(e);
    pousser(e);
  }

  void rejouer() {
    if (!chef) return;
    final e = _copie(etat);
    e['phase'] = 'salon';
    pousser(e);
  }

  void regles(BuildContext context) => showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
          title: Text(t('Règles', 'Rules')),
          content: const SingleChildScrollView(child: Text(_regles)),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))]));

  @override
  Widget build(BuildContext context) {
    final immersif = phase != 'salon';
    if (immersif != _imm) {
      _imm = immersif;
      SystemChrome.setEnabledSystemUIMode(immersif ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge);
    }
    if (!immersif) {
      return Scaffold(
          backgroundColor: fond,
          appBar: AppBar(
              backgroundColor: Colors.transparent,
              scrolledUnderElevation: 0,
              centerTitle: true,
              title: Text(enLigne ? 'Tour de Défis · ${widget.code}' : 'Tour de Défis', style: const TextStyle(fontWeight: FontWeight.w900)),
              actions: [IconButton(tooltip: t('Règles', 'Rules'), icon: const Icon(Icons.menu_book_rounded), onPressed: () => regles(context))]),
          body: DecoratedBox(
              decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [fond, Color.lerp(fond, _degrades[mode]![0], sombre.value ? 0.22 : 0.10)!])),
              child: SafeArea(child: salon(context))));
    }
    _ecouter();
    final jet = (etat['jet'] as num?)?.toInt() ?? 0;
    if (_jetVu == null || jet < _jetVu!) {
      _jetVu = jet;
    } else if (jet > _jetVu!) {
      _jetVu = jet;
      _roule = true;
      _tmRoule?.cancel();
      _tmRoule = Timer(const Duration(milliseconds: 1500), () {
        if (mounted) setState(() => _roule = false);
      });
    }
    final ov = _roule ? null : _evenement();
    return Scaffold(
        backgroundColor: fond,
        body: Stack(children: [
          const Positioned.fill(child: FondAventure()),
          Positioned.fill(child: jeu(context)),
          if (ov != null) Positioned.fill(child: ov),
        ]));
  }

  Widget salon(BuildContext context) {
    final js = joueursSalon;
    final couple = mode == 'couple';
    final pret = couple ? js.length == 2 : js.length >= 2;
    const modes = [
      ['amis', 'Amis', 'Défis fous et questions cash entre potes. Chacun joue pour soi.'],
      ['famille', 'Famille', 'Défis doux et souvenirs partagés, pour tous les âges. Chacun joue pour soi.'],
      ['couple', 'Couple', 'À deux obligatoirement : un seul pion, des choix à faire ensemble.'],
    ];
    final desc = modes.firstWhere((m) => m[0] == mode)[2];
    final deg = _degrades[mode]!;
    final w = MediaQuery.of(context).size.width;
    final col3 = (w - 32 - 20) / 3;
    final etiquettes = <int, String>{
      10: t('Express', 'Express'),
      15: t('Rapide', 'Quick'),
      25: t('Classique', 'Classic'),
      50: t('Long', 'Long'),
      75: t('Marathon', 'Marathon'),
      100: t('Épique', 'Epic'),
    };

    Widget titreSection(IconData ic, String s, {Widget? droite}) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 24, 2, 12),
        child: Row(children: [
          Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(11), gradient: LinearGradient(colors: deg)),
              child: Icon(ic, color: Colors.white, size: 19)),
          const SizedBox(width: 10),
          Expanded(child: Text(s, style: TextStyle(color: clair, fontSize: 18, fontWeight: FontWeight.w900))),
          if (droite != null) droite,
        ]));

    final hero = Apparait(Container(
        height: 190,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: deg[0].withOpacity(0.35), blurRadius: 22, offset: const Offset(0, 10))]),
        child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(fit: StackFit.expand, children: [
              Image.asset('assets/jeu/plateau.webp', fit: BoxFit.cover),
              DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withOpacity(0.05), deg[0].withOpacity(0.88)]))),
              Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Expanded(
                        child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.22), borderRadius: BorderRadius.circular(20)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(enLigne ? Icons.wifi_rounded : Icons.phone_android_rounded, color: Colors.white, size: 14),
                            const SizedBox(width: 6),
                            Text(enLigne ? t('En ligne', 'Online') : t('Local', 'Local'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
                          ])),
                      const SizedBox(height: 8),
                      const Text('Tour de Défis', style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: 0.5, shadows: [Shadow(color: Colors.black54, blurRadius: 10)])),
                      Text(t('Choisis ton style, ta durée et tes joueurs', 'Pick your style, length and players'), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 13, shadows: [Shadow(color: Colors.black54, blurRadius: 6)])),
                    ])),
                    if (couple) Flotte(_sp(490, 495, 950, 985, 100)),
                    Flotte(enLigne ? _sp(975, 590, 1260, 985, 110) : _sp(1265, 575, 1520, 985, 110)),
                  ])),
            ]))));

    final codeCarte = Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: deg), borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: deg[0].withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 8))]),
        child: Row(children: [
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t('CODE DE LA SALLE', 'ROOM CODE'), style: const TextStyle(color: Colors.white70, letterSpacing: 2, fontSize: 12)),
            Text('${widget.code}', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800, letterSpacing: 8)),
            Text(connecte ? t('Connecté', 'Connected') : t('Connexion…', 'Connecting…'), style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ])),
          IconButton(
              tooltip: t('Copier le code', 'Copy code'),
              icon: const Icon(Icons.copy_rounded, color: Colors.white),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: widget.code!));
                message(t('Code copié', 'Code copied'));
              }),
        ]));

    Widget carteMode(List<String> m) {
      final sel = mode == m[0];
      final d = _degrades[m[0]]!;
      return Expanded(
          child: GestureDetector(
              onTap: chef
                  ? () {
                      HapticFeedback.selectionClick();
                      reglage('mode', m[0]);
                    }
                  : null,
              child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  transform: Matrix4.identity()..scale(sel ? 1.0 : 0.96),
                  transformAlignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                      gradient: sel ? LinearGradient(colors: d, begin: Alignment.topLeft, end: Alignment.bottomRight) : null,
                      color: sel ? null : surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: sel ? Colors.white : d[0].withOpacity(0.25), width: 2),
                      boxShadow: [BoxShadow(color: d[0].withOpacity(sel ? 0.4 : 0.06), blurRadius: sel ? 18 : 6, offset: const Offset(0, 6))]),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    AnimatedScale(scale: sel ? 1.15 : 1.0, duration: const Duration(milliseconds: 260), curve: Curves.easeOutBack, child: Icon(_icones[m[0]], size: 34, color: sel ? Colors.white : d[0])),
                    const SizedBox(height: 8),
                    FittedBox(fit: BoxFit.scaleDown, child: Text(m[1], maxLines: 1, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: sel ? Colors.white : clair))),
                  ]))));
    }

    final descCarte = AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(a), child: c)),
        child: Container(
            key: ValueKey(mode),
            width: double.infinity,
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: deg[0].withOpacity(0.10), borderRadius: BorderRadius.circular(18), border: Border.all(color: deg[0].withOpacity(0.25))),
            child: Row(children: [
              Icon(_icones[mode], color: deg[0], size: 22),
              const SizedBox(width: 10),
              Expanded(child: Text(desc, style: TextStyle(color: clair, fontSize: 13.5, height: 1.35))),
            ])));

    Widget carteTours(int n) {
      final sel = tours == n;
      return GestureDetector(
          onTap: chef
              ? () {
                  HapticFeedback.selectionClick();
                  reglage('tours', n);
                }
              : null,
          child: AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              width: col3,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                  gradient: sel ? LinearGradient(colors: deg, begin: Alignment.topLeft, end: Alignment.bottomRight) : null,
                  color: sel ? null : surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: sel ? Colors.white : deg[0].withOpacity(0.22), width: 2),
                  boxShadow: sel ? [BoxShadow(color: deg[0].withOpacity(0.38), blurRadius: 14, offset: const Offset(0, 6))] : []),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('$n', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: sel ? Colors.white : clair, height: 1.05)),
                Text(t('tours', 'rounds'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: sel ? Colors.white70 : doux)),
                const SizedBox(height: 4),
                Text(etiquettes[n] ?? '', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: sel ? Colors.white : deg[0])),
              ])));
    }

    final places = Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < 5; i++)
        AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.only(left: 5),
            width: i < js.length ? 14 : 10,
            height: 10,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(5), color: i < js.length ? deg[0] : deg[0].withOpacity(0.18))),
    ]);

    Widget ligneJoueur(int i) {
      final sx = _sexeDe(js[i], i);
      final peutSexe = !enLigne || chef;
      final cc = _couleurs[i % 5];
      Widget bouton(String v, IconData ic, Color c) {
        final on = sx == v;
        return GestureDetector(
            onTap: peutSexe
                ? () {
                    HapticFeedback.selectionClick();
                    setState(() => _sexes[js[i]] = v);
                  }
                : null,
            child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 40,
                height: 40,
                decoration: BoxDecoration(shape: BoxShape.circle, color: on ? c : c.withOpacity(0.10)),
                child: Icon(ic, size: 22, color: on ? Colors.white : c)));
      }

      return Apparait(Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
          decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: cc.withOpacity(0.35), width: 1.5), boxShadow: [BoxShadow(color: cc.withOpacity(0.10), blurRadius: 10, offset: const Offset(0, 4))]),
          child: Row(children: [
            avN(js[i], i, 44),
            const SizedBox(width: 10),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(js[i], overflow: TextOverflow.ellipsis, style: TextStyle(color: clair, fontWeight: FontWeight.w800, fontSize: 15.5)),
              Text(enLigne && i == 0 ? t('Chef de salle', 'Host') : '${t('Joueur', 'Player')} ${i + 1}', style: TextStyle(color: doux, fontSize: 12)),
            ])),
            bouton('h', Icons.male_rounded, const Color(0xFF3B82F6)),
            const SizedBox(width: 6),
            bouton('f', Icons.female_rounded, const Color(0xFFF0309A)),
            if (!enLigne) IconButton(visualDensity: VisualDensity.compact, icon: Icon(Icons.close_rounded, color: doux), onPressed: () => setState(() => _locaux.removeAt(i))),
          ])));
    }

    final vide = Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: deg[0].withOpacity(0.3), width: 1.5), color: deg[0].withOpacity(0.05)),
        child: Column(children: [
          Flotte(Icon(Icons.group_add_rounded, size: 40, color: deg[0])),
          const SizedBox(height: 8),
          Text(t('Ajoute au moins 2 joueurs pour commencer', 'Add at least 2 players to start'), textAlign: TextAlign.center, style: TextStyle(color: doux, fontSize: 13.5)),
        ]));

    final ajout = Container(
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.fromLTRB(18, 4, 6, 4),
        decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(32), border: Border.all(color: deg[0].withOpacity(0.3), width: 1.5)),
        child: Row(children: [
          Expanded(
              child: TextField(
                  controller: nomLocal,
                  textCapitalization: TextCapitalization.words,
                  onSubmitted: (_) => ajouterLocal(),
                  style: TextStyle(color: clair, fontSize: 15.5),
                  decoration: InputDecoration(border: InputBorder.none, hintText: t('Écris le nom du joueur…', 'Type the player name…'), hintStyle: TextStyle(color: doux)))),
          GestureDetector(
              onTap: ajouterLocal,
              child: Container(width: 46, height: 46, decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: deg)), child: const Icon(Icons.add_rounded, color: Colors.white, size: 28))),
        ]));

    final lancer = chef
        ? AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: pret ? LinearGradient(colors: deg, begin: Alignment.topLeft, end: Alignment.bottomRight) : null,
                color: pret ? null : doux.withOpacity(0.22),
                boxShadow: pret ? [BoxShadow(color: deg[0].withOpacity(0.45), blurRadius: 20, offset: const Offset(0, 8))] : []),
            child: Material(
                color: Colors.transparent,
                child: InkWell(
                    borderRadius: BorderRadius.circular(28),
                    onTap: pret
                        ? () {
                            HapticFeedback.mediumImpact();
                            lancerPartie();
                          }
                        : null,
                    child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.play_arrow_rounded, color: pret ? Colors.white : doux, size: 30),
                          const SizedBox(width: 8),
                          Text(t('Lancer la partie', 'Start the game'), style: TextStyle(color: pret ? Colors.white : doux, fontSize: 19, fontWeight: FontWeight.w900)),
                        ])))))
        : Center(child: Text(t('En attente du chef de salle…', 'Waiting for the host…'), style: TextStyle(color: doux, fontStyle: FontStyle.italic)));

    return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
      hero,
      if (enLigne) ...[const SizedBox(height: 14), codeCarte],
      titreSection(Icons.celebration_rounded, t('Mode de jeu', 'Game mode')),
      Row(children: [
        for (var i = 0; i < modes.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          carteMode(modes[i]),
        ],
      ]),
      descCarte,
      titreSection(Icons.timer_rounded, t('Durée', 'Length')),
      Wrap(spacing: 10, runSpacing: 10, children: [for (final n in _choixTours) carteTours(n)]),
      titreSection(Icons.groups_rounded, '${t('Joueurs', 'Players')} (${js.length}/5)', droite: places),
      if (js.isEmpty) vide,
      for (var i = 0; i < js.length; i++) ligneJoueur(i),
      if (js.isNotEmpty)
        Padding(
            padding: const EdgeInsets.fromLTRB(4, 2, 4, 4),
            child: Text(t('Touche ♂ ou ♀ pour choisir le personnage de chaque joueur.', 'Tap ♂ or ♀ to pick each player’s character.'), style: TextStyle(color: doux, fontSize: 12))),
      if (!enLigne) ajout,
      if (couple)
        Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: deg[0].withOpacity(0.10), borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              Icon(Icons.favorite_rounded, color: deg[0], size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(t('Le mode Couple se joue à deux exactement.', 'Couple mode needs exactly 2 players.'), style: TextStyle(color: clair, fontSize: 13))),
            ])),
      const SizedBox(height: 24),
      lancer,
      if (chef && !pret)
        Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Center(child: Text(couple ? t('Il faut exactement 2 joueurs', 'Exactly 2 players needed') : t('Il faut au moins 2 joueurs', 'At least 2 players needed'), style: TextStyle(color: doux, fontSize: 12.5)))),
      if (enLigne) ...[
        titreSection(Icons.person_add_alt_1_rounded, t('Inviter un ami', 'Invite a friend')),
        Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(28), border: Border.all(color: deg[0].withOpacity(0.3), width: 1.5)),
            child: TextField(
                controller: recherche,
                onChanged: chercher,
                style: TextStyle(color: clair),
                decoration: InputDecoration(border: InputBorder.none, icon: Icon(Icons.search_rounded, color: doux), hintText: t('Rechercher un nom…', 'Search a name…'), hintStyle: TextStyle(color: doux)))),
        const SizedBox(height: 6),
        for (final a in amis)
          ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(backgroundColor: deg[0], child: Text('${a['pseudo']}'.isEmpty ? '?' : '${a['pseudo']}'[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
              title: Text('${a['pseudo']}', style: TextStyle(color: clair, fontWeight: FontWeight.w700)),
              trailing: FilledButton.tonal(onPressed: () => inviter(a), child: Text(t('Inviter', 'Invite')))),
      ],
    ]);
  }

  final Map<String, String> _sexes = {};
  String _sexeDe(String nom, int i) {
    final m = etat['sexes'];
    if (m is Map && m[nom] != null) return '${m[nom]}';
    return _sexes[nom] ?? (i % 2 == 0 ? 'h' : 'f');
  }
  Widget avN(String nom, int i, double h) {
    if (nom.contains(' & ')) return _sp(490, 495, 950, 985, h);
    final f = _sexeDe(nom, i) == 'f';
    final k = f ? const [1, 3][i % 2] : const [0, 2, 4][i % 3];
    final r = _avatarsXY[k];
    return _sp(r[0], 258, r[1], 455, h);
  }

  Widget jeu(BuildContext context) {
    final de = (etat['de'] as num?)?.toInt() ?? 0;
    final ordre = List<int>.generate(noms.length, (i) => i)
      ..sort((a, b) {
        final c = _gi('laps', b).compareTo(_gi('laps', a));
        return c != 0 ? c : _gi('pts', b).compareTo(_gi('pts', a));
      });
    final ombre = [Shadow(blurRadius: 8, color: Colors.black.withOpacity(0.8))];
    final plateau = PlateauVue(
      types: _typesCases,
      pos: [for (var p = 0; p < noms.length; p++) _gi('pos', p)],
      idx: idx,
      fin: phase == 'fin',
      fond: _ile(mode),
      retard: _roule ? const Duration(milliseconds: 1250) : Duration.zero,
      pion: (p, s) => _Bob(actif: p == idx, child: Container(decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: _couleurs[p % 5].withOpacity(0.9), blurRadius: 12, spreadRadius: 1)]), child: avN('${noms[p]}', p, s))),
      centre: Center(
          child: FittedBox(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(t('TOUR', 'ROUND'), style: TextStyle(color: Colors.white, letterSpacing: 4, fontSize: 12, shadows: ombre)),
        Text('${min(tour, tours)} / $tours', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, shadows: ombre)),
        DeAnime(valeur: de, jet: (etat['jet'] as num?)?.toInt() ?? 0, taille: 58),
      ]))),
    );
    final entete = Column(mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => Navigator.pop(context)),
        Expanded(child: Text(enLigne ? 'Tour de Défis · ${widget.code}' : 'Tour de Défis', textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: TextStyle(color: clair, fontWeight: FontWeight.w800, letterSpacing: 1))),
        IconButton(tooltip: t('Légende', 'Legend'), icon: const Icon(Icons.map_rounded), onPressed: () => ouvrirLegende(context)),
        IconButton(tooltip: t('Règles', 'Rules'), icon: const Icon(Icons.menu_book_rounded), onPressed: () => regles(context)),
      ]),
      SizedBox(
          height: 50,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 8), children: [
            for (final i in ordre)
              AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
                  padding: const EdgeInsets.fromLTRB(6, 3, 12, 3),
                  decoration: BoxDecoration(
                      color: i == idx && phase != 'fin' ? Color.lerp(surface, _couleurs[i % 5], 0.14) : surface,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: i == idx && phase != 'fin' ? _couleurs[i % 5] : _couleurs[i % 5].withOpacity(0.25), width: 2),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6, offset: const Offset(0, 2))]),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    avN('${noms[i]}', i, 30),
                    const SizedBox(width: 6),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('${noms[i]}', style: TextStyle(color: clair, fontWeight: FontWeight.w800, fontSize: 12)),
                      Text('${_gi('pts', i)}   ${_gi('laps', i)}', style: TextStyle(color: doux, fontSize: 11)),
                    ]),
                  ])),
          ])),
    ]);
    Widget boite(Widget enfant, {double? maxH}) => GestureDetector(
        onHorizontalDragEnd: (d) {
          if ((d.primaryVelocity ?? 0).abs() > 700 && monTour && phase == 'des') lancerDe();
        },
        child: Container(
            constraints: maxH == null ? null : BoxConstraints(maxHeight: maxH),
            decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(26), border: Border.all(color: accent.withOpacity(0.35), width: 1.5), boxShadow: [BoxShadow(color: const Color(0xFF7B2FFF).withOpacity(0.18), blurRadius: 18, offset: const Offset(0, 6))]),
            child: SingleChildScrollView(padding: const EdgeInsets.all(8), child: enfant)));
    return SafeArea(
        child: LayoutBuilder(builder: (ctx, bc) {
      final large = bc.maxWidth >= 600 && bc.maxWidth > bc.maxHeight * 1.1;
      if (large) {
        // paysage / tablette : plateau à gauche, panneau à droite
        return Column(children: [
          entete,
          Expanded(
              child: Row(children: [
            Expanded(child: Padding(padding: const EdgeInsets.all(6), child: plateau)),
            SizedBox(width: min(380.0, bc.maxWidth * 0.38), child: Padding(padding: const EdgeInsets.fromLTRB(0, 6, 12, 12), child: Align(alignment: Alignment.center, child: boite(panneau(context), maxH: bc.maxHeight * 0.8)))),
          ])),
        ]);
      }
      // portrait : plateau entier au centre, panneau fixe en bas (le plateau ne bouge pas)
      return Stack(children: [
        Column(children: [
          entete,
          Expanded(child: Padding(padding: const EdgeInsets.fromLTRB(8, 2, 8, 2), child: plateau)),
          SizedBox(height: bc.maxHeight * 0.34, child: Padding(padding: const EdgeInsets.fromLTRB(10, 0, 10, 8), child: Align(alignment: Alignment.bottomCenter, child: boite(panneau(context))))),
        ]),
        
      ]);
    }));
  }

  Widget panneau(BuildContext context) {
    if (_roule) {
      return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 14),
          decoration: BoxDecoration(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.07), borderRadius: BorderRadius.circular(20)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 3)),
            const SizedBox(width: 14),
            Text('${t('Le dé roule…', 'Rolling the dice…')}', style: TextStyle(color: clair, fontSize: 19, fontWeight: FontWeight.w800)),
          ]));
    }
    final fond = Theme.of(context).colorScheme.onSurface.withOpacity(0.07);
    final c = etat['carte'] as Map?;
    final enfants = <Widget>[];
    final info = '${etat['info'] ?? ''}';
    if (info.isNotEmpty) enfants.add(Text(info, maxLines: 3, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: TextStyle(color: clair, fontSize: 13)));
    if (phase == 'des') {
      enfants.add(const SizedBox(height: 8));
      enfants.add(Row(children: [
        Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${t('Au tour de', 'Turn of')} $actif', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: clair, fontSize: 18, fontWeight: FontWeight.w800)),
          Text(monTour ? t('Lance, secoue ou glisse', 'Roll, shake or swipe') : (mode == 'couple' ? t('Le chef de salle valide pour vous deux.', 'The host confirms for both of you.') : '$actif ${t('joue…', 'is playing…')}'), style: TextStyle(color: doux, fontSize: 12, fontStyle: monTour ? FontStyle.normal : FontStyle.italic)),
        ])),
        if (monTour) ...[const SizedBox(width: 8), FilledButton.icon(onPressed: lancerDe, icon: const Icon(Icons.casino_rounded), label: Text(t('Lancer', 'Roll')))],
      ]));
    } else if (phase == 'carte' && c != null && c['ev'] != null) {
      enfants.add(Text(monTour ? t('Choisis ton action !', 'Choose your action!') : '$actif ${t('réfléchit…', 'is thinking…')}', style: const TextStyle(fontStyle: FontStyle.italic)));
    } else if (phase == 'carte' && c != null) {
      final ch = c['ch'] as List?;
      final sel = (c['sel'] as num).toInt();
      enfants.add(const SizedBox(height: 8));
      enfants.add(Text(c['k'] == 'defi' ? '${t('DÉFI', 'DARE')}' : '${t('QUESTION', 'QUESTION')}', style: const TextStyle(letterSpacing: 3, fontWeight: FontWeight.w800)));
      enfants.add(const SizedBox(height: 6));
      enfants.add(Text('${c['texte']}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)));
      if (ch != null) {
        enfants.add(const SizedBox(height: 10));
        for (var k = 0; k < 2; k++) {
          enfants.add(Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: sel == k
                  ? FilledButton(onPressed: monTour ? () => choisir(k) : null, child: Text('${ch[k]}', textAlign: TextAlign.center))
                  : OutlinedButton(onPressed: monTour ? () => choisir(k) : null, child: Text('${ch[k]}', textAlign: TextAlign.center))));
        }
      }
      enfants.add(const SizedBox(height: 10));
      if (monTour) {
        enfants.add(Row(children: [
          Expanded(child: OutlinedButton(onPressed: () => terminerCarte(false), child: Text(t('Passer (−1)', 'Skip (−1)')))),
          const SizedBox(width: 8),
          Expanded(child: FilledButton(onPressed: ch == null || sel >= 0 ? () => terminerCarte(true) : null, child: Text(t('Fait', 'Done')))),
        ]));
      } else {
        enfants.add(Text('$actif ${t('relève le défi…', 'is on it…')}', style: const TextStyle(fontStyle: FontStyle.italic)));
      }
    } else if (phase == 'fin') {
      final ordre = List<int>.generate(noms.length, (i) => i)
        ..sort((a, b) {
          final x = _gi('laps', b).compareTo(_gi('laps', a));
          return x != 0 ? x : _gi('pts', b).compareTo(_gi('pts', a));
        });
      enfants.add(const SizedBox(height: 8));
      enfants.add(_sp(15, 480, 495, 990, 150));
      enfants.add(Text('${t('Fin de la partie !', 'Game over!')}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)));
      enfants.add(const SizedBox(height: 6));
      if (mode == 'couple') {
        enfants.add(Text('${t('Bravo', 'Well done')} ${noms[0]} ! ${_gi('laps', 0)} ${t('tours de plateau', 'laps')} · ${_gi('pts', 0)} ${t('points', 'points')} ', textAlign: TextAlign.center));
      } else {
        const med = ['1', '2', '3', '4', '5'];
        for (var r = 0; r < ordre.length; r++) {
          enfants.add(Text('${med[r]} ${noms[ordre[r]]} · ${_gi('laps', ordre[r])} ${t('tours', 'laps')} · ${_gi('pts', ordre[r])} pts', style: const TextStyle(fontSize: 16)));
        }
      }
      enfants.add(const SizedBox(height: 10));
      enfants.add(Row(children: [
        Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: Text(t('Quitter', 'Leave')))),
        if (chef) ...[const SizedBox(width: 8), Expanded(child: FilledButton(onPressed: rejouer, child: Text(t('Rejouer', 'Play again'))))],
      ]));
    }
    if (enLigne && mode != 'couple' && chef && (phase == 'des' || phase == 'carte') && !presents.contains(actif)) {
      enfants.add(const SizedBox(height: 8));
      enfants.add(TextButton(onPressed: sauterAbsent, child: Text(t('Joueur absent : passer son tour', 'Player away: skip their turn'))));
    }
    return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(20)),
        child: Column(children: enfants));
  }
}
