import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'commun.dart';

// Le journal reste uniquement sur ce téléphone, séparé par compte.
String get _moi => base.auth.currentUser?.id ?? 'local';
String get _cleJournal => 'journal_$_moi';
String get _cleCode => 'journal_code_$_moi';
String _clePhoto(String id) => 'journal_photo_$id';

const _humeurs = ['🤩', '😊', '🥰', '😐', '😢', '😡'];
const _humIcons = [Icons.sentiment_very_satisfied_rounded, Icons.sentiment_satisfied_alt_rounded, Icons.favorite_rounded, Icons.sentiment_neutral_rounded, Icons.sentiment_dissatisfied_rounded, Icons.sentiment_very_dissatisfied_rounded];
const _nomsHumeurs = ['Super|Great', 'Bien|Good', 'Amoureux|In love', 'Moyen|So-so', 'Triste|Sad', 'Fâché|Angry'];
const _teintes = [Color(0xFFFFC857), Color(0xFF34D399), Color(0xFFFF6FAE), Color(0xFF94A3B8), Color(0xFF60A5FA), Color(0xFFF87171)];
const _papiers = [Color(0xFFFFF8E7), Color(0xFFFFE9F1), Color(0xFFE8F3FF), Color(0xFFE9FBEF)];
const _encre = Color(0xFF2B2140);
const _idees = [
  'Trois choses qui m’ont fait sourire aujourd’hui|Three things that made me smile today',
  'Ce que j’ai appris aujourd’hui|What I learned today',
  'Une personne que je veux remercier|Someone I want to thank',
  'Mon rêve pour cette année|My dream for this year',
  'Ce qui me pèse et que je veux poser ici|What weighs on me',
  'Ma petite victoire du jour|My small win today',
  'Une lettre à moi dans un an|A letter to myself in a year',
  'Le meilleur moment de la semaine|Best moment of the week',
];

