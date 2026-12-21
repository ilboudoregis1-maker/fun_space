// chat_wow.dart — animations, fonds animés, effets, réglages et mini-jeu pour la discussion FUN-SPACE.
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'commun.dart' show clair, surface, fond, sombre, doux;
import 'stock.dart' show memoire;

const _violet = Color(0xFF8B5CF6);
const _rose = Color(0xFFF0309A);
const _cyan2 = Color(0xFF22D3EE);
const _or = Color(0xFFFACC15);
const _couleursFond = <Color>[_violet, _rose, _cyan2];

class CwOpt {
  final String id, nom, desc, ico;
  const CwOpt(this.id, this.nom, this.desc, this.ico);
}

/// Réglages (sauvegardés dans SharedPreferences).
class CW {
  static final rev = ValueNotifier<int>(0);
  static final _r = Random();

  static const styles = <CwOpt>[
    CwOpt('envol', 'Envol', 'Le message s’envole depuis la saisie', '🚀'),
    CwOpt('ressort', 'Ressort', 'Rebond élastique, très vivant', '🪀'),
    CwOpt('glisse', 'Glisse', 'Glissade rapide et nette', '💨'),
    CwOpt('zoom', 'Zoom', 'Jaillit du centre', '🔍'),
    CwOpt('rebond', 'Rebond', 'Chute avec rebonds', '🏀'),
    CwOpt('bascule', 'Bascule', 'Se retourne en 3D', '🔄'),
    CwOpt('fondu', 'Fondu', 'Apparition douce', '🌫️'),
    CwOpt('surprise', 'Surprise', 'Un style différent à chaque message', '🎲'),
  ];
  static const fonds = <CwOpt>[
    CwOpt('aucun', 'Aucun', 'Fond classique', '🚫'),
    CwOpt('bulles', 'Bulles', 'Bulles qui montent', '🫧'),
    CwOpt('aurore', 'Aurore', 'Lueurs qui ondulent', '🌌'),
    CwOpt('etoiles', 'Étoiles', 'Ciel qui scintille', '✨'),
    CwOpt('lucioles', 'Lucioles', 'Points lumineux', '🪲'),
    CwOpt('neige', 'Neige', 'Flocons légers', '❄️'),
  ];

  static bool b(String k, [bool d = true]) => memoire.getBool(k) ?? d;
  static String s(String k, String d) => memoire.getString(k) ?? d;
  static int i(String k, int d) => memoire.getInt(k) ?? d;
  static void setB(String k, bool v) {
    memoire.setBool(k, v);
    rev.value++;
  }

  static void setS(String k, String v) {
    memoire.setString(k, v);
    rev.value++;
  }

  static void setI(String k, int v) {
    memoire.setInt(k, v);
    rev.value++;
  }

  static bool get on => b('cw_anim');
  static String get style {
    final v = s('cw_style', 'envol');
    return styles.any((e) => e.id == v) ? v : 'envol';
  }

  static int get inten => i('cw_int', 2).clamp(0, 2).toInt();
  static double get amp => const [0.6, 1.0, 1.8][inten];
  static double get dur => const [0.8, 1.0, 1.25][inten];
  static String get fondType {
    final v = s('cw_fond', 'bulles');
    return fonds.any((e) => e.id == v) ? v : 'bulles';
  }

  static String styleChoisi() {
    final st = style;
    if (st != 'surprise') return st;
    const l = ['envol', 'ressort', 'glisse', 'zoom', 'rebond', 'bascule', 'fondu'];
    return l[_r.nextInt(l.length)];
  }

  static void haptic([int n = 0]) {
    if (!b('cw_hap')) return;
    switch (n) {
      case 1:
        HapticFeedback.lightImpact();
        break;
      case 2:
        HapticFeedback.mediumImpact();
        break;
      case 3:
        HapticFeedback.heavyImpact();
        break;
      default:
        HapticFeedback.selectionClick();
    }
  }
}

/// Un message composé uniquement d'emojis (1 à 4) s'affiche en grand.
bool cwSoloEmojis(String t) {
  final s = t.trim();
  if (s.isEmpty || s.length > 24) return false;
  var n = 0;
  for (final r in s.runes) {
    if (r == 0xFE0F || r == 0x200D || r == 0x20 || (r >= 0x1F3FB && r <= 0x1F3FF)) continue;
    final ok = r >= 0x1F000 || (r >= 0x2600 && r <= 0x27BF) || r == 0x2B50 || r == 0x2B55 || r == 0x2764;
    if (!ok) return false;
    n++;
  }
  return n >= 1 && n <= 4;
}

class CwSpec {
  final String style;
  final int delai;
  const CwSpec(this.style, this.delai);
}

/// Suit les messages déjà vus pour n'animer que les nouveaux.
class CwSuivi {
  final Set<String> vus = {};
  final Map<String, CwSpec> specs = {};
  bool init = false;
  final DateTime ouvert = DateTime.now();

  List<Map<String, dynamic>> sync(List<Map<String, dynamic>> l, bool pret) {
    final nouveaux = <Map<String, dynamic>>[];
    if (!pret) return nouveaux;
    if (!init) {
      init = true;
      for (var i = 0; i < l.length; i++) {
        final id = '${l[i]['id']}';
        vus.add(id);
        if (i < 12) specs[id] = CwSpec('montee', i * 45);
      }
      return nouveaux;
    }
    for (final m in l) {
      final id = '${m['id']}';
      if (vus.add(id)) {
        specs[id] = CwSpec(CW.styleChoisi(), 0);
        nouveaux.add(m);
      }
    }
    return nouveaux;
  }

  CwSpec? spec(String id) => specs[id];
}

// ───────────────────────── ENTRÉE DES BULLES ─────────────────────────

class CwEntree extends StatefulWidget {
  final Widget child;
  final bool moi;
  final CwSpec? spec;
  final bool grand;
  const CwEntree({super.key, required this.child, required this.moi, this.spec, this.grand = false});
  @override
  State<CwEntree> createState() => _CwEntreeEtat();
}

class _CwEntreeEtat extends State<CwEntree> with TickerProviderStateMixin {
  AnimationController? _c;
  AnimationController? _ring;
  String _st = 'fondu';

  static int _ms(String st) {
    switch (st) {
      case 'envol':
        return 700;
      case 'ressort':
        return 800;
      case 'glisse':
        return 420;
      case 'zoom':
        return 520;
      case 'rebond':
        return 850;
      case 'bascule':
        return 650;
      case 'montee':
        return 480;
      case 'grand':
        return 900;
      default:
        return 500;
    }
  }

