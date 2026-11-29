// Map parts of the F12-F16 boards: the region banner plate (`kit/map/banner_region`, `.rbanner`), the
// `.sub` status chip under a plate, the zone beads, the player pin with the hero's face, drifting fog
// puffs, the `.fchip` filter chips, cropped portraits (`.bmini`, boss discs) and the dark `.fact` /
// `.mod` info boxes used by the map sheets and the dungeon screens.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'art.dart';
import 'bleed.dart';
import 'buttons.dart';
import 'chips.dart';
import 'motion.dart';
import 'shapes.dart';
import 'text.dart';
import 'glyphs.dart';
import 'tokens.dart';

/// `.rbanner`: the carved name plate, 9-slice `banner_region` (slice 30 / border 30), 30 px tall, with
/// `drop-shadow(0 2px 0 rgba(20,8,4,.45))`.
class RegionBanner extends StatelessWidget {
  final Widget child;
  final double width, height;
  const RegionBanner({super.key, required this.child, required this.width, this.height = 30});

  Widget _plate() => NineSlice(asset: Art.ui('kit/map/banner_region'), slice: const EdgeInsets.symmetric(horizontal: 30),
      border: const EdgeInsets.symmetric(horizontal: 30), width: width, height: height);

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: height,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, top: 2, child: ColorFiltered(colorFilter: const ColorFilter.mode(K.shadow, BlendMode.srcIn), child: _plate())),
          _plate(),
          // the cords hang in the top quarter of the art: the board itself spans 9.5-37.5 of its 40 units,
          // so the label is centred on the board (centre 23.5/40 of the height), less .5 for the `.st` drop
          Positioned.fill(child: Transform.translate(offset: Offset(0, height * (23.5 / 40 - .5) - .5), child: Center(child: child))),
        ]),
      );
}

/// A name plate with an optional element icon hanging off its left end (`.plate .el`).
class NamePlate extends StatelessWidget {
  final String text;
  final double width, fontSize;
  final Color color;
  final String? elemIcon; // Art.ui('kit/rarity/el_metal')
  const NamePlate(this.text, {super.key, required this.width, this.fontSize = 12, this.color = K.white, this.elemIcon});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: 30,
        child: Stack(clipBehavior: Clip.none, children: [
          RegionBanner(width: width, child: Padding(
            padding: EdgeInsets.only(left: elemIcon != null ? 8 : 0),
            child: FittedBox(fit: BoxFit.scaleDown, child: St(text, size: fontSize, color: color)),
          )),
          if (elemIcon != null) Positioned(left: -16, top: 2, child: KitImage(elemIcon!, width: 26, height: 26, dropShadow: const Offset(0, 1), dropColor: K.shadow50)),
        ]),
      );
}

/// `.sub`: the small chip under a plate ("Zone 2 · 16/20", "Defeat Thunder Hawk").
class MapSub extends StatelessWidget {
  final List<Widget> children;
  final Gradient gradient;
  final Color border;
  final EdgeInsets padding;
  final double gap;
  const MapSub({super.key, required this.children, this.gradient = KGrad.roseV, this.border = K.goldRim,
      this.padding = const EdgeInsets.fromLTRB(7, 1.5, 7, 1.5), this.gap = 4});
  static const red = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.lac2, Color(0xFF7A0E06)]);
  @override
  // a B · hanging plaque: lacquer red for [red], rosewood otherwise
  Widget build(BuildContext context) {
    final h = math.max(20.0, padding.vertical + 16).roundToDouble();
    return PlaqueBox(
        tone: identical(gradient, red) ? ShapeTone.red : ShapeTone.rose,
        height: h,
        padding: plaquePadFor(padding, h),
        child: FitRow(children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(width: gap), children[i]],
        ]),
      );
  }
}

/// Zone beads (`bead_gold` / `bead_grey`): [lit] of [total].
class Beads extends StatelessWidget {
  final int lit, total;
  final double size, gap;
  final bool glowLast;
  const Beads(this.lit, {super.key, this.total = 3, this.size = 11, this.gap = 3, this.glowLast = false});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) SizedBox(width: gap),
          Container(
            decoration: glowLast && i == lit - 1 ? const BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: K.goldEdge, blurRadius: 5)]) : null,
            child: KitImage(Art.ui(i < lit ? 'kit/map/bead_gold' : 'kit/map/bead_grey'), width: size, height: size),
          ),
        ],
      ]);
}

