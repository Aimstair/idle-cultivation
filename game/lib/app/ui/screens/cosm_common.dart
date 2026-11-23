// Parts shared by the M2 cosmetics boards (F35 Cosmetics, F58 Event, F59 Fortune Wheel): CSS colour
// filters as matrices (frames, locked items; robe dyes are a recolour of the hero, kit/hero_image.dart),
// the dye and aura looks, the small `.pill` chips with a Lantern / token icon, and the event backdrop.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../kit/kit.dart';

// ------------------------------------------------------------------ CSS filters as colour matrices
typedef Cm = List<double>;

const Cm _id = [1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0];

Cm _mul(Cm a, Cm b) {
  // a ∘ b (apply b first, then a) on 4x5 matrices
  final out = List<double>.filled(20, 0);
  for (var r = 0; r < 4; r++) {
    for (var c = 0; c < 5; c++) {
      var v = c == 4 ? a[r * 5 + 4] : 0.0;
      for (var k = 0; k < 4; k++) {
        v += a[r * 5 + k] * (c == 4 ? b[k * 5 + 4] : b[k * 5 + c]);
      }
      out[r * 5 + c] = v;
    }
  }
  return out;
}

Cm cssHue(double deg) {
  final a = deg * math.pi / 180, c = math.cos(a), s = math.sin(a);
  return [
    .213 + c * .787 - s * .213, .715 - c * .715 - s * .715, .072 - c * .072 + s * .928, 0, 0,
    .213 - c * .213 + s * .143, .715 + c * .285 + s * .140, .072 - c * .072 - s * .283, 0, 0,
    .213 - c * .213 - s * .787, .715 - c * .715 + s * .715, .072 + c * .928 + s * .072, 0, 0,
    0, 0, 0, 1, 0,
  ];
}

Cm cssSat(double s) => [
      .213 + .787 * s, .715 - .715 * s, .072 - .072 * s, 0, 0,
      .213 - .213 * s, .715 + .285 * s, .072 - .072 * s, 0, 0,
      .213 - .213 * s, .715 - .715 * s, .072 + .928 * s, 0, 0,
      0, 0, 0, 1, 0,
    ];

Cm cssBright(double b) => [b, 0, 0, 0, 0, 0, b, 0, 0, 0, 0, 0, b, 0, 0, 0, 0, 0, 1, 0];

Cm cssGray(double g) => cssSat(1 - g);

Cm cssSepia(double v) {
  final k = 1 - v;
  return [
    .393 + .607 * k, .769 - .769 * k, .189 - .189 * k, 0, 0,
    .349 - .349 * k, .686 + .314 * k, .168 - .168 * k, 0, 0,
    .272 - .272 * k, .534 - .534 * k, .131 + .869 * k, 0, 0,
    0, 0, 0, 1, 0,
  ];
}

/// CSS `filter: a b c` (applied left to right).
ColorFilter cssFilter(List<Cm> steps) {
  var m = _id;
  for (final s in steps) {
    m = _mul(s, m);
  }
  return ColorFilter.matrix(m);
}

/// The tint of a portrait frame + name plate cosmetic over the kit's frame art (`hub/frame_portrait`,
/// `hub/plate_profile`, `hub/plate_name`): null = Ink Scroll, the art as drawn. Used by F35's cards,
/// the Hub's profile plate and the Character overview (05-Monetization: "shown on the Hub, leaderboards
/// and Mail").
ColorFilter? frameFilter(String id) => switch (id) {
      'founder' => cssFilter([cssSepia(1), cssSat(2.4), cssHue(-12)]),
      'jade_lattice' => cssFilter([cssSepia(1), cssSat(1.6), cssHue(100)]),
      'heavenly_cloud' => cssFilter([cssSat(.2), cssBright(1.3)]),
      'tower_lord' => cssFilter([cssSat(.4), cssHue(200)]),
      _ => null,
    };

/// The robe icon of a robe cosmetic given as a reward (the login Monthly day 28, F72): the kit robe tinted
/// as on F35's cards (dyes on `robe_t2`, robe sets on `robe_t3`).
Widget robeRewardIcon(String id, double size) {
  final set = cosmeticById(id)?.type == CosmeticType.robeSet;
  final f = switch (id) {
    'plum_blossom' => cssFilter([cssHue(70)]),
    'ink_black' => cssFilter([cssSat(.25), cssBright(.55)]),
    'sunset_gold' => cssFilter([cssHue(190), cssSat(1.3)]),
    'vermilion' => cssFilter([cssHue(150), cssSat(1.1)]),
    'jade_green' => cssFilter([cssHue(-70)]),
    'scholar_azure' => cssFilter([cssHue(-20)]),
    'crimson_phoenix' => cssFilter([cssHue(150), cssSat(1.2)]),
    _ => null,
  };
  final img = KitImage(Art.ui(set ? 'items/armor/robe_t3' : 'items/armor/robe_t2'), width: size, height: size);
  return f == null ? img : ColorFiltered(colorFilter: f, child: img);
}