  static Curve _curve(String st) {
    switch (st) {
      case 'envol':
      case 'zoom':
      case 'bascule':
        return Curves.easeOutBack;
      case 'ressort':
      case 'grand':
        return Curves.elasticOut;
      case 'rebond':
        return Curves.bounceOut;
      case 'fondu':
        return Curves.easeOut;
      default:
        return Curves.easeOutCubic;
    }
  }

  @override
  void initState() {
    super.initState();
    final sp = widget.spec;
    if (sp == null || !CW.on) return;
    _st = widget.grand ? 'grand' : sp.style;
    final ms = (_ms(_st) * CW.dur).round();
    final c = AnimationController(vsync: this, duration: Duration(milliseconds: ms));
    _c = c;
    if (sp.delai > 0) {
      Future.delayed(Duration(milliseconds: sp.delai), () {
        if (mounted) c.forward();
      });
    } else {
      c.forward();
    }
    if (widget.moi && CW.inten > 0 && sp.delai == 0 && _st != 'montee') {
      final r = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
      _ring = r;
      Future.delayed(Duration(milliseconds: (ms * 0.8).round()), () {
        if (mounted) r.forward();
      });
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    _ring?.dispose();
    super.dispose();
  }

  Widget _appliquer(double raw, double v, Widget ch) {
    final k = CW.amp;
    final sgn = widget.moi ? 1.0 : -1.0;
    final al = widget.moi ? Alignment.bottomRight : Alignment.bottomLeft;
    final op = (raw * 4).clamp(0.0, 1.0).toDouble();
    switch (_st) {
      case 'envol':
        return Opacity(
            opacity: op,
            child: Transform.translate(
                offset: Offset(sgn * 70 * k * (1 - v), (widget.moi ? 130 : -200) * k * (1 - v)),
                child: Transform.rotate(
                    angle: sgn * 0.18 * (1 - v),
                    alignment: al,
                    child: Transform.scale(scale: max(0.0, 0.2 + 0.8 * v), alignment: al, child: ch))));
      case 'ressort':
        return Opacity(
            opacity: op,
            child: Transform.translate(
                offset: Offset(sgn * 50 * k * (1 - v), 22 * k * (1 - v)),
                child: Transform.scale(scale: max(0.0, 0.4 + 0.6 * v), alignment: al, child: ch)));
      case 'glisse':
        return Opacity(opacity: op, child: Transform.translate(offset: Offset(sgn * 120 * k * (1 - v), 0), child: ch));
      case 'zoom':
        return Opacity(opacity: op, child: Transform.scale(scale: max(0.0, 0.1 + 0.9 * v), alignment: al, child: ch));
      case 'rebond':
        return Opacity(opacity: op, child: Transform.translate(offset: Offset(0, -110 * k * (1 - v)), child: ch));
      case 'bascule':
        return Opacity(
            opacity: op,
            child: Transform(
                alignment: Alignment.bottomCenter,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateX(-1.5 * (1 - v)),
                child: ch));
      case 'montee':
        return Opacity(opacity: op, child: Transform.translate(offset: Offset(0, 26 * (1 - v)), child: ch));
      case 'grand':
        return Opacity(
            opacity: op,
            child: Transform.rotate(angle: -0.5 * (1 - v), alignment: Alignment.center, child: Transform.scale(scale: max(0.0, v), child: ch)));
      default:
        return Opacity(opacity: raw.clamp(0.0, 1.0).toDouble(), child: ch);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    if (c == null) return widget.child;
    Widget r = AnimatedBuilder(
        animation: c,
        child: widget.child,
        builder: (_, ch) => _appliquer(c.value, _curve(_st).transform(c.value), ch!));
    final ring = _ring;
    if (ring != null) {
      r = Stack(clipBehavior: Clip.none, children: [
        r,
        Positioned.fill(
            child: IgnorePointer(
                child: AnimatedBuilder(
                    animation: ring,
                    builder: (_, __) {
                      final t = ring.value;
                      if (t <= 0 || t >= 1) return const SizedBox.shrink();
                      return Transform.scale(
                          scale: 1 + 0.14 * t,
                          child: DecoratedBox(
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: _violet.withOpacity(1 - t), width: 2))));
                    }))),
      ]);
    }
    return r;
  }
}

// ───────────────────────── FOND ANIMÉ ─────────────────────────

class _Pt {
  final double x, y, s, d, o;
  _Pt(Random r)
      : x = r.nextDouble(),
        y = r.nextDouble(),
        s = r.nextDouble(),
        d = r.nextDouble(),
        o = r.nextDouble();
}

class CwFond extends StatefulWidget {
  const CwFond({super.key});
  @override
  State<CwFond> createState() => CwFondEtat();
}

class CwFondEtat extends State<CwFond> with TickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: const Duration(seconds: 120))..repeat();
  late final AnimationController _p = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
  final Random _rnd = Random(11);
  late final List<_Pt> _pts = List.generate(44, (_) => _Pt(_rnd));

  void pulse() {
    if (!CW.on) return;
    _p.forward(from: 0);
  }

  @override
  void dispose() {
    _t.dispose();
    _p.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
      valueListenable: CW.rev,
      builder: (_, __, ___) {
        final type = CW.fondType;
        if (!CW.on || type == 'aucun') return const SizedBox.shrink();
        return IgnorePointer(
            child: RepaintBoundary(
                child: AnimatedBuilder(
                    animation: Listenable.merge([_t, _p]),
                    builder: (_, __) => CustomPaint(
                        painter: _FondPeintre(type, _t.value * 120.0, _p.value, _pts, CW.inten, sombre.value),
                        size: Size.infinite))));
      });
}

class _FondPeintre extends CustomPainter {
  final String type;
  final double t, p;
  final List<_Pt> pts;
  final int inten;
  final bool noir;
  _FondPeintre(this.type, this.t, this.p, this.pts, this.inten, this.noir);

