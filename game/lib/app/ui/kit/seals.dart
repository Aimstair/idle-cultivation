// Seals: `.seal` (vermilion stamp, two hanzi stacked), `.pseal` (red ink on paper), the small
// realm seal hanging off the profile plate.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'tokens.dart';

/// Two hanzi stacked ("金丹" -> 金 over 丹).
String stack2(String hz) => hz.length >= 2 ? '${hz.characters.first}\n${hz.characters.skip(1).join()}' : hz;

/// Brush hanzi centred by their ink: Ma Shan Zheng's glyphs average 785 / -83 units around the baseline
/// (ink centre 351 above it) against an 880 / -120 line, so metric-centred hanzi sit .028 em low.
Widget hanziOnCentre(String text, TextStyle style) => Transform.translate(offset: Offset(0, -.028 * style.fontSize!),
    child: Text(text, textAlign: TextAlign.center, style: style));

/// `.seal`: radial vermilion, cream-gold border and glyphs, rotated -6deg. Size 40-46 on headers.
class Seal extends StatelessWidget {
  final String hanzi;
  final double size, fontSize, angle, radius;
  const Seal(this.hanzi, {super.key, this.size = 44, double? fontSize, this.angle = -6, this.radius = 5}) : fontSize = fontSize ?? size * .39;
  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: angle * math.pi / 180,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: KGrad.seal,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: K.goldEdge, width: 2),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5), BoxShadow(color: K.shadow, offset: Offset(0, 3))],
          ),
          child: hanziOnCentre(stack2(hanzi), brush(fontSize, color: K.goldEdge, height: .95)),
        ),
      );
}

/// The 27 px realm seal on the profile plate (radius 4, rotate -8deg, line-height .85, no drop).
class MiniSeal extends StatelessWidget {
  final String hanzi;
  const MiniSeal(this.hanzi, {super.key});
  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: -8 * math.pi / 180,
        child: Container(
          width: 27,
          height: 27,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: KGrad.seal,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: K.goldEdge, width: 2),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)],
          ),
          child: hanziOnCentre(stack2(hanzi), brush(12, color: K.goldEdge, height: .85)),
        ),
      );
}

/// `.pseal`: red ink on paper with an inner ring, rotated -4deg (used on parchment).
class PaperSeal extends StatelessWidget {
  final String hanzi;
  final double size;
  const PaperSeal(this.hanzi, {super.key, this.size = 40});
  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: -4 * math.pi / 180,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: K.paper, borderRadius: BorderRadius.circular(4), border: Border.all(color: K.sealPaper, width: 2.5)),
          child: Container(
            margin: const EdgeInsets.all(3.5),
            decoration: BoxDecoration(border: Border.all(color: const Color(0x73B0281A), width: 1)),
            alignment: Alignment.center,
            child: hanziOnCentre(stack2(hanzi), brush(size * .38, color: K.sealPaper, height: .9)),
          ),
        ),
      );
}
