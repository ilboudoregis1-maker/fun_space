import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'commun.dart';
import 'journal.dart';

// Supabase exige un e-mail : on en fabrique un à partir du pseudo (jamais affiché).
String identifiant(String s) {
  const de = 'àáâãäåçèéêëìíîïñòóôõöùúûüýÿœæ';
  const vers = 'aaaaaa' 'c' 'eeee' 'iiii' 'n' 'ooooo' 'uuuu' 'yy' 'oa';
  var r = '';
  for (final c in s.toLowerCase().split('')) {
    final i = de.indexOf(c);
    r += i >= 0 ? vers[i] : c;
  }
  r = r.replaceAll(RegExp(r'[^a-z0-9_]+'), '.');
  return r.replaceAll(RegExp(r'^\.+|\.+$'), '');
}
String _adresse(String p) => '${identifiant(p)}@funspace.app';

final photo = ValueNotifier<int>(0);

void synchroniser() {
  final u = base.auth.currentUser;
  if (u == null) return;
  pseudo.value = (u.userMetadata?['pseudo'] as String?) ?? u.email!.split('@').first;
  photo.value = (u.userMetadata?['photo'] as int?) ?? 0;
}

Widget avatar(String nom, double rayon) {
  final lettre = Container(
      width: rayon * 2,
      height: rayon * 2,
      color: violet,
      alignment: Alignment.center,
      child: Text(nom.isEmpty ? '?' : nom[0].toUpperCase(), style: st(rayon * 0.9)));
  final v = nom == pseudo.value ? '?v=${photo.value}' : '';
  final url = base.storage.from('avatars').getPublicUrl('${Uri.encodeComponent(identifiant(nom))}.jpg');
  return ClipOval(
      child: Image.network('$url$v', width: rayon * 2, height: rayon * 2, fit: BoxFit.cover, errorBuilder: (_, __, ___) => lettre));
}

Future<void> choisirPhoto() => essayer(() async {
      final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 512, maxHeight: 512, imageQuality: 80);
      if (f == null) return;
      await base.storage.from('avatars').uploadBinary('${identifiant(pseudo.value)}.jpg', await f.readAsBytes(),
          fileOptions: const FileOptions(upsert: true, contentType: 'image/jpeg'));
      final v = DateTime.now().millisecondsSinceEpoch;
      await base.auth.updateUser(UserAttributes(data: {'photo': v}));
      photo.value = v;
      message(t('Photo mise à jour', 'Photo updated'));
    });

Future<void> deconnecter() => essayer(() async {
      await base.auth.signOut();
      posts.value = [];
    });

class PageSuppression extends StatefulWidget {
  const PageSuppression({super.key});
  @override
  State<PageSuppression> createState() => _Sup();
}

class _Sup extends State<PageSuppression> {
  final passe = TextEditingController();
  bool compris = false, attente = false;
  String erreur = '';

  @override
  void dispose() {
    passe.dispose();
    super.dispose();
  }

  Future<void> supprimer() async {
    final nav = Navigator.of(context);
    final email = base.auth.currentUser?.email;
    if (email == null) return;
    setState(() {
      attente = true;
      erreur = '';
    });
    try {
      // le mot de passe est redemandé avant tout effacement
      await base.auth.signInWithPassword(email: email, password: passe.text);
      await base.rpc('supprimer_mon_compte');
    } on AuthException catch (_) {
      erreur = t('Mot de passe incorrect', 'Wrong password');
    } catch (_) {
      erreur = t('Suppression impossible. Vérifie internet et la base (funspace-maj2.sql).', 'Could not delete. Check your internet.');
    }
    if (erreur.isNotEmpty) {
      if (mounted) setState(() => attente = false);
      return;
    }
    try {
      await base.storage.from('avatars').remove(['${email.split('@').first}.jpg']);
    } catch (_) {}
    effacerJournal();
    posts.value = [];
    nav.popUntil((r) => r.isFirst);
    try {
      await base.auth.signOut(scope: SignOutScope.local);
    } catch (_) {}
    message(t('Compte supprimé', 'Account deleted'));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(t('Supprimer mon compte', 'Delete my account'))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Icon(Icons.warning_amber_rounded, color: rose, size: 70),
        const SizedBox(height: 12),
        boite(
            Text(t('Seront effacés définitivement : ton compte, ta photo, tes publications, tes commentaires, tes questions et leurs réponses, et ton journal sur ce téléphone.', 'This permanently erases your account, photo, posts, comments, questions and replies, and the diary on this phone.'), style: TextStyle(color: clair, height: 1.5)),
            rose),
        TextField(
            controller: passe,
            obscureText: true,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: t('Ton mot de passe', 'Your password'), filled: true, fillColor: surface, border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)))),
        CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: compris,
            onChanged: (v) => setState(() => compris = v == true),
            title: Text(t('Je comprends que c’est irréversible', 'I understand this cannot be undone'), style: TextStyle(color: clair))),
        if (erreur.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(erreur, style: st(13, rose))),
        FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white),
            onPressed: compris && passe.text.isNotEmpty && !attente ? supprimer : null,
            child: attente ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 3)) : Text(t('Supprimer définitivement', 'Delete forever'))),
      ]));
}

class PageCompte extends StatefulWidget {
  const PageCompte({super.key});
  @override
  State<PageCompte> createState() => _K();
}