  @override
  void paint(Canvas cv, Size sz) {
    final f = const [0.6, 1.0, 1.4][inten];
    switch (type) {
      case 'bulles':
        _bulles(cv, sz, (12 * f).round());
        break;
      case 'aurore':
        _aurore(cv, sz);
        break;
      case 'etoiles':
        _etoiles(cv, sz, (26 * f).round());
        break;
      case 'lucioles':
        _lucioles(cv, sz, (14 * f).round());
        break;
      case 'neige':
        _neige(cv, sz, (24 * f).round());
        break;
    }
    if (type != 'bulles' && p > 0 && p < 1) {
      cv.drawRect(Offset.zero & sz, Paint()..color = _violet.withOpacity(0.10 * sin(p * pi)));
    }
  }

  void _bulle(Canvas cv, double x, double y, double r, Color c, double a) {
    cv.drawCircle(Offset(x, y), r, Paint()..color = c.withOpacity((noir ? 0.16 : 0.13) * a));
    cv.drawCircle(Offset(x, y), r, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = c.withOpacity(0.45 * a));
    cv.drawCircle(Offset(x - r * 0.32, y - r * 0.32), r * 0.2, Paint()..color = Colors.white.withOpacity(0.55 * a));
  }

  void _bulles(Canvas cv, Size sz, int n) {
    for (var i = 0; i < n && i < pts.length; i++) {
      final q = pts[i];
      final per = 9 + q.d * 9;
      final ph = ((t / per) + q.o) % 1.0;
      final r = 10 + q.s * 30;
      final x = q.x * sz.width + sin(ph * 2 * pi * 2 + i) * (14 + q.s * 24);
      final y = sz.height + r - ph * (sz.height + 2 * r + 40);
      _bulle(cv, x, y, r, _couleursFond[i % 3], 1);
    }
    if (p > 0 && p < 1) {
      for (var j = 0; j < 6; j++) {
        final x = sz.width * ((j * 0.17 + 0.08) % 1.0) + sin(p * 6 + j) * 16;
        final y = sz.height - p * sz.height * 0.9 - j * 12;
        _bulle(cv, x, y, 10 + j * 5.0, _couleursFond[j % 3], 1 - p);
      }
    }
  }

  void _aurore(Canvas cv, Size sz) {
    for (var k = 0; k < 3; k++) {
      final c = Offset(sz.width * (0.5 + 0.35 * sin(t / 14 * 2 * pi + k * 2.1)), sz.height * (0.35 + 0.3 * cos(t / 18 * 2 * pi + k)));
      final r = sz.shortestSide * 0.95;
      final col = _couleursFond[k];
      cv.drawCircle(
          c,
          r,
          Paint()
            ..shader = RadialGradient(colors: [col.withOpacity(noir ? 0.30 : 0.22), col.withOpacity(0)]).createShader(Rect.fromCircle(center: c, radius: r)));
    }
  }

  void _etoiles(Canvas cv, Size sz, int n) {
    final col = noir ? Colors.white : _violet;
    for (var i = 0; i < n && i < pts.length; i++) {
      final q = pts[i];
      final tw = 0.15 + 0.85 * (0.5 + 0.5 * sin(2 * pi * (t / (1.8 + q.d * 3) + q.o)));
      final r = 0.8 + q.s * 1.8;
      final c = Offset(q.x * sz.width, q.y * sz.height);
      cv.drawCircle(c, r * 3, Paint()..color = col.withOpacity(0.12 * tw));
      cv.drawCircle(c, r, Paint()..color = col.withOpacity(tw));
    }
    final q = (t % 9) / 9;
    if (q < 0.14) {
      final u = q / 0.14;
      final a = Offset(sz.width * 0.1, sz.height * 0.12);
      final b = Offset(sz.width * 1.1, sz.height * 0.55);
      final pos = Offset.lerp(a, b, u)!;
      final dir = (b - a) / (b - a).distance;
      cv.drawLine(pos, pos - dir * 90, Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = col.withOpacity(0.8 * (1 - u)));
    }
  }

  void _lucioles(Canvas cv, Size sz, int n) {
    for (var i = 0; i < n && i < pts.length; i++) {
      final q = pts[i];
      final per = 6 + q.d * 6;
      final a = t / per * 2 * pi + q.o * 6;
      final c = Offset(q.x * sz.width + sin(a) * 60, q.y * sz.height + cos(a * 0.8) * 50);
      final g = 0.15 + 0.85 * (0.5 + 0.5 * sin(2 * pi * t / 2.4 + q.o * 6));
      final r = 3 + q.s * 3;
      cv.drawCircle(c, r * 4, Paint()..color = const Color(0xFFFFD60A).withOpacity(0.22 * g));
      cv.drawCircle(c, r, Paint()..color = const Color(0xFFFFD60A).withOpacity(g));
    }
  }

  void _neige(Canvas cv, Size sz, int n) {
    final col = noir ? Colors.white : const Color(0xFF8FB8FF);
    for (var i = 0; i < n && i < pts.length; i++) {
      final q = pts[i];
      final per = 7 + q.d * 7;
      final ph = ((t / per) + q.o) % 1.0;
      final x = q.x * sz.width + sin(ph * 2 * pi * 2 + i) * (10 + q.s * 20);
      final y = ph * (sz.height + 20) - 10;
      cv.drawCircle(Offset(x, y), 1.6 + q.s * 3.2, Paint()..color = col.withOpacity(0.85));
    }
  }

  @override
  bool shouldRepaint(covariant _FondPeintre o) => true;
}

// ───────────────────────── EFFETS PLEIN ÉCRAN ─────────────────────────

class CwFx {
  static OverlayEntry? _e;
  static final _regles = <MapEntry<RegExp, String>>[
    MapEntry(RegExp('no[eë]l|🎄|🎅|🎁'), 'xmas'),
    MapEntry(RegExp('🎉|🥳|🎊|f[ée]licitation|bravo|joyeux anniversaire|bonne ann[ée]e|bonne f[êe]te|congrat'), 'confetti'),
    MapEntry(RegExp('❤|💕|😍|🥰|💖|💗|💘|je t.aime|i love you|mon amour'), 'hearts'),
    MapEntry(RegExp('❄|⛄|☃|neige'), 'snow'),
    MapEntry(RegExp('⭐|🌟|✨|[ée]toile'), 'stars'),
    MapEntry(RegExp('🔥'), 'fire'),
  ];

  static String? detecter(String t) {
    final s = t.toLowerCase();
    for (final r in _regles) {
      if (r.key.hasMatch(s)) return r.value;
    }
    return null;
  }

