// The hero action plaque (`hub/btn_breakthrough`, 270 x 106): the red lacquer Breakthrough with the
// gold 突破 seal (F01), or Temper Through with the silver-violet 炼体 (F02). It shows only the
// destination ("→ Golden Core 5"): no ×N ready, no affordability state; the soft glow behind it
// pulses the same way at all times. Plus the location ribbon (`hub/ribbon_location`, 236 x 42).

import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import 'art.dart';
import 'buttons.dart';
import 'motion.dart';
import 'text.dart';
import 'tokens.dart';

enum PlaqueKind { breakthrough, temper }

class HeroPlaque extends StatelessWidget {
  final PlaqueKind kind;
  final String glyph, title, destination;
  final VoidCallback? onTap;
  final String semantics;
  const HeroPlaque({super.key, required this.kind, required this.glyph, required this.title, required this.destination, this.onTap,
      required this.semantics});

  @override
  Widget build(BuildContext context) {
    final bt = kind == PlaqueKind.breakthrough;
    return SizedBox(
      width: 270,
      height: 106,
      child: Stack(clipBehavior: Clip.none, children: [
        // .pulse glow: a 230 x 58 rounded rect blurred 16 px behind the plaque
        Positioned(left: 20, right: 20, top: 22, bottom: 26, child: IgnorePointer(child: Looping(builder: (c, t) => Opacity(
              opacity: Kf.pulse(t),
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16, tileMode: TileMode.decal),
                child: DecoratedBox(decoration: BoxDecoration(
                    color: bt ? const Color(0xE6FFC86E) : const Color(0xCCC8B4FF), borderRadius: BorderRadius.circular(30))),
              ),
            )))),
        Positioned.fill(child: KitImage(Art.ui('hub/btn_breakthrough'))),
        SvgTextLayer(size: const Size(270, 106), [
          bt
              ? SvgText(glyph, x: 72, y: 64, style: brush(38), fill: KGrad.goldText)
              : SvgText(glyph, x: 72, y: 63, style: brush(34), fill: KGrad.violetText, textLength: 68),
          // 112 (the board's 118 ran the title onto the panel's inner bevel; 6 px clear of it now)
          SvgText(title, x: 180, y: 50, style: baloo(bt ? 17 : 16), stroke: K.lacInk, textLength: 112),
          SvgText(destination, x: 180, y: 67, style: baloo(12, color: K.goldEdge), stroke: K.lacInk, strokeWidth: 3.5, maxWidth: 128),
        ]),
        // the hit area is the lacquer panel, as on the boards
        Positioned(left: 20, right: 20, top: 22, bottom: 26, child: Pressable(onTap: onTap, sink: 0, semantics: semantics, child: const SizedBox.expand())),
      ]),
    );
  }
}

/// Location ribbon: element / ground glyph medallion, the place name, and below it either the
/// rate line ("+96 Qi/s ×1.32", Hub) or a multiplier chip at its right end (Train).
class LocationRibbon extends StatelessWidget {
  final String glyph, name;
  final double nameSize;
  final double nameLeft, nameWidth, nameTop;
  final Widget? below;
  final Widget? chip;
  final VoidCallback? onTap;
  final String semantics;
  const LocationRibbon({super.key, required this.glyph, required this.name, this.nameSize = 15, this.nameLeft = 62, this.nameWidth = 122,
      this.nameTop = 13, this.below, this.chip, this.onTap, required this.semantics});

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        sink: 0,
        semantics: semantics,
        child: SizedBox(
          width: 236,
          height: below != null ? 62 : 42,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 0, top: 0, child: KitImage(Art.ui('hub/ribbon_location'), width: 236, height: 42)),
            Positioned(left: 22, top: 2, width: 36, height: 36, child: Center(
                child: Text(glyph, style: brush(22, color: K.white).copyWith(shadows: KOutline.glyph)))),
            Positioned(left: nameLeft, width: nameWidth, top: nameTop, child: Center(child: FittedBox(fit: BoxFit.scaleDown,
                child: St(name, size: nameSize, align: TextAlign.center)))),
            if (below != null) Positioned(left: 62, top: 43, child: below!),
            if (chip != null) Positioned(right: -12, top: 24, child: chip!),
          ]),
        ),
      );
}
