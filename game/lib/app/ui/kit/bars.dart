// Progress and pool bars: `.bar` (+ .qi / .hp / .jade / .violet), the Hub's thin goal bar, the tall
// pool pillars (Hub Qi, Train HP: current / max, no cap line, no cost tick), the body layer pips.

import 'package:flutter/widgets.dart';
import 'ambient.dart';
import 'art.dart';
import 'motion.dart';
import 'tokens.dart';

enum BarTone { gold, qi, hp, jade, violet }

Gradient barGradient(BarTone t) => switch (t) {
      BarTone.gold => KGrad.goldFill,
      BarTone.qi => KGrad.qiBar,
      BarTone.hp => KGrad.hpBar,
      BarTone.jade => KGrad.jadeBar,
      BarTone.violet => KGrad.violetBar,
    };

/// Soft glow colour of each tone when its bar is nearly full.
Color barGlow(BarTone t) => switch (t) {
      BarTone.gold => const Color(0xFFFFE08A),
      BarTone.qi => const Color(0xFF7FE6EE),
      BarTone.hp => const Color(0xFFFF8A7A),
      BarTone.jade => const Color(0xFF6EE6B0),
      BarTone.violet => const Color(0xFFC9BEFF),
    };

/// `.bar`: a dark well with a gold rim (12 px + 2 px border), fill = [value] 0..1. The fill catches a
/// slow sheen every ~6 s, and glows softly from 95 % (kit/ambient.dart). [boost]: a Qi/HP pool
/// refilling at the x4 refill boost gets the brighter, faster sheen.
class KitBar extends StatelessWidget {
  final double value;
  final BarTone tone;
  final double height;
  final bool boost;
  const KitBar(this.value, {super.key, this.tone = BarTone.gold, this.height = 12, this.boost = false});
  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0), full = v >= .95;
    final bar = Container(
      height: height + 4,
      decoration: BoxDecoration(
        color: K.rose3,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: K.goldRim, width: 2),
        boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: v,
            heightFactor: 1,
            child: Stack(fit: StackFit.expand, children: [
              DecoratedBox(decoration: BoxDecoration(gradient: barGradient(tone), borderRadius: BorderRadius.circular(5))),
              if (v > 0) BarSheen(full: full, boost: boost),
            ]),
          ),
        ),
      ),
    );
    if (!full) return bar;
    return Stack(clipBehavior: Clip.none, fit: StackFit.passthrough, children: [
      Positioned(left: -6, top: -6, right: -6, bottom: -6, child: FullGlow(color: barGlow(tone))),
      bar,
    ]);
  }
}

/// The Next Goal bubble's thin bar: 9 px, #120402 well, 1.5 px #8A5A1E rim, gold fill.
class GoalBar extends StatelessWidget {
  final double value;
  const GoalBar(this.value, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        height: 9,
        decoration: BoxDecoration(color: K.roseWell, borderRadius: BorderRadius.circular(5), border: Border.all(color: K.roseRim, width: 1.5)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3.5),
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(widthFactor: value.clamp(0.0, 1.0), heightFactor: 1,
                child: Stack(fit: StackFit.expand, children: [
                  const DecoratedBox(decoration: BoxDecoration(gradient: KGrad.goldFill)),
                  if (value > 0) BarSheen(full: value >= .95, period: 7),
                ])),
          ),
        ),
      );
}

/// The tall vertical pool gauge (F01 Qi: 24 x 206 with `cap_qi`; F02 HP: 26 x 212 with `cap_hp`).
/// Bright fill = current / max. Max has no cap, so there is no cap line and no cost tick
/// (Vessel Model v2): the gauge never hints whether the next breakthrough is affordable.
class PoolPillar extends StatelessWidget {
  final double current, max;
  final bool qi;
  final double width, height;
  /// The Hub Qi gauge has a soft cyan pulse around it; Train's HP gauge does not.
  final bool glow;
  final String semantics;
  /// The pool is refilling at the x4 refill boost (2026-10-25): every pool below Max refills (the
  /// activity's rate or base regen), so by default it is current < max.
  final bool? boost;
  const PoolPillar({super.key, required this.current, required this.max, required this.qi, required this.width, required this.height,
      this.glow = false, this.semantics = '', this.boost});

  @override
  Widget build(BuildContext context) {
    final f = max <= 0 ? 0.0 : (current / max).clamp(0.0, 1.0);
    final refilling = boost ?? (max > 0 && current < max * (1 - 1e-9));
    return Semantics(
      label: semantics,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(clipBehavior: Clip.none, children: [
          // nearly full: the Train HP pool glows softly (the Hub's Qi gauge already pulses)
          if (!glow && f >= .95) Positioned(left: -4, right: -4, top: 4, bottom: 0, child: FullGlow(color: barGlow(qi ? BarTone.qi : BarTone.hp), radius: 6)),
          if (glow)
            Positioned(left: -12, top: -12, right: -12, bottom: -12, child: Looping(builder: (c, t) => Opacity(opacity: Kf.pulse(t),
                child: RadialGlow(width: width + 24, height: height + 24, colors: const [Color(0xCC7FE6EE), Color(0x007FE6EE)])))),
          // the well: left/right 3, top 8, bottom 4 (border-box incl. the 2 px rim)
          Positioned(
            left: 3, right: 3, top: 8, bottom: 4,
            child: Container(
              decoration: BoxDecoration(
                color: K.rose3,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: K.goldRim, width: 2),
                boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LayoutBuilder(builder: (c, box) => Stack(children: [
                  Positioned(left: 0, right: 0, bottom: 0, height: box.maxHeight * f,
                      child: Stack(fit: StackFit.expand, children: [
                        DecoratedBox(decoration: BoxDecoration(gradient: qi ? KGrad.qiPillar : KGrad.hpPillar)),
                        // a sheen rising up the pool every ~7 s; the brighten when full; while the pool refills
                        // (x4 refill boost, 03-Economy) a brighter, faster sheen that eases back at full
                        if (f > 0) BarSheen(vertical: true, full: f >= .95, boost: refilling, period: 7),
                      ])),
                  Positioned(left: 3, top: 0, bottom: 0, width: 3,
                      child: ColoredBox(color: qi ? const Color(0x80FFFFFF) : const Color(0x59FFFFFF))),
                ])),
              ),
            ),
          ),
          Positioned(left: qi ? -3 : -2, top: qi ? -22 : -20,
              child: KitImage(Art.ui(qi ? 'hub/cap_qi' : 'hub/cap_hp'), width: 30, height: 30)),
        ]),
      ),
    );
  }
}

/// Nine body-layer pips (F02): lit = silver (#F2EEF6 -> #6E6684) with a violet glow, unlit = dark well.
/// Each pip is 17 x 9 inside a 1.5 px rosewood / dim-gold border (20 x 12 outside), 3 px apart.
class LayerPips extends StatelessWidget {
  final int lit, total;
  const LayerPips(this.lit, {super.key, this.total = 9});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 3),
          Container(
            width: 20,
            height: 12,
            decoration: i < lit
                ? BoxDecoration(
                    gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                        colors: [Color(0xFFF2EEF6), Color(0xFFA69EB8), Color(0xFF6E6684)], stops: [0, .55, 1]),
                    borderRadius: BorderRadius.circular(4.5),
                    border: Border.all(color: K.rose, width: 1.5),
                    boxShadow: const [BoxShadow(color: Color(0xCCE6DCFF), blurRadius: 5)])
                : BoxDecoration(color: K.rose3, borderRadius: BorderRadius.circular(4.5), border: Border.all(color: K.roseRim, width: 1.5)),
          ),
        ],
      ]);
}