  static void jouer(BuildContext ctx, String kind, {bool force = false}) {
    if (!(CW.on && (force || CW.b('cw_fx')))) return;
    final ov = Overlay.maybeOf(ctx, rootOverlay: true);
    if (ov == null) return;
    _e?.remove();
    _e = null;
    late OverlayEntry e;
    e = OverlayEntry(
        builder: (_) => CwFxCouche(kind, () {
              if (_e == e) {
                e.remove();
                _e = null;
              }
            }));
    _e = e;
    ov.insert(e);
  }
}

class _Part {
  double x = 0, delai = 0, duree = 1, taille = 10, rot = 0, derive = 0;
  Color? c;
  TextPainter? tp;
}

class CwFxCouche extends StatefulWidget {
  final String kind;
  final VoidCallback fin;
  const CwFxCouche(this.kind, this.fin, {super.key});
  @override
  State<CwFxCouche> createState() => _CwFxEtat();
}

class _CwFxEtat extends State<CwFxCouche> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 4200));
  final List<_Part> _parts = [];
  bool _monte = false;

  @override
  void initState() {
    super.initState();
    final r = Random();
    final k = widget.kind;
    _monte = k == 'hearts' || k == 'fire';
    const emj = <String, List<String>>{
      'hearts': ['❤️', '💖', '💕', '💗'],
      'snow': ['❄️', '❄'],
      'stars': ['⭐', '✨', '🌟'],
      'fire': ['🔥', '✨'],
      'xmas': ['🎄', '❄️', '⭐', '🎁', '✨'],
    };
    const cols = <Color>[Color(0xFFFF4D6D), Color(0xFFFFB703), Color(0xFF06D6A0), Color(0xFF118AB2), Color(0xFF9B5DE5), Color(0xFFFB5607)];
    final n = k == 'confetti' ? 70 : 26;
    for (var i = 0; i < n; i++) {
      final p = _Part();
      p.x = r.nextDouble();
      p.delai = r.nextDouble() * 0.3;
      p.duree = 0.45 + r.nextDouble() * 0.25;
      p.rot = r.nextDouble() * 6;
      p.derive = 20 + r.nextDouble() * 50;
      if (k == 'confetti') {
        p.taille = 6 + r.nextDouble() * 6;
        p.c = cols[r.nextInt(cols.length)];
      } else {
        final l = emj[k] ?? emj['stars']!;
        p.taille = 18 + r.nextDouble() * 16;
        p.tp = TextPainter(text: TextSpan(text: l[r.nextInt(l.length)], style: TextStyle(fontSize: p.taille)), textDirection: TextDirection.ltr)..layout();
      }
      _parts.add(p);
    }
    CW.haptic(2);
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.fin();
    });
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned.fill(
      child: IgnorePointer(
          child: AnimatedBuilder(
              animation: _c,
              builder: (_, __) => CustomPaint(size: Size.infinite, painter: _FxPeintre(_parts, _c.value, _monte)))));
}

class _FxPeintre extends CustomPainter {
  final List<_Part> parts;
  final double v;
  final bool monte;
  _FxPeintre(this.parts, this.v, this.monte);

  @override
  void paint(Canvas cv, Size sz) {
    for (final p in parts) {
      final t = ((v - p.delai) / p.duree).clamp(0.0, 1.0).toDouble();
      if (t <= 0 || t >= 1) continue;
      final y = monte ? sz.height * (1.08 - 1.2 * t) : sz.height * (-0.08 + 1.2 * t);
      final x = p.x * sz.width + sin(t * 2 * pi * 1.5 + p.rot) * p.derive;
      if (p.c != null) {
        cv.save();
        cv.translate(x, y);
        cv.rotate(p.rot + t * 8 * pi);
        cv.drawRect(Rect.fromCenter(center: Offset.zero, width: p.taille, height: p.taille * 1.6), Paint()..color = p.c!);
        cv.restore();
      } else if (p.tp != null) {
        p.tp!.paint(cv, Offset(x - p.tp!.width / 2, y - p.tp!.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FxPeintre o) => true;
}

// ───────────────────────── BOUTON ENVOYER ─────────────────────────

class CwEnvoi extends StatefulWidget {
  final bool plein;
  final VoidCallback onTap;
  const CwEnvoi({super.key, required this.plein, required this.onTap});
  @override
  State<CwEnvoi> createState() => _CwEnvoiEtat();
}

class _CwEnvoiEtat extends State<CwEnvoi> with TickerProviderStateMixin {
  late final AnimationController _f = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
  late final AnimationController _p = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));

  @override
  void initState() {
    super.initState();
    _regler();
  }

  @override
  void didUpdateWidget(CwEnvoi old) {
    super.didUpdateWidget(old);
    _regler();
  }

  void _regler() {
    if (widget.plein && CW.on) {
      if (!_p.isAnimating) _p.repeat(reverse: true);
    } else {
      _p.stop();
      _p.value = 0;
    }
  }

  @override
  void dispose() {
    _f.dispose();
    _p.dispose();
    super.dispose();
  }

  void _tap() {
    if (!widget.plein) return;
    CW.haptic(2);
    if (CW.on) _f.forward(from: 0);
    widget.onTap();
  }

  Widget _avion(double f) {
    var o = Offset.zero;
    var op = 1.0;
    if (f > 0 && f < 0.45) {
      final u = f / 0.45;
      o = Offset(30 * u, -30 * u);
      op = 1 - u;
    } else if (f >= 0.45 && f < 1) {
      final u = (f - 0.45) / 0.55;
      o = Offset(-30 * (1 - u), 30 * (1 - u));
      op = u;
    }
    return Opacity(
        opacity: op.clamp(0.0, 1.0).toDouble(),
        child: Transform.translate(offset: o, child: Icon(Icons.send_rounded, size: 22, color: widget.plein ? Colors.white : clair.withOpacity(0.4))));
  }

  @override
  Widget build(BuildContext context) => SizedBox(
      width: 48,
      height: 48,
      child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
        AnimatedBuilder(
            animation: _f,
            builder: (_, __) {
              final t = _f.value;
              if (t <= 0 || t >= 1) return const SizedBox.shrink();
              return Container(
                  width: 48 + 40 * t,
                  height: 48 + 40 * t,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _violet.withOpacity((1 - t) * 0.8), width: 2)));
            }),
        AnimatedBuilder(
            animation: Listenable.merge([_f, _p]),
            builder: (_, __) {
              final f = _f.value;
              final base = widget.plein ? (CW.on ? 1 + 0.07 * _p.value : 1.0) : 0.85;
              final sc = base * (f == 0 ? 1.0 : (1 - 0.18 * sin(f * pi)));
              return Transform.scale(
                  scale: sc,
                  child: GestureDetector(
                      onTap: _tap,
                      child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(colors: widget.plein ? const [_violet, Color(0xFFEC4899)] : [surface, surface]),
                              boxShadow: widget.plein ? [BoxShadow(color: _violet.withOpacity(0.5), blurRadius: 16)] : []),
                          child: Center(child: _avion(f)))));
            }),
      ]));
}

