// Small labels: `.chip`, `.pill`, `.mini` (B · hanging plaques, kit/shapes.dart), `.bdg`, the rail ribbon tags ("Best Value!", "FREE"),
// the offer corner `.tag`, the `.pips` roll bar.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'shapes.dart';
import 'text.dart';
import 'tokens.dart';

/// `.chip`: a small B · hanging plaque label ("MO 5", "Grove Z3", `.st` text). [tone] is the plaque fill
/// (rosewood by default); [color] the text colour.
class KitChip extends StatelessWidget {
  final String text;
  final Color color;
  final double size;
  final bool thin;
  final ShapeTone tone;
  const KitChip(this.text, {super.key, this.color = K.goldEdge, this.size = 11, this.thin = false, this.tone = ShapeTone.rose});
  @override
  Widget build(BuildContext context) => PlaqueBox(
        tone: tone,
        height: (size + 9).roundToDouble(),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: thin ? St.thin(text, size: size, color: color) : St(text, size: size, color: color),
      );
}

/// `.pill` (now a B · hanging plaque, the pill redesign of 2026-11-29): a 24 px info container (icon +
/// value), e.g. "38,420 power", the tap hints. [padding] is the room between the end caps and the content;
/// [extraShadow] glows behind the plaque body.
class KitPill extends StatelessWidget {
  final List<Widget> children;
  final double height;
  final EdgeInsets padding;
  final ShapeTone tone;
  final List<BoxShadow> extraShadow;
  final double gap;
  const KitPill({super.key, required this.children, this.height = 24, this.padding = const EdgeInsets.fromLTRB(6, 0, 9, 0),
      this.tone = ShapeTone.rose, this.extraShadow = const [], this.gap = 5});
  @override
  Widget build(BuildContext context) {
    // the old pill's inner room minus what its round ends ate: content keeps ~3 px clear of each cap
    final inner = EdgeInsets.fromLTRB(_room(padding.left), 0, _room(padding.right), 0);
    Widget w = PlaqueBox(tone: tone, height: height, padding: inner, child: Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(width: gap), children[i]],
    ]));
    if (extraShadow.isNotEmpty) {
      final cap = plaqueCap(height);
      w = Stack(children: [
        Positioned(left: cap, right: cap, top: 2, bottom: 2,
            child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(3), boxShadow: extraShadow))),
        w,
      ]);
    }
    return w;
  }

  static double _room(double p) => (p - 3).clamp(3.0, 8.0);
}

/// The [PlaqueBox] padding that keeps the content where an old 1.5 px-rimmed pill of [height] with
/// [old] padding had it (so a converted chip keeps its width).
EdgeInsets plaquePadFor(EdgeInsets old, double height, {bool caps = true}) {
  final cap = caps ? plaqueCap(height) : 0.0;
  double f(double v) => math.max(2.0, v + 3.5 - cap);
  return EdgeInsets.fromLTRB(f(old.left), 0, f(old.right), 0);
}

enum MiniTone { plain, jade, red, violet, gold }

/// `.mini`: a small B · hanging plaque tag (`.mini.j / .r / .v / .g`): a dark well for plain, the tone's
/// fill otherwise.
class KitMini extends StatelessWidget {
  final String text;
  final MiniTone tone;
  final Widget? icon;
  const KitMini(this.text, {super.key, this.tone = MiniTone.plain, this.icon});
  @override
  Widget build(BuildContext context) {
    final (shape, color) = switch (tone) {
      MiniTone.plain => (ShapeTone.well, K.tan),
      MiniTone.jade => (ShapeTone.jade, K.white),
      MiniTone.red => (ShapeTone.red, K.white),
      MiniTone.violet => (ShapeTone.well, K.vioText), // no violet plaque: a dark well with violet text
      MiniTone.gold => (ShapeTone.gold, const Color(0xFF4A2A08)),
    };
    final shadow = shape == ShapeTone.well || shape == ShapeTone.gold ? null : const [Shadow(color: K.rose, blurRadius: 1.5), Shadow(color: K.rose, offset: Offset(0, 1))];
    return PlaqueBox(
      tone: shape,
      height: 18,
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[icon!, const SizedBox(width: 3)],
        Text(text, maxLines: 1, softWrap: false, style: baloo(10, color: color, height: 1.5).copyWith(shadows: shadow)),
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