/// `.pin`: the player marker (40 x 52) with the hero's face in its 22 px window; bobs gently.
class PlayerPin extends StatelessWidget {
  final String portrait; // Art.char('hero_m_portrait')
  final bool bob;
  const PlayerPin({super.key, required this.portrait, this.bob = true});
  @override
  Widget build(BuildContext context) {
    final pin = SizedBox(
      width: 40,
      height: 52,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: KitImage(Art.ui('kit/map/marker_player'), dropShadow: const Offset(0, 3), dropColor: K.shadow)),
        Positioned(left: 9, top: 7, width: 22, height: 22, child: ClipOval(child: DecoratedBox(
          decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(0, -.4), radius: .9, colors: [Color(0xFF4E6AC0), Color(0xFF1A2450)])),
          child: Stack(clipBehavior: Clip.hardEdge, children: [
            Positioned(left: -19, top: -5, width: 60, height: 90, child: KitImage(portrait, width: 60, height: 90)),
          ]),
        ))),
      ]),
    );
    if (!bob) return pin;
    return Looping(builder: (c, t) => Transform.translate(offset: Offset(0, Kf.bob(t, 2.4)), child: pin));
  }
}

class FogSpec {
  final double left, top, width, height, opacity;
  final bool reverse;
  const FogSpec(this.left, this.top, this.width, this.height, this.opacity, {this.reverse = false});
}

/// Fog puffs drifting 10 px side to side (9 s / 12 s reversed), like `.fog.drift`.
class FogLayer extends StatelessWidget {
  final List<FogSpec> puffs;
  const FogLayer(this.puffs, {super.key});
  @override
  Widget build(BuildContext context) => IgnorePointer(child: Looping(builder: (c, t) => Stack(clipBehavior: Clip.none, children: [
        for (final p in puffs)
          Positioned(
            left: p.left + 10 * (p.reverse ? Kf.wave(-t, 12) : Kf.wave(t, 9)),
            top: p.top,
            child: KitImage(Art.ui('kit/map/fog_puff'), width: p.width, height: p.height, opacity: p.opacity),
          ),
      ])));
}

/// `.fchip`: a 28 px filter chip (a B · hanging plaque); gold when on.
class MapFilterChip extends StatelessWidget {
  final String label;
  final Widget? icon;
  final bool on;
  final VoidCallback? onTap;
  /// The lit look: gold (All, F13), jade (Meditate, F14), or another tone for Battle / Train.
  final Gradient onGradient;
  final Color onText, onGlow;
  const MapFilterChip({super.key, required this.label, this.icon, this.on = false, this.onTap, this.onGradient = gold, this.onText = K.rose,
      this.onGlow = const Color(0xB3FFD45A)});
  static const gold = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.gold1, K.gold2, K.gold3], stops: [0, .55, 1]);
  static const jade = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.jade1, K.jade2, K.jade3], stops: [0, .55, 1]);
  static const violet = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.vio1, K.vio2, K.vio3], stops: [0, .55, 1]);
  static const red = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.hp1, Color(0xFFE0533D), K.hp3], stops: [0, .55, 1]);
  ShapeTone get _tone => identical(onGradient, jade) ? ShapeTone.jade
      : identical(onGradient, red) ? ShapeTone.red
      : ShapeTone.gold;
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        semantics: label,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8), // 44 px tap area
          child: Stack(clipBehavior: Clip.none, children: [
            if (on)
              Positioned(left: 6, right: 6, top: 2, bottom: 2, child: IgnorePointer(child: DecoratedBox(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(3), boxShadow: [BoxShadow(color: onGlow, blurRadius: 10)])))),
            PlaqueBox(
              tone: on ? _tone : ShapeTone.rose,
              height: 28,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (icon != null) ...[icon!, const SizedBox(width: 5)],
                Text(label, maxLines: 1, style: baloo(12, color: on ? onText : K.cream)),
              ]),
            ),
          ]),
        ),
      );
}