// ───────────────────────── BOUTON « DESCENDRE » ─────────────────────────

class CwDown extends StatefulWidget {
  final ScrollController c;
  final ValueNotifier<int> nonLus;
  const CwDown(this.c, this.nonLus, {super.key});
  @override
  State<CwDown> createState() => _CwDownEtat();
}

class _CwDownEtat extends State<CwDown> {
  bool loin = false;

  @override
  void initState() {
    super.initState();
    widget.c.addListener(_l);
  }

  @override
  void dispose() {
    widget.c.removeListener(_l);
    super.dispose();
  }

  void _l() {
    if (!widget.c.hasClients) return;
    final o = widget.c.offset;
    final l = o > 260;
    if (o < 140 && widget.nonLus.value != 0) widget.nonLus.value = 0;
    if (l != loin && mounted) setState(() => loin = l);
  }

  @override
  Widget build(BuildContext context) => AnimatedScale(
      scale: (loin && CW.on && CW.b('cw_down')) ? 1 : 0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutBack,
      child: GestureDetector(
          onTap: () {
            CW.haptic(0);
            widget.c.animateTo(0, duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic);
            widget.nonLus.value = 0;
          },
          child: Stack(clipBehavior: Clip.none, children: [
            Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(shape: BoxShape.circle, color: surface, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 14, offset: const Offset(0, 5))]),
                child: const Icon(Icons.keyboard_arrow_down_rounded, color: _violet, size: 30)),
            Positioned(
                top: -6,
                right: -4,
                child: ValueListenableBuilder<int>(
                    valueListenable: widget.nonLus,
                    builder: (_, n, __) => n == 0
                        ? const SizedBox.shrink()
                        : Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            constraints: const BoxConstraints(minWidth: 20),
                            decoration: BoxDecoration(color: const Color(0xFFFF3B5C), borderRadius: BorderRadius.circular(10)),
                            child: Text(n > 99 ? '99+' : '$n', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800))))),
          ])));
}

// ───────────────────────── PAGE DE RÉGLAGES ─────────────────────────

class CwReglages extends StatelessWidget {
  const CwReglages({super.key});

  static const _inter = ['Discret', 'Normal', 'Intense'];
  static const _opts = <List<String>>[
    ['cw_anim', 'Animations', 'Active toutes les animations de discussion'],
    ['cw_fx', 'Effets plein écran', 'Confettis, cœurs, neige… selon le message'],
    ['cw_big', 'Gros emojis', 'Un message d’emojis seuls s’affiche en grand'],
    ['cw_down', 'Bouton « descendre »', 'Avec compteur de nouveaux messages'],
    ['cw_hap', 'Vibration légère', 'Retour tactile à l’envoi et à la réception'],
  ];
  static const _essais = <List<String>>[
    ['🎉', 'Confettis', 'confetti'],
    ['❤️', 'Cœurs', 'hearts'],
    ['❄️', 'Neige', 'snow'],
    ['🎄', 'Noël', 'xmas'],
    ['⭐', 'Étoiles', 'stars'],
    ['🔥', 'Feu', 'fire'],
  ];

  Widget _titre(String s) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
      child: Text(s.toUpperCase(), style: TextStyle(color: doux, fontSize: 12.5, fontWeight: FontWeight.w800, letterSpacing: 0.8)));

  Widget _grille(List<CwOpt> l, String actuel, void Function(String) f) => GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.35,
      children: [
        for (final o in l)
          _Carte(o, o.id == actuel, () {
            CW.haptic(1);
            if (!CW.on) CW.setB('cw_anim', true);
            f(o.id);
          })
      ]);

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
      valueListenable: CW.rev,
      builder: (_, __, ___) => Scaffold(
            backgroundColor: fond,
            appBar: AppBar(
                backgroundColor: fond,
                foregroundColor: clair,
                elevation: 0,
                title: const Text('Animations des discussions', style: TextStyle(fontWeight: FontWeight.w800))),
            body: ListView(padding: const EdgeInsets.fromLTRB(14, 4, 14, 40), children: [
              const _Apercu(),
              _titre('Style d’entrée'),
              _grille(CW.styles, CW.style, (id) => CW.setS('cw_style', id)),
              _titre('Fond animé'),
              _grille(CW.fonds, CW.fondType, (id) => CW.setS('cw_fond', id)),
              _titre('Intensité'),
              Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: clair.withOpacity(0.08), borderRadius: BorderRadius.circular(16)),
                  child: Row(children: [
                    for (var k = 0; k < 3; k++)
                      Expanded(
                          child: GestureDetector(
                              onTap: () {
                                CW.haptic(1);
                                CW.setI('cw_int', k);
                              },
                              child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  padding: const EdgeInsets.symmetric(vertical: 11),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      gradient: CW.inten == k ? const LinearGradient(colors: [_violet, _rose]) : null),
                                  child: Center(child: Text(_inter[k], style: TextStyle(fontWeight: FontWeight.w700, color: CW.inten == k ? Colors.white : clair))))))
                  ])),
              _titre('Options'),
              Container(
                  decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(18)),
                  child: Column(children: [
                    for (final o in _opts)
                      SwitchListTile(
                          value: CW.b(o[0]),
                          activeColor: _violet,
                          title: Text(o[1], style: TextStyle(color: clair, fontWeight: FontWeight.w700, fontSize: 15)),
                          subtitle: Text(o[2], style: TextStyle(color: doux, fontSize: 12)),
                          onChanged: (v) {
                            CW.haptic(1);
                            CW.setB(o[0], v);
                          })
                  ])),
              _titre('Essayer un effet plein écran'),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final e in _essais)
                  ActionChip(
                      backgroundColor: surface,
                      label: Text('${e[0]} ${e[1]}', style: TextStyle(color: clair, fontWeight: FontWeight.w600)),
                      onPressed: () {
                        CW.haptic(1);
                        CwFx.jouer(context, e[2], force: true);
                      })
              ]),
              _titre('Jeu'),
              Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFF1B3A8A), Color(0xFF7A4DFF)])),
                  child: Row(children: [
                    const Text('🫧', style: TextStyle(fontSize: 34)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Éclater les bulles', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                      Text('Record : ${CW.i('cw_best', 0)} · 30 secondes', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ])),
                    FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF4A2FD0)),
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CwJeu())),
                        child: const Text('Jouer', style: TextStyle(fontWeight: FontWeight.w800))),
                  ])),
              const SizedBox(height: 22),
              OutlinedButton(
                  style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFD62846), side: const BorderSide(color: Color(0x73D62846)), padding: const EdgeInsets.symmetric(vertical: 13)),
                  onPressed: () {
                    for (final k in ['cw_anim', 'cw_style', 'cw_int', 'cw_fond', 'cw_fx', 'cw_big', 'cw_down', 'cw_hap']) {
                      memoire.remove(k);
                    }
                    CW.haptic(2);
                    CW.rev.value++;
                  },
                  child: const Text('Rétablir les réglages par défaut')),
            ]),
          ));
}