/// The swatch dot beside "Wearing" (`radial-gradient(circle at 35% 30%, light, mid 55%, dark)`).
Widget swatchDot(List<int> c, {double size = 16, bool ring = false}) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(center: const Alignment(-.3, -.4), radius: .8,
            colors: [Color(c[0]), Color(c[1]), Color(c[math.min(2, c.length - 1)])], stops: const [0, .55, 1]),
        border: Border.all(color: K.rose, width: 1.5),
        boxShadow: ring ? const [BoxShadow(color: K.goldEdge, spreadRadius: 1)] : null,
      ),
    );

/// `.aur`: a 60 px aura disc (`radial-gradient(circle, c0, c1 40-45%, c2 70-75%, c3)`).
Widget auraDisc(List<int> c, {double size = 60, bool glow = false, bool locked = false, Widget? badge}) {
  Widget w = Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [for (final x in c) Color(x)], stops: c.length == 4 ? const [0, .42, .72, 1] : null),
      border: Border.all(color: K.rose, width: 2.5),
      boxShadow: [
        const BoxShadow(color: K.shadow, offset: Offset(0, 3)),
        if (glow) const BoxShadow(color: Color(0xE6FFD45A), blurRadius: 16),
      ],
    ),
    child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle,
        border: Border.all(color: glow ? const Color(0xE6FFF6D6) : const Color(0xCCFFE7A0), width: 2))),
  );
  if (locked) w = ColorFiltered(colorFilter: cssFilter([cssSat(.3), cssBright(.75)]), child: w);
  return Stack(clipBehavior: Clip.none, children: [w, if (badge != null) Positioned(right: -6, top: -6, child: badge)]);
}

/// F58 `.pill` (17 px): a dark well with a gold / jade / dim rim, an icon and a label.
enum PillTone { plain, gold, jade, dim }

Widget evPill(String text, {Widget? icon, PillTone tone = PillTone.gold, double height = 17, double size = 9.5, Color? fill}) {
  final (border, color) = switch (tone) {
    PillTone.plain => (K.roseRim, K.tan),
    PillTone.gold => (K.goldRim, K.goldEdge),
    PillTone.jade => (K.jade2, const Color(0xFFB8FFE0)),
    PillTone.dim => (K.roseRim, K.dim),
  };
  return Container(
    height: height,
    padding: const EdgeInsets.fromLTRB(4, 0, 7, 0),
    decoration: BoxDecoration(color: fill ?? const Color(0xC71A0804), borderRadius: BorderRadius.circular(9), border: Border.all(color: border, width: 1.5)),
    child: FitRow(children: [
      if (icon != null) ...[icon, const SizedBox(width: 3)],
      Text(text, maxLines: 1, softWrap: false, style: baloo(size, color: color, height: 1)),
    ]),
  );
}

Widget lanternIcon(double size) => KitImage(Art.ui('screens/cur_lantern'), width: size, height: size);
Widget tokenIcon(double size) => KitImage(Art.ui('screens/token_wheel'), width: size, height: size);
Widget jadeIcon(double size) => KitImage(Art.ui('hub/cur_jade'), width: size, height: size);

/// The event backdrop (F58/F59): the sect gate (Village Courtyard) dimmed deep red, the header band and
/// the dark foot.
Widget eventBackdrop({required Color dim, double band = 160, double foot = 160, double footStop = 0, Color footColor = const Color(0xE01A0804)}) =>
    Stack(clipBehavior: Clip.none, children: [
      // full bleed past the stage on taller / wider phones (kit/bleed.dart)
      const Positioned.fill(child: Bleed(child: ColoredBox(color: K.page))),
      Positioned.fill(child: Bleed(child: KitImage(Art.bg('grounds/ground00b_village_courtyard'), fit: BoxFit.cover))),
      Positioned.fill(child: Bleed(child: ColoredBox(color: dim))),
      Positioned(left: 0, top: 0, width: 390, height: band, child: const EdgeBand.top(outer: Color(0xEB180406), child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xEB180406), Color(0x8C180406), Color(0x00180406)], stops: [0, .55, 1]))))),
      Positioned(left: 0, right: 0, bottom: 0, height: foot, child: EdgeBand.bottom(outer: footColor, child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0x001A0804), footColor, footColor], stops: [0, footStop == 0 ? 1 : footStop, 1]))))),
    ]);

/// A swaying lantern (`.lan.sway`: rotate ±4deg about its top, 3.6 s); hangs straight under Reduce Motion.
class SwayLantern extends StatelessWidget {
  final double size, delay;
  const SwayLantern(this.size, {super.key, this.delay = 0});
  @override
  Widget build(BuildContext context) => IgnorePointer(child: Looping(builder: (c, tm) => Transform.rotate(
      angle: reduceMotion(c) ? 0 : (-4 + 8 * Kf.wave(tm, 3.6, delay)) * math.pi / 180,
      alignment: Alignment.topCenter,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: -4, top: -4, child: RadialGlow(width: size + 8, height: size + 8, colors: const [Color(0x8CFF783C), Color(0x00FF783C)])),
        KitImage(Art.ui('screens/cur_lantern'), width: size, height: size, dropShadow: const Offset(0, 2), dropColor: K.shadow50),
      ]))));
}

/// The realm robe's short name on F35 ("GC aura").
String realmShort(int realm) => realm < realms.length ? realmAbbr(realm) : realmNames[realm];