/// A sprite shown through a circular window: [img] is placed at [imgRect] inside a [size] circle
/// (the boards crop the monster art with explicit offsets, e.g. `.bmini img{left:-6px;top:-37px;width:80px}`).
class CropCircle extends StatelessWidget {
  final String img;
  final double size;
  final Rect imgRect;
  final Gradient background;
  final Color ring;
  final double ringWidth;
  final double border;
  final ColorFilter? filter;
  const CropCircle({super.key, required this.img, required this.size, required this.imgRect,
      this.background = const RadialGradient(center: Alignment(0, -.3), radius: .8, colors: [Color(0xFF2E4A8A), Color(0xFF0E1A3A)]),
      this.ring = const Color(0xFFE0533D), this.ringWidth = 1.5, this.border = 2, this.filter});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: K.rose, width: border)),
        child: ClipOval(child: DecoratedBox(
          decoration: BoxDecoration(gradient: background),
          child: Stack(clipBehavior: Clip.hardEdge, children: [
            Positioned.fromRect(rect: imgRect.translate(-border, -border), child: KitImage(img, width: imgRect.width, height: imgRect.height, filter: filter)),
            Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: ring, width: ringWidth)))),
          ]),
        )),
      );
}

/// `.fact` / `.mod` / `.pools`: a dark translucent box with a dim-gold rim.
class DarkBox extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color border;
  final Gradient? gradient;
  final double? width, height;
  final List<BoxShadow> shadow;
  const DarkBox({super.key, required this.child, this.padding = const EdgeInsets.fromLTRB(8, 5.5, 8, 5.5), this.radius = 10,
      this.border = K.roseRim, this.gradient, this.width, this.height, this.shadow = const []});
  /// `.mod` / `.pools`: rgba(58,25,12,.92) -> rgba(26,8,4,.92), with the outline and drop.
  static const panel = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xEB3A190C), Color(0xEB1A0804)]);
  static const panelShadow = [BoxShadow(color: K.rose, spreadRadius: 1), BoxShadow(color: K.shadow50, offset: Offset(0, 2), spreadRadius: 1)];
  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          color: gradient == null ? const Color(0x8C1A0804) : null,
          gradient: gradient,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: border, width: 1.5),
          boxShadow: shadow,
        ),
        child: child,
      );
}

/// The rosewood sheet that slides up from the bottom of a map (F13/F14): `sheet_handle` on top and
/// the `.sheet` gradient body with its inset gold line. The body runs on to the phone's sides and foot
/// (bleed.dart); its content keeps the board's 390 px.
class MapSheet extends StatelessWidget {
  final double top, height;
  final Widget child;
  const MapSheet({super.key, required this.top, required this.height, required this.child});
  @override
  Widget build(BuildContext context) {
    final b = StageBleed.of(context);
    final rest = 844 + b.bottom - top - height; // phone left below the sheet's board height
    return Stack(clipBehavior: Clip.none, children: [
      Positioned(left: -b.left, right: -b.right, top: top, height: height + (rest > 0 ? rest : 0), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(height: height, child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.rose1, K.rose, K.rose3], stops: [0, .6, 1]),
            border: Border(top: BorderSide(color: K.rose, width: 2.5)),
            boxShadow: [BoxShadow(color: Color(0x8C000000), offset: Offset(0, -10), blurRadius: 30)],
          ),
          foregroundDecoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFD6A443), width: 2))),
        )),
        if (rest > 0) const Expanded(child: ColoredBox(color: K.rose3)),
      ])),
      Positioned(left: 0, right: 0, top: top, height: height, child: child),
      Positioned(left: 0, top: top - 24, child: IgnorePointer(child: KitImage(Art.ui('kit/controls/sheet_handle'), width: 390, height: 28))),
    ]);
  }
}

/// Placed exactly over a map's art (390 x [height]), it carries the art on past the art's edges into
/// the stage bleed (bleed.dart): the art mirrored at each edge (so it runs on without a seam) and
/// shaded a little, to read as the land beyond the map. Sideways by the side bleed; [above] / [below]
/// px past the top / bottom (0: none).
class MapArtEdges extends StatelessWidget {
  final String art;
  final double height, above, below;
  final Color shade;
  const MapArtEdges(this.art, {super.key, required this.height, this.above = 0, this.below = 0, this.shade = mapEdgeShade});