class _Carte extends StatelessWidget {
  final CwOpt o;
  final bool sel;
  final VoidCallback onTap;
  const _Carte(this.o, this.sel, this.onTap);

  @override
  Widget build(BuildContext context) => GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: sel ? _violet.withOpacity(0.14) : surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: sel ? _violet : Colors.transparent, width: 2)),
          child: Stack(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(o.ico, style: const TextStyle(fontSize: 24)),
              const SizedBox(height: 4),
              Text(o.nom, style: TextStyle(color: clair, fontWeight: FontWeight.w800, fontSize: 15)),
              Text(o.desc, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: doux, fontSize: 11.5, height: 1.25)),
            ]),
            Positioned(
                top: 0,
                right: 0,
                child: AnimatedScale(
                    scale: sel ? 1 : 0,
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutBack,
                    child: const CircleAvatar(radius: 10, backgroundColor: _violet, child: Icon(Icons.check, size: 14, color: Colors.white)))),
          ])));
}

/// Aperçu en direct : mini-discussion avec le fond et le style choisis.
class _Apercu extends StatefulWidget {
  const _Apercu();
  @override
  State<_Apercu> createState() => _ApercuEtat();
}

class _ApercuEtat extends State<_Apercu> {
  int _n = 0;

  @override
  void initState() {
    super.initState();
    CW.rev.addListener(_rejouer);
  }

  @override
  void dispose() {
    CW.rev.removeListener(_rejouer);
    super.dispose();
  }

  void _rejouer() {
    if (mounted) setState(() => _n++);
  }

  Widget _bulle(String t, bool moi) => Container(
      constraints: const BoxConstraints(maxWidth: 230),
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
          gradient: moi ? const LinearGradient(colors: [_violet, _rose]) : null,
          color: moi ? null : surface,
          borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(moi ? 18 : 4),
              bottomRight: Radius.circular(moi ? 4 : 18))),
      child: Text(t, style: TextStyle(color: moi ? Colors.white : clair, fontSize: 14.5)));

  @override
  Widget build(BuildContext context) {
    const textes = ['Salut ! Tu es dispo ce soir ? 👋', 'Oui, on se retrouve à 19h 🔥', 'Parfait, bravo 🎉'];
    return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), gradient: const LinearGradient(colors: [_violet, _rose, _cyan2])),
        child: Column(children: [
          ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                  height: 270,
                  color: fond,
                  child: Stack(children: [
                    const Positioned.fill(child: CwFond()),
                    Column(children: [
                      Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(children: [
                            const CircleAvatar(radius: 14, backgroundColor: _violet, child: Text('F', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold))),
                            const SizedBox(width: 8),
                            Text('Aperçu en direct', style: TextStyle(color: clair, fontWeight: FontWeight.w800)),
                          ])),
                      Expanded(
                          child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                                for (var i = 0; i < 3; i++)
                                  Align(
                                      alignment: i == 1 ? Alignment.centerRight : Alignment.centerLeft,
                                      child: CwEntree(
                                          key: ValueKey('ap$_n-$i'),
                                          moi: i == 1,
                                          spec: CwSpec(CW.styleChoisi(), 350 + i * 800),
                                          child: _bulle(textes[i], i == 1))),
                              ]))),
                      Container(
                          margin: const EdgeInsets.fromLTRB(10, 6, 10, 10),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(22), border: Border.all(color: _violet.withOpacity(0.35))),
                          child: Row(children: [
                            Expanded(child: Text('Écris un message…', style: TextStyle(color: clair.withOpacity(0.5), fontSize: 13))),
                            const Icon(Icons.send_rounded, color: _violet, size: 20),
                          ])),
                    ]),
                  ]))),
          TextButton.icon(
              onPressed: () {
                CW.haptic(1);
                _rejouer();
              },
              icon: const Icon(Icons.play_arrow_rounded, color: Colors.white),
              label: const Text('Rejouer l’aperçu', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
        ]));
  }
}

// ───────────────────────── JEU : ÉCLATER LES BULLES ─────────────────────────

class _Bul {
  double x = 0, y = 0, r = 30, vy = 100, ph = 0, hue = 0, pop = -1;
  int k = 0; // 0 normale, 1 étoile (+5), 2 bombe (-3)
}

class _Flo {
  final String txt;
  final double x;
  double y;
  final bool neg;
  double age = 0;
  _Flo(this.txt, this.x, this.y, this.neg);
}

class _Etin {
  double x, y, vx, vy, age = 0;
  final Color c;
  _Etin(this.x, this.y, this.vx, this.vy, this.c);
}

class CwJeu extends StatefulWidget {
  final void Function(String)? onPartage;
  const CwJeu({super.key, this.onPartage});
  @override
  State<CwJeu> createState() => _CwJeuEtat();
}

class _CwJeuEtat extends State<CwJeu> with SingleTickerProviderStateMixin {
  static const dureeJeu = 30.0;
  late final Ticker _tk;
  final Random _rnd = Random();
  final List<_Bul> bs = [];
  final List<_Flo> fl = [];
  final List<_Etin> et = [];
  Duration _last = Duration.zero;
  int phase = 0; // 0 compte à rebours, 1 jeu, 2 fin
  double tCompte = 3.0;
  int _dernierCompte = 4;
  double tJeu = 0;
  double prochain = 0.2;
  double choc = 0;
  int score = 0, combo = 0, pops = 0;
  bool record = false;
  Size zone = Size.zero;