String _d(String s) => s.split('|')[langue.value == 'fr' ? 0 : 1];
String _date(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
DateTime _quand(Map<String, dynamic> e) => DateTime.fromMillisecondsSinceEpoch((e['d'] as num).toInt());

List<Map<String, dynamic>> _lire() {
  try {
    return [for (final m in jsonDecode(memoire.getString(_cleJournal) ?? '[]') as List) Map<String, dynamic>.from(m as Map)];
  } catch (_) {
    return [];
  }
}

Future<void> _garder(List<Map<String, dynamic>> l) async {
  l.sort((a, b) => (b['d'] as num).compareTo(a['d'] as num));
  await memoire.setString(_cleJournal, jsonEncode(l));
}

/// Efface toutes les pages, photos et le code du compte connecté.
void effacerJournal() {
  for (final e in _lire()) {
    memoire.remove(_clePhoto('${e['id']}'));
  }
  memoire.remove(_cleJournal);
  memoire.remove(_cleCode);
}

class PageJournal extends StatefulWidget {
  const PageJournal({super.key});
  @override
  State<PageJournal> createState() => _Jo();
}

class _Jo extends State<PageJournal> {
  bool ouvert = false;
  String tape = '', premier = '', alerte = '', recherche = '';
  bool favoris = false;
  DateTime mois = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? jour;

  String? get code => memoire.getString(_cleCode);

  void taper(String c) {
    if (tape.length >= 4) return;
    setState(() {
      alerte = '';
      tape += c;
    });
    if (tape.length < 4) return;
    setState(() {
      if (code != null) {
        if (tape == code) {
          ouvert = true;
        } else {
          alerte = t('Code incorrect', 'Wrong code');
        }
      } else if (premier.isEmpty) {
        premier = tape;
      } else if (premier == tape) {
        memoire.setString(_cleCode, tape);
        ouvert = true;
      } else {
        premier = '';
        alerte = t('Les codes sont différents, recommence', 'Codes differ, try again');
      }
      tape = '';
    });
  }

  void oublie() => showDialog(
      context: context,
      builder: (d) => AlertDialog(
              title: Text(t('Effacer le journal ?', 'Erase the journal?')),
              content: Text(t('Sans le code, la seule solution est de tout effacer. C’est définitif.', 'Without the code, the only way is to erase everything. This cannot be undone.')),
              actions: [
                TextButton(onPressed: () => Navigator.pop(d), child: Text(t('Annuler', 'Cancel'))),
                FilledButton(
                    onPressed: () {
                      effacerJournal();
                      Navigator.pop(d);
                      setState(() => premier = tape = alerte = '');
                    },
                    child: Text(t('Tout effacer', 'Erase all'))),
              ]));

  Widget serrure() => ListView(padding: const EdgeInsets.all(28), children: [
        const Center(child: Flotte(Icon(Icons.menu_book_rounded, color: Colors.white, size: 90))),
        const SizedBox(height: 16),
        Text(t('Mon journal intime', 'My private diary'), textAlign: TextAlign.center, style: st(26)),
        const SizedBox(height: 8),
        Text(
            code != null
                ? t('Tape ton code secret', 'Enter your secret code')
                : premier.isEmpty
                    ? t('Choisis un code secret à 4 chiffres', 'Choose a 4-digit secret code')
                    : t('Confirme ton code', 'Confirm your code'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 20),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var k = 0; k < 4; k++)
            Container(
                margin: const EdgeInsets.all(8),
                width: 18,
                height: 18,
                decoration: BoxDecoration(shape: BoxShape.circle, color: k < tape.length ? Colors.white : Colors.transparent, border: Border.all(color: Colors.white, width: 2))),
        ]),
        SizedBox(height: 24, child: Text(alerte, textAlign: TextAlign.center, style: st(14, ambre))),
        for (final rang in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
          ['', '0', '<']
        ])
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (final c in rang)
              Padding(
                  padding: const EdgeInsets.all(8),
                  child: c.isEmpty
                      ? const SizedBox(width: 68, height: 68)
                      : Presse(
                          onTap: () => c == '<' ? setState(() => tape = tape.isEmpty ? '' : tape.substring(0, tape.length - 1)) : taper(c),
                          child: Container(
                              width: 68,
                              height: 68,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white24),
                              child: c == '<' ? const Icon(Icons.backspace_outlined, color: Colors.white) : Text(c, style: st(24))))),
          ]),
        if (code != null) TextButton(onPressed: oublie, child: Text(t('Code oublié ?', 'Forgot the code?'), style: const TextStyle(color: Colors.white70))),
      ]);

  Future<void> ecrire([Map<String, dynamic>? e]) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => PageEcrire(e, jour)));
    if (mounted) setState(() {});
  }

  int serie(List<Map<String, dynamic>> l) {
    final jours = {for (final e in l) _date(_quand(e))};
    var d = DateTime.now();
    d = DateTime(d.year, d.month, d.day, 12);
    if (!jours.contains(_date(d))) d = d.subtract(const Duration(days: 1));
    var n = 0;
    while (jours.contains(_date(d))) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  Widget calendrier(List<Map<String, dynamic>> l) {
    final parJour = <int, int>{};
    for (final e in l) {
      final d = _quand(e);
      if (d.year == mois.year && d.month == mois.month) parJour.putIfAbsent(d.day, () => (e['h'] as num).toInt());
    }
    final vides = mois.weekday - 1;
    final nb = DateTime(mois.year, mois.month + 1, 0).day;
    return Container(
        padding: const EdgeInsets.all(12),
        decoration: verre(rose),
        child: Column(children: [
          Row(children: [
            IconButton(onPressed: () => setState(() => mois = DateTime(mois.year, mois.month - 1)), icon: const Icon(Icons.chevron_left_rounded)),
            Expanded(child: Text('${t('Mes humeurs', 'My moods')}  ${mois.month.toString().padLeft(2, '0')}/${mois.year}', textAlign: TextAlign.center, style: st(15, clair))),
            IconButton(onPressed: () => setState(() => mois = DateTime(mois.year, mois.month + 1)), icon: const Icon(Icons.chevron_right_rounded)),
          ]),
          GridView.count(crossAxisCount: 7, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 4, crossAxisSpacing: 4, children: [
            for (var k = 0; k < vides; k++) const SizedBox(),
            for (var n = 1; n <= nb; n++)
              GestureDetector(
                  onTap: () => setState(() {
                        final d = DateTime(mois.year, mois.month, n);
                        jour = jour == d ? null : d;
                      }),
                  child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: parJour[n] == null ? Colors.transparent : _teintes[parJour[n]!].withOpacity(0.3),
                          border: Border.all(color: jour == DateTime(mois.year, mois.month, n) ? accent : Colors.transparent, width: 2)),
                      child: (parJour[n] == null ? Text('$n', style: TextStyle(color: clair, fontSize: 12)) : Icon(_humIcons[parJour[n]!], color: _teintes[parJour[n]!], size: 20)))),
          ]),
        ]));
  }

  Widget page(Map<String, dynamic> e) {
    final h = (e['h'] as num).toInt();
    final photo = memoire.getString(_clePhoto('${e['id']}'));
    return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Presse(
            onTap: () => ecrire(e),
            child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: _papiers[(e['p'] as num).toInt()], borderRadius: BorderRadius.circular(20)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(_humIcons[h], color: _teintes[h], size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_date(_quand(e)), style: const TextStyle(color: Color(0xFF7A6E8F), fontSize: 12)),
                    Text('${e['t']}'.isEmpty ? t('Sans titre', 'Untitled') : '${e['t']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: st(16, _encre)),
                    Text('${e['x']}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _encre)),
                  ])),
                  if (photo != null)
                    Padding(padding: const EdgeInsets.only(left: 8), child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.memory(base64Decode(photo), width: 56, height: 56, fit: BoxFit.cover, gaplessPlayback: true))),
                  if (e['f'] == true) const Icon(Icons.star_rounded, color: ambre),
                ]))));
  }

  @override
  Widget build(BuildContext context) {
    if (!ouvert) {
      return Scaffold(
          backgroundColor: const Color(0xFF3B1D6E),
          appBar: AppBar(backgroundColor: Colors.transparent, foregroundColor: Colors.white),
          body: serrure());
    }
    final tout = _lire();
    final q = recherche.toLowerCase();
    final liste = tout.where((e) => (!favoris || e['f'] == true) && (jour == null || _date(_quand(e)) == _date(jour!)) && (q.isEmpty || '${e['t']} ${e['x']}'.toLowerCase().contains(q))).toList();
    return Scaffold(
        appBar: AppBar(title: Text(t('Mon journal intime', 'My private diary')), actions: [
          IconButton(icon: Icon(favoris ? Icons.star_rounded : Icons.star_border_rounded), onPressed: () => setState(() => favoris = !favoris)),
          IconButton(tooltip: t('Verrouiller', 'Lock'), icon: const Icon(Icons.lock_rounded), onPressed: () => setState(() => ouvert = false)),
        ]),
        floatingActionButton: FloatingActionButton.extended(onPressed: () => ecrire(), icon: const Icon(Icons.edit_rounded), label: Text(t('Écrire', 'Write'))),
        body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 100), children: [
          Container(
              padding: const EdgeInsets.all(20),
              decoration: neon(const Color(0xFF7B2FB5)),
              child: Row(children: [
                const Flotte(Icon(Icons.auto_stories_rounded, color: Colors.white, size: 56)),
                const SizedBox(width: 16),
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${serie(tout)} ${t('jour(s) d’affilée', 'day streak')}', style: st(20)),
                  Text('${tout.length} ${t('page(s) écrite(s)', 'page(s) written')}', style: const TextStyle(color: Colors.white70)),
                ])),
              ])),
          const SizedBox(height: 14),
          calendrier(tout),
          const SizedBox(height: 14),
          TextField(
              onChanged: (v) => setState(() => recherche = v),
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: t('Chercher dans mon journal', 'Search my diary'), filled: true, fillColor: surface, border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)))),
          const SizedBox(height: 14),
          if (liste.isEmpty) Padding(padding: const EdgeInsets.all(30), child: Text(t('Ta première page t’attend. Touche « Écrire ».', 'Your first page is waiting. Tap “Write”.'), textAlign: TextAlign.center, style: TextStyle(color: doux))),
          for (final e in liste) page(e),
          Text(t('Tes pages restent sur ce téléphone. Désinstaller l’application les efface.', 'Your pages stay on this phone. Uninstalling the app erases them.'), textAlign: TextAlign.center, style: TextStyle(color: doux, fontSize: 12)),
        ]));
  }
}