  @override
  Widget build(BuildContext context) {
    final bx = StageBleed.of(context).left;
    Widget mirror(Alignment align, {required bool flipX}) => ClipRect(child: Stack(fit: StackFit.expand, children: [
          Transform.flip(flipX: flipX, flipY: !flipX, child: OverflowBox(alignment: align, minWidth: 390, maxWidth: 390, minHeight: height, maxHeight: height,
              child: KitImage(art, width: 390, height: height))),
          ColoredBox(color: shade),
        ]));
    return IgnorePointer(child: Stack(clipBehavior: Clip.none, children: [
      if (bx > 0) ...[
        Positioned(left: -bx, top: 0, width: bx, height: height, child: mirror(Alignment.centerLeft, flipX: true)),
        Positioned(left: 390, top: 0, width: bx, height: height, child: mirror(Alignment.centerRight, flipX: true)),
      ],
      if (above > 0) Positioned(left: 0, top: -above, width: 390, height: above, child: mirror(Alignment.topCenter, flipX: false)),
      if (below > 0) Positioned(left: 0, top: height, width: 390, height: below, child: mirror(Alignment.bottomCenter, flipX: false)),
    ]));
  }
}

/// The shade over a map's mirrored edges ([MapArtEdges]).
const mapEdgeShade = Color(0x4D0E0814);

/// A map that scrolls vertically ([child]: the art and its markers, 390 x [height]; the art itself
/// [art], 390 x [artHeight]) and fills the stage bleed (bleed.dart): the scroll view reaches past the
/// stage on every side while the map keeps its stage positions (same offsets and scroll extent), so a
/// taller phone shows more map above and below, and past the art's edges [MapArtEdges] carries it on.
class BleedMapScroll extends StatelessWidget {
  final ScrollController controller;
  final double height, artHeight;
  final String art;
  final Color shade;
  final Widget child;
  const BleedMapScroll({super.key, required this.controller, required this.height, required this.art, required this.artHeight,
      this.shade = mapEdgeShade, required this.child});

  @override
  Widget build(BuildContext context) {
    final b = StageBleed.of(context);
    return Stack(clipBehavior: Clip.none, children: [
      Positioned(left: -b.left, right: -b.right, top: -b.top, bottom: -b.bottom, child: SingleChildScrollView(
        controller: controller,
        child: SizedBox(width: 390 + b.horizontal, height: height + b.vertical, child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: b.left, top: b.top, width: 390, height: artHeight,
              child: MapArtEdges(art, height: artHeight, above: b.top, below: b.bottom + height - artHeight, shade: shade)),
          Positioned(left: b.left, top: b.top, width: 390, height: height, child: child),
        ])),
      )),
    ]);
  }
}

enum TrailTone { gold, dim, grey }

/// The dotted map trail (`stroke-dasharray="1 13"` with round caps over a dark under-stroke; the
/// travelled part glows gold): [paths] are SVG path strings in the painter's coordinates.
class MapTrail extends CustomPainter {
  final List<(String, TrailTone)> paths;
  final double gap, width;
  const MapTrail(this.paths, {this.gap = 14, this.width = 3.5});

  static final _cache = <String, Path>{};

  void _dots(Canvas c, Path p, Paint paint) {
    for (final m in p.computeMetrics()) {
      for (var d = 0.0; d <= m.length; d += gap) {
        final pos = m.getTangentForOffset(d)?.position;
        if (pos != null) c.drawCircle(pos, paint.strokeWidth / 2, paint..style = PaintingStyle.fill);
      }
    }
  }

  @override
  void paint(Canvas c, Size size) {
    for (final (d, tone) in paths) {
      final p = _cache.putIfAbsent(d, () => parsePictPath(d));
      if (tone == TrailTone.gold) {
        c.drawPath(p, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..color = const Color(0x8CFFD45A)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
      }
      _dots(c, p, Paint()..strokeWidth = 6..color = tone == TrailTone.gold ? const Color(0xCC2A1008) : const Color(0xB32A1008));
      _dots(c, p, Paint()
        ..strokeWidth = tone == TrailTone.gold ? width : width - .5
        ..color = tone == TrailTone.gold ? K.goldEdge : const Color(0xE6C9B49A));
    }
  }

  @override
  bool shouldRepaint(MapTrail o) => o.paths.length != paths.length || [for (var i = 0; i < paths.length; i++) o.paths[i] != paths[i]].any((x) => x);
}