  @override
  void initState() {
    super.initState();
    _tk = createTicker(_tick)..start();
  }

  @override
  void dispose() {
    _tk.dispose();
    super.dispose();
  }

  void _reset() {
    bs.clear();
    fl.clear();
    et.clear();
    phase = 0;
    tCompte = 3.0;
    _dernierCompte = 4;
    tJeu = 0;
    prochain = 0.2;
    choc = 0;
    score = 0;
    combo = 0;
    pops = 0;
    record = false;
  }

  void _tick(Duration d) {
    final dt = ((d - _last).inMicroseconds / 1e6).clamp(0.0, 0.05).toDouble();
    _last = d;
    if (zone.height <= 0 || !mounted) return;
    if (phase == 0) {
      tCompte -= dt;
      final c = tCompte.ceil();
      if (c != _dernierCompte && c > 0) {
        _dernierCompte = c;
        CW.haptic(1);
      }
      if (tCompte <= 0) {
        phase = 1;
        CW.haptic(2);
      }
    } else if (phase == 1) {
      tJeu += dt;
      if (tJeu >= dureeJeu) {
        _fin();
      } else {
        prochain -= dt;
        if (prochain <= 0) {
          final p = tJeu / dureeJeu;
          _spawn(p);
          prochain = (0.64 - 0.36 * p) * (0.7 + _rnd.nextDouble() * 0.5);
        }
      }
    }
    for (final b in bs) {
      if (b.pop < 0) {
        b.y -= b.vy * dt;
        b.ph += dt * 2.2;
      } else {
        b.pop += dt * 4;
      }
    }
    bs.removeWhere((b) => (b.pop < 0 && b.y < -b.r * 2) || b.pop > 1);
    for (final f in fl) {
      f.age += dt;
    }
    fl.removeWhere((f) => f.age > 0.85);
    for (final e in et) {
      e.x += e.vx * dt;
      e.y += e.vy * dt;
      e.vy += 380 * dt;
      e.age += dt;
    }
    et.removeWhere((e) => e.age > 0.7);
    choc = max(0.0, choc - dt * 3);
    setState(() {});
  }

  void _spawn(double p) {
    final r0 = _rnd.nextDouble();
    final k = r0 < 0.08 ? 1 : (r0 < 0.16 ? 2 : 0);
    final rad = k == 1 ? 30.0 : (k == 2 ? 31.0 : 29 + _rnd.nextDouble() * 25);
    var d = (3.6 + _rnd.nextDouble() * 2.0) * (1 - 0.38 * p);
    if (k == 1) d *= 0.72;
    final b = _Bul();
    b.r = rad;
    b.x = rad + _rnd.nextDouble() * max(1.0, zone.width - 2 * rad);
    b.y = zone.height + rad;
    b.vy = (zone.height + 2 * rad) / d;
    b.k = k;
    b.hue = _rnd.nextDouble() * 360;
    b.ph = _rnd.nextDouble() * 6;
    bs.add(b);
  }

  void _tap(Offset p) {
    if (phase != 1) return;
    _Bul? cible;
    for (final b in bs.reversed) {
      if (b.pop < 0 && (Offset(b.x, b.y) - p).distance <= b.r + 8) {
        cible = b;
        break;
      }
    }
    if (cible == null) {
      combo = 0;
      return;
    }
    final b = cible;
    b.pop = 0;
    final mult = min(4, 1 + combo ~/ 5);
    var pts = b.k == 1 ? 5 : (b.k == 2 ? -3 : 1);
    if (pts > 0) {
      combo++;
      pts *= mult;
      pops++;
      CW.haptic(b.k == 1 ? 2 : 0);
    } else {
      combo = 0;
      choc = 1;
      CW.haptic(3);
    }
    score = max(0, score + pts);
    fl.add(_Flo('${pts > 0 ? '+' : ''}$pts', b.x, b.y, pts < 0));
    final col = b.k == 2 ? const Color(0xFFFF6B81) : (b.k == 1 ? _or : HSLColor.fromAHSL(1, b.hue, 0.9, 0.65).toColor());
    for (var i = 0; i < 8; i++) {
      final a = _rnd.nextDouble() * 2 * pi;
      final v = 90 + _rnd.nextDouble() * 150;
      et.add(_Etin(b.x, b.y, cos(a) * v, sin(a) * v - 80, col));
    }
  }