class PageEcrire extends StatefulWidget {
  final Map<String, dynamic>? page;
  final DateTime? jour;
  const PageEcrire(this.page, this.jour, {super.key});
  @override
  State<PageEcrire> createState() => _Ec();
}

class _Ec extends State<PageEcrire> {
  late final id = '${widget.page?['id'] ?? DateTime.now().microsecondsSinceEpoch}';
  late final titreC = TextEditingController(text: '${widget.page?['t'] ?? ''}');
  late final texteC = TextEditingController(text: '${widget.page?['x'] ?? ''}');
  late int humeur = ((widget.page?['h'] ?? 1) as num).toInt();
  late int papier = ((widget.page?['p'] ?? 0) as num).toInt();
  late bool favori = widget.page?['f'] == true;
  late DateTime date = widget.page == null ? (widget.jour ?? DateTime.now()) : _quand(widget.page!);
  late String? photo = memoire.getString(_clePhoto(id));
  bool supprime = false;

  @override
  void dispose() {
    titreC.dispose();
    texteC.dispose();
    super.dispose();
  }

  void sauver() {
    if (supprime) return;
    if (titreC.text.trim().isEmpty && texteC.text.trim().isEmpty && photo == null) return;
    final l = _lire()..removeWhere((e) => '${e['id']}' == id);
    l.add({'id': id, 'd': date.millisecondsSinceEpoch, 'h': humeur, 'p': papier, 'f': favori, 't': titreC.text.trim(), 'x': texteC.text});
    _garder(l);
    if (photo == null) {
      memoire.remove(_clePhoto(id));
    } else {
      memoire.setString(_clePhoto(id), photo!);
    }
    if (widget.page == null) gagner(3);
  }

