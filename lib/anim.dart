import 'sons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class Apparait extends StatelessWidget {
  final Widget child;
  final int delai;
  const Apparait(this.child, {super.key, this.delai = 0});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 550 + delai),
      curve: Interval(delai / (550 + delai), 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (_, v, c) => Opacity(
          opacity: v, child: Transform.translate(offset: Offset(0, 30 * (1 - v)), child: c)));
}

class Presse extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const Presse({super.key, required this.child, required this.onTap});
  @override
  State<Presse> createState() => _P();
}

class _P extends State<Presse> {
  bool bas = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
      onTapDown: (_) => setState(() => bas = true),
      onTapUp: (_) => setState(() => bas = false),
      onTapCancel: () => setState(() => bas = false),
      onTap: () {
        HapticFeedback.mediumImpact();
        widget.onTap();
      },
      child: AnimatedScale(scale: bas ? 0.90 : 1, duration: Duration(milliseconds: bas ? 70 : 320), curve: bas ? Curves.easeOut : Curves.elasticOut, child: widget.child));
}

class Flotte extends StatefulWidget {
  final Widget child;
  const Flotte(this.child, {super.key});
  @override
  State<Flotte> createState() => _F();
}

class _F extends State<Flotte> with SingleTickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  @override
  void dispose() {
    a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: a,
      child: widget.child,
      builder: (_, c) => Transform.translate(offset: Offset(0, -8 * Curves.easeInOut.transform(a.value)), child: c));
}

class Fondu extends StatefulWidget {
  final int page;
  final Widget child;
  const Fondu(this.page, this.child, {super.key});
  @override
  State<Fondu> createState() => _G();
}

class _G extends State<Fondu> with SingleTickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: const Duration(milliseconds: 350), value: 1);
  @override
  void didUpdateWidget(Fondu old) {
    super.didUpdateWidget(old);
    if (old.page != widget.page) a.forward(from: 0);
  }

  @override
  void dispose() {
    a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
      opacity: a,
      child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.05), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
          child: ScaleTransition(scale: Tween(begin: .96, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: widget.child)));
}