  void _fin() {
    phase = 2;
    bs.clear();
    final best = CW.i('cw_best', 0);
    record = score > best && score > 0;
    if (score > best) memoire.setInt('cw_best', score);
    CW.haptic(2);
    if (record) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) CwFx.jouer(context, 'confetti', force: true);
      });
    }
  }

  String get _titre => score < 10 ? 'Échauffement 🙂' : score < 25 ? 'Pas mal ! 👍' : score < 45 ? 'Excellent ! 🔥' : 'Maître des bulles 🧙';

  @override
  Widget build(BuildContext context) {
    final mult = min(4, 1 + combo ~/ 5);
    return Scaffold(
        body: Container(
            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0A1B3D), Color(0xFF1B3A8A), Color(0xFF5B2A9A)])),
            child: SafeArea(child: LayoutBuilder(builder: (ctx, cs) {
              zone = Size(cs.maxWidth, cs.maxHeight);
              return Stack(children: [
                Positioned.fill(
                    child: Transform.translate(
                        offset: Offset(sin(choc * 40) * 10 * choc, 0),
                        child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapDown: (d) => _tap(d.localPosition),
                            child: CustomPaint(painter: _JeuPeintre(bs, fl, et), size: Size.infinite)))),
                Positioned(
                    top: 6,
                    left: 8,
                    right: 14,
                    child: Row(children: [
                      IconButton(icon: const Icon(Icons.close_rounded, color: Colors.white), onPressed: () => Navigator.pop(context)),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('$score', style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900, height: 1)),
                        const Text('points', style: TextStyle(color: Colors.white60, fontSize: 11)),
                      ]),
                      Expanded(child: Center(child: Text(combo >= 5 ? '×$mult · série $combo' : '', style: const TextStyle(color: _or, fontWeight: FontWeight.w800)))),
                      Text('Record ${CW.i('cw_best', 0)}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ])),
                Positioned(
                    top: 62,
                    left: 14,
                    right: 14,
                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(value: phase == 0 ? 1.0 : (1 - tJeu / dureeJeu).clamp(0.0, 1.0).toDouble(), minHeight: 8, backgroundColor: Colors.white24, valueColor: const AlwaysStoppedAnimation<Color>(_or)))),
                if (phase == 0)
                  Center(
                      child: TweenAnimationBuilder<double>(
                          key: ValueKey(tCompte.ceil()),
                          tween: Tween(begin: 0.3, end: 1.0),
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutBack,
                          builder: (_, v, c) => Transform.scale(scale: v, child: Opacity(opacity: v.clamp(0.0, 1.0).toDouble(), child: c)),
                          child: Text('${max(1, tCompte.ceil())}', style: const TextStyle(color: Colors.white, fontSize: 110, fontWeight: FontWeight.w900)))),
                if (phase == 2) _carteFin(),
              ]);
            }))));
  }

  Widget _carteFin() => Positioned.fill(
      child: Container(
          color: const Color(0x99050C28),
          padding: const EdgeInsets.all(20),
          child: Center(
              child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.8, end: 1.0),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutBack,
                  builder: (_, v, c) => Transform.scale(scale: v, child: Opacity(opacity: v.clamp(0.0, 1.0).toDouble(), child: c)),
                  child: Container(
                      constraints: const BoxConstraints(maxWidth: 340),
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const Text('🫧', style: TextStyle(fontSize: 44)),
                        Text(_titre, style: const TextStyle(color: Color(0xFF0B141A), fontSize: 22, fontWeight: FontWeight.w800)),
                        Text('$score', style: const TextStyle(color: _violet, fontSize: 64, fontWeight: FontWeight.w900, height: 1.1)),
                        Text('${record ? '🏆 Nouveau record !' : 'Record : ${CW.i('cw_best', 0)}'} · $pops bulles éclatées', style: const TextStyle(color: Color(0xFF65676B), fontSize: 14)),
                        const SizedBox(height: 14),
                        SizedBox(width: double.infinity, child: FilledButton(style: FilledButton.styleFrom(backgroundColor: _violet, padding: const EdgeInsets.symmetric(vertical: 13)), onPressed: () => setState(_reset), child: const Text('Rejouer', style: TextStyle(fontWeight: FontWeight.w800)))),
                        if (widget.onPartage != null)
                          SizedBox(
                              width: double.infinity,
                              child: TextButton(
                                  onPressed: () {
                                    widget.onPartage!('🫧 J’ai fait $score points aux bulles en 30 s ! Tu peux faire mieux ?');
                                    Navigator.pop(context);
                                  },
                                  child: const Text('Envoyer mon score', style: TextStyle(fontWeight: FontWeight.w700)))),
                        SizedBox(width: double.infinity, child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer', style: TextStyle(color: Color(0xFF65676B))))),
                      ]))))));
}

class _JeuPeintre extends CustomPainter {
  final List<_Bul> bs;
  final List<_Flo> fl;
  final List<_Etin> et;
  _JeuPeintre(this.bs, this.fl, this.et);

  static TextPainter? _etoile, _bombe;
  static TextPainter _tp(String s, double fs) => TextPainter(text: TextSpan(text: s, style: TextStyle(fontSize: fs)), textDirection: TextDirection.ltr)..layout();

  @override
  void paint(Canvas cv, Size sz) {
    _etoile ??= _tp('⭐', 30);
    _bombe ??= _tp('💣', 32);
    for (final b in bs) {
      final popping = b.pop >= 0;
      final s = popping ? 1 + 0.6 * b.pop : 1.0;
      final alpha = popping ? (1 - b.pop).clamp(0.0, 1.0).toDouble() : 1.0;
      final w = sin(b.ph);
      cv.save();
      cv.translate(b.x, b.y);
      cv.scale((1 + 0.04 * w) * s, (1 - 0.04 * w) * s);
      final rect = Rect.fromCircle(center: Offset.zero, radius: b.r);
      List<Color> cols;
      if (b.k == 1) {
        cols = const [Color(0xFFFFF6C2), Color(0xFFFFD60A), Color(0xFFFF9F1C)];
      } else if (b.k == 2) {
        cols = const [Color(0xFF666666), Color(0xFF111111), Color(0xFF000000)];
      } else {
        cols = [Colors.white, HSLColor.fromAHSL(0.92, b.hue, 0.95, 0.78).toColor(), HSLColor.fromAHSL(0.78, b.hue, 0.9, 0.55).toColor()];
      }
      final glow = b.k == 1 ? const Color(0xFFFFD60A) : (b.k == 2 ? const Color(0xFFFF3C5A) : HSLColor.fromAHSL(1, b.hue, 0.9, 0.6).toColor());
      cv.drawCircle(Offset.zero, b.r * 1.25, Paint()..color = glow.withOpacity(0.14 * alpha));
      final paint = Paint()
        ..shader = RadialGradient(center: const Alignment(-0.35, -0.4), radius: 1.0, colors: cols, stops: const [0.0, 0.25, 1.0]).createShader(rect);
      if (popping) paint.colorFilter = ColorFilter.mode(Colors.white.withOpacity(alpha), BlendMode.modulate);
      cv.drawCircle(Offset.zero, b.r, paint);
      if (b.k == 1) _etoile!.paint(cv, Offset(-_etoile!.width / 2, -_etoile!.height / 2));
      if (b.k == 2) _bombe!.paint(cv, Offset(-_bombe!.width / 2, -_bombe!.height / 2));
      cv.restore();
    }
    for (final e in et) {
      cv.drawCircle(Offset(e.x, e.y), 3.2, Paint()..color = e.c.withOpacity((1 - e.age / 0.7).clamp(0.0, 1.0).toDouble()));
    }
    for (final f in fl) {
      final a = (1 - f.age / 0.85).clamp(0.0, 1.0).toDouble();
      final tp = TextPainter(
          text: TextSpan(text: f.txt, style: TextStyle(color: (f.neg ? const Color(0xFFFF6B81) : Colors.white).withOpacity(a), fontSize: 24, fontWeight: FontWeight.w800, shadows: const [Shadow(blurRadius: 8, color: Colors.black45)])),
          textDirection: TextDirection.ltr)
        ..layout();
      tp.paint(cv, Offset(f.x - tp.width / 2, f.y - f.age * 150 - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _JeuPeintre o) => true;
}