  Future<void> choisirImage() => essayer(() async {
        final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 900, maxHeight: 900, imageQuality: 70);
        if (f == null) return;
        final octets = await f.readAsBytes();
        if (mounted) setState(() => photo = base64Encode(octets));
      });

  void supprimer() => showDialog(
      context: context,
      builder: (d) => AlertDialog(title: Text(t('Supprimer cette page ?', 'Delete this page?')), actions: [
            TextButton(onPressed: () => Navigator.pop(d), child: Text(t('Annuler', 'Cancel'))),
            FilledButton(
                onPressed: () {
                  supprime = true;
                  _garder(_lire()..removeWhere((e) => '${e['id']}' == id));
                  memoire.remove(_clePhoto(id));
                  Navigator.pop(d);
                  Navigator.pop(context);
                },
                child: Text(t('Supprimer', 'Delete'))),
          ]));

  @override
  Widget build(BuildContext context) => PopScope(
      onPopInvokedWithResult: (sorti, _) {
        if (sorti) sauver();
      },
      child: Scaffold(
          backgroundColor: _papiers[papier],
          appBar: AppBar(backgroundColor: _papiers[papier], foregroundColor: _encre, title: Text(_date(date), style: st(17, _encre)), actions: [
            IconButton(
                icon: const Icon(Icons.event_rounded),
                onPressed: () async {
                  final d = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2000), lastDate: DateTime(2100));
                  if (d != null) setState(() => date = d);
                }),
            IconButton(icon: Icon(favori ? Icons.star_rounded : Icons.star_border_rounded, color: favori ? ambre : _encre), onPressed: () => setState(() => favori = !favori)),
            IconButton(icon: const Icon(Icons.add_photo_alternate_rounded), onPressed: choisirImage),
            IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: supprimer),
            IconButton(icon: const Icon(Icons.check_rounded), onPressed: () => Navigator.pop(context)),
          ]),
          body: ListView(padding: const EdgeInsets.all(18), children: [
            Text(t('Comment tu te sens ?', 'How do you feel?'), style: st(14, _encre)),
            const SizedBox(height: 8),
            Row(children: [
              for (var k = 0; k < _humeurs.length; k++)
                Expanded(
                    child: GestureDetector(
                        onTap: () => setState(() => humeur = k),
                        child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(color: humeur == k ? _teintes[k].withOpacity(0.4) : Colors.transparent, borderRadius: BorderRadius.circular(16)),
                            child: Center(child: Icon(_humIcons[k], color: _teintes[k], size: humeur == k ? 32 : 24))))),
            ]),
            Center(child: Text(_d(_nomsHumeurs[humeur]), style: const TextStyle(color: _encre))),
            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var k = 0; k < _papiers.length; k++)
                GestureDetector(
                    onTap: () => setState(() => papier = k),
                    child: Container(margin: const EdgeInsets.all(6), width: 30, height: 30, decoration: BoxDecoration(shape: BoxShape.circle, color: _papiers[k], border: Border.all(color: papier == k ? _encre : Colors.black26, width: papier == k ? 3 : 1)))),
            ]),
            if (photo != null)
              Stack(alignment: Alignment.topRight, children: [
                ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.memory(base64Decode(photo!), width: double.infinity, height: 220, fit: BoxFit.cover, gaplessPlayback: true)),
                IconButton(onPressed: () => setState(() => photo = null), icon: const CircleAvatar(child: Icon(Icons.close_rounded))),
              ]),
            TextField(controller: titreC, style: st(22, _encre), decoration: InputDecoration(hintText: t('Titre', 'Title'), hintStyle: const TextStyle(color: Colors.black38), border: InputBorder.none)),
            ActionChip(
                avatar: const Icon(Icons.lightbulb_rounded, size: 18),
                label: Text(t('Une idée pour écrire', 'Writing idea')),
                onPressed: () {
                  if (titreC.text.isEmpty) titreC.text = _d(_idees[Random().nextInt(_idees.length)]);
                }),
            TextField(
                controller: texteC,
                minLines: 14,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(color: _encre, fontSize: 17, height: 1.8),
                decoration: InputDecoration(hintText: t('Cher journal…', 'Dear diary…'), hintStyle: const TextStyle(color: Colors.black38), border: InputBorder.none)),
          ])));
}