class _K extends State<PageCompte> {
  final nom = TextEditingController(), passe = TextEditingController(), encore = TextEditingController();
  bool creation = true, cache = true, attente = false;
  String erreur = '';

  @override
  void dispose() {
    nom.dispose();
    passe.dispose();
    encore.dispose();
    super.dispose();
  }

  Future<void> valider() async {
    final p = nom.text.trim().replaceAll(RegExp(r'\s+'), ' '), m = passe.text;
    String? e;
    if (p.length < 3 || p.length > 30 || identifiant(p).length < 3) {
      e = t('Écris ton prénom et ton nom (3 à 30 caractères)', 'Write your first and last name (3 to 30 characters)');
    } else if (m.length < 6) {
      e = t('Mot de passe : 6 caractères minimum', 'Password: at least 6 characters');
    } else if (creation && m != encore.text) {
      e = t('Les deux mots de passe sont différents', 'Passwords do not match');
    }
    if (e != null) {
      setState(() => erreur = e!);
      return;
    }
    setState(() {
      attente = true;
      erreur = '';
    });
    try {
      if (creation) {
        final r = await base.auth.signUp(email: _adresse(p), password: m, data: {'pseudo': p});
        if (r.session == null) {
          erreur = t('Compte non activé : désactive « Confirm email » dans Supabase', 'Turn off “Confirm email” in Supabase');
        }
      } else {
        await base.auth.signInWithPassword(email: _adresse(p), password: m);
      }
      TextInput.finishAutofillContext();
    } on AuthException catch (x) {
      erreur = x.message.contains('already')
          ? t('Ce nom est déjà pris : ajoute une initiale ou un chiffre', 'This name is taken: add an initial or a digit')
          : x.message.contains('Invalid login')
              ? t('Nom ou mot de passe incorrect', 'Wrong name or password')
              : x.message;
    } catch (x) {
      erreur = t('Connexion impossible. Vérifie internet.', 'Cannot connect. Check your internet.');
    }
    if (mounted) setState(() => attente = false);
  }

  Widget champ(TextEditingController c, String label, IconData ic, {bool secret = false, String? indice}) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
          controller: c,
          obscureText: secret && cache,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: indice == null ? null : [indice],
          decoration: InputDecoration(
              labelText: label,
              prefixIcon: Icon(ic),
              suffixIcon: secret ? IconButton(icon: Icon(cache ? Icons.visibility : Icons.visibility_off), onPressed: () => setState(() => cache = !cache)) : null,
              filled: true,
              fillColor: surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)))));

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: langue,
      builder: (context, _) => Scaffold(
          body: AutofillGroup(
              child: ListView(padding: EdgeInsets.zero, children: [
        Container(
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 8, 20, 40),
            decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: marque),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(44))),
            child: Column(children: [
              Align(alignment: Alignment.centerRight, child: TextButton(onPressed: changerLangue, child: Text(t('EN', 'FR'), style: st(14)))),
              Flotte(Text('FUN', style: st(68).copyWith(letterSpacing: 4, shadows: const [Shadow(color: Color(0xFF3A0B78), offset: Offset(0, 6))]))),
              Text('SPACE', style: st(20).copyWith(letterSpacing: 10)),
              const SizedBox(height: 14),
              Text(creation ? t('Crée ton compte', 'Create your account') : t('Content de te revoir', 'Welcome back'), style: st(16)),
            ])),
        Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              champ(nom, t('Nom d’utilisateur / Pseudo', 'Username'), Icons.person_rounded, indice: creation ? AutofillHints.newUsername : AutofillHints.username),
              champ(passe, t('Mot de passe', 'Password'), Icons.lock_rounded, secret: true, indice: creation ? AutofillHints.newPassword : AutofillHints.password),
              if (creation) champ(encore, t('Confirme le mot de passe', 'Confirm password'), Icons.lock_outline_rounded, secret: true),
              if (creation)
                boite(
                    Column(children: [
                      Text(t('Note ton mot de passe quelque part. Sans numéro ni e-mail, il ne peut pas être récupéré.', 'Write your password down. With no phone or e-mail, it cannot be recovered.'), style: TextStyle(color: clair)),
                      TextButton.icon(
                          onPressed: () {
                            if (passe.text.isEmpty) return;
                            Clipboard.setData(ClipboardData(text: '${nom.text.trim()} / ${passe.text}'));
                            message(t('Copié : colle-le dans un endroit sûr', 'Copied: paste it somewhere safe'));
                          },
                          icon: const Icon(Icons.copy),
                          label: Text(t('Copier nom et mot de passe', 'Copy name and password'))),
                    ]),
                    dore),
              if (erreur.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(erreur, textAlign: TextAlign.center, style: st(13, rose))),
              FilledButton(
                  onPressed: attente ? null : valider,
                  child: attente
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 3))
                      : Text(creation ? t('Créer mon compte', 'Create my account') : t('Se connecter', 'Log in'))),
              TextButton(
                  onPressed: () => setState(() {
                        creation = !creation;
                        erreur = '';
                      }),
                  child: Text(creation ? t('J’ai déjà un compte', 'I already have an account') : t('Créer un nouveau compte', 'Create a new account'))),
            ])),
      ]))));
}
