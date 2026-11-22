// Small labels: `.chip`, `.pill`, `.mini`, `.bdg`, the rail ribbon tags ("Best Value!", "FREE"),
// the offer corner `.tag`, the `.pips` roll bar.

import 'package:flutter/widgets.dart';
import 'text.dart';
import 'tokens.dart';

/// `.chip`: gold-rimmed rosewood label (padding 2 6 1, radius 8, `.st` text).
class KitChip extends StatelessWidget {
  final String text;
  final Color color;
  final double size;
  final bool thin;
  const KitChip(this.text, {super.key, this.color = K.goldEdge, this.size = 11, this.thin = false});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(6, 1, 6, 2),
        decoration: BoxDecoration(
          gradient: KGrad.roseV,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: K.goldRim, width: 1.5),
          boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)],
        ),
        child: thin ? St.thin(text, size: size, color: color) : St(text, size: size, color: color),
      );
}

/// `.pill`: a 24 px tall rosewood pill (icon + label), e.g. "38,420 power", the tap hints.
class KitPill extends StatelessWidget {
  final List<Widget> children;
  final double height;
  final EdgeInsets padding;
  final Gradient gradient;
  final List<BoxShadow> extraShadow;
  final double gap;
  const KitPill({super.key, required this.children, this.height = 24, this.padding = const EdgeInsets.fromLTRB(6, 0, 9, 0),
      this.gradient = KGrad.roseV, this.extraShadow = const [], this.gap = 5});
  @override
  Widget build(BuildContext context) => Container(
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(height / 2),
          border: Border.all(color: K.goldRim, width: 1.5),
          boxShadow: [
            const BoxShadow(color: K.rose, spreadRadius: 1),
            ...extraShadow,
            const BoxShadow(color: K.shadow50, offset: Offset(0, 2), spreadRadius: 1),
          ],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(width: gap), children[i]],
        ]),
      );
}

enum MiniTone { plain, jade, red, violet, gold }

/// `.mini`: a 15 px tag on a dark well (`.mini.j / .r / .v / .g`).
class KitMini extends StatelessWidget {
  final String text;
  final MiniTone tone;
  final Widget? icon;
  const KitMini(this.text, {super.key, this.tone = MiniTone.plain, this.icon});
  @override
  Widget build(BuildContext context) {
    final (border, color) = switch (tone) {
      MiniTone.plain => (K.roseRim, K.tan),
      MiniTone.jade => (K.jade2, const Color(0xFFB8FFE0)),
      MiniTone.red => (const Color(0xFFE0533D), K.hpText),
      MiniTone.violet => (K.vio2, K.vioText),
      MiniTone.gold => (K.goldEdge, K.goldEdge),
    };
    return Container(
      height: 15 + 3,
      padding: const EdgeInsets.fromLTRB(6, 0.5, 6, 0.5),
      decoration: BoxDecoration(color: const Color(0xBF1A0804), borderRadius: BorderRadius.circular(7), border: Border.all(color: border, width: 1.5)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[icon!, const SizedBox(width: 3)],
        Text(text, maxLines: 1, softWrap: false, style: baloo(10, color: color, height: 1.5)),
      ]),
    );
  }
}

/// `.bdg`: the red notification badge (number or "!") on rail icons and tabs.
class KitBadge extends StatelessWidget {
  final String text;
  const KitBadge(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 21),
        height: 21,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: KGrad.badge,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: K.white, width: 2),
          boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5), BoxShadow(color: K.shadow50, offset: Offset(0, 2), spreadRadius: 1.5)],
        ),
        child: Text(text, maxLines: 1, style: baloo(12.5, height: 17 / 12.5)),
      );
}

/// A bright ribbon tag on a rail icon: "Best Value!" (orange, tilted) or "FREE" (green).
class RibbonTag extends StatelessWidget {
  final String text;
  final List<Color> colors;
  final double size;
  final EdgeInsets padding;
  final double radius;
  const RibbonTag(this.text, {super.key, required this.colors, this.size = 10.5, this.padding = const EdgeInsets.fromLTRB(7, 2, 7, 3), this.radius = 10});
  const RibbonTag.bestValue(this.text, {super.key})
      : colors = const [K.gold2, Color(0xFFF07A1A)], size = 10.5, padding = const EdgeInsets.fromLTRB(7, 2, 7, 3), radius = 10;
  const RibbonTag.free(this.text, {super.key})
      : colors = const [Color(0xFF9AFF6A), Color(0xFF2FA01A)], size = 10, padding = const EdgeInsets.fromLTRB(6, 1, 6, 2), radius = 8;
  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: K.rose, width: 2),
        ),
        child: St(text, size: size),
      );
}

enum TagTone { red, jade, gold }

/// `.tag`: the corner flag on offer cards ("ONE-TIME", "PERMANENT", "FREE TODAY").
class CornerTag extends StatelessWidget {
  final String text;
  final TagTone tone;
  const CornerTag(this.text, {super.key, this.tone = TagTone.red});
  @override
  Widget build(BuildContext context) {
    final colors = switch (tone) {
      TagTone.red => const [K.lac1, K.lac2, Color(0xFF8A0E06)],
      TagTone.jade => const [K.jadeBar1, K.jadeBar2, K.jade3],
      TagTone.gold => const [K.gold1, K.gold2, K.gold3],
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 2, 8, 3),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors, stops: const [0, .6, 1]),
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(9)),
        border: const Border(top: BorderSide(color: K.rose, width: 2), right: BorderSide(color: K.rose, width: 2), bottom: BorderSide(color: K.rose, width: 2)),
      ),
      child: St(text, size: 10, spacing: .6, color: tone == TagTone.gold ? const Color(0xFF4A2A08) : K.white),
    );
  }
}

/// `.pips`: a 5-pip roll bar (accessory stats, quest steps).
class Pips extends StatelessWidget {
  final int on, total;
  final List<Color> fill;
  final bool round;
  const Pips(this.on, {super.key, this.total = 5, this.fill = const [K.goldEdge, K.goldDeep], this.round = false});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) SizedBox(width: round ? 3 : 2),
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: i < on ? null : K.rose3,
              gradient: i < on ? LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: fill) : null,
              borderRadius: BorderRadius.circular(round ? 4 : 2),
              border: Border.all(color: i < on ? fill.first : K.roseRim, width: round ? 1.5 : 1),
            ),
          ),
        ],
      ]);
}
