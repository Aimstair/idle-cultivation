// The Hub top bar (F01/F02, 14-UI-Tutorial §1.2): the profile scroll plate (portrait window, brush +
// English name, realm, the realm seal hanging off its corner; no progress bar) and the Spirit Stone and
// Jade bars. Board geometry: plate at (2, 3) 214 x 72, bars at (222, 8) and (222, 40) 108 x 26, Menu at
// (332, 0) 56 x 70; on phones the bar sits 9 px lower and 12 px in from each side (rounded display
// corners and the cover crop).
// The Hub (user, 2026-11-29; supersedes the F01 board): the Menu fan left the top row for the right
// side rail, and the row is spaced evenly: 14 px from the screen's left edge to the plate, 14 px from
// the plate to the coins, 14 px from the Jade "+" to the right edge; the coins 4 px apart. Train keeps
// the fan at the row's end (it has no side rails), with the narrower 96 px bars.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'ambient.dart';
import 'art.dart';
import 'buttons.dart';
import 'shapes.dart';
import 'seals.dart';
import 'text.dart';
import 'tokens.dart';

class ProfilePlate extends StatelessWidget {
  final String portrait; // Art.char('hero_m_portrait'): the untrimmed stand, 150 x 225 in a 50 x 50 window
  final String nameHanzi, name, realm, realmSeal;
  final VoidCallback? onTap;
  final String semantics;
  /// The worn portrait frame + name plate cosmetic's tint over the plate (null = Ink Scroll, as drawn).
  final ColorFilter? frame;
  const ProfilePlate({super.key, required this.portrait, required this.nameHanzi, required this.name, required this.realm,
      required this.realmSeal, this.onTap, this.semantics = '', this.frame});

  /// The parchment's text width (x 77 to 184, 2 px in from the roller's shade at 186).
  static const plateTextWidth = 107.0;

  /// How the realm line sits on the plate: one line at 13.5 (shrunk to 80% at most) or two lines.
  static LineFit realmFitOf(String realm) => LineFit.of(realm, size: 13.5, width: plateTextWidth, minScale: .8, twoLineMax: 11);

  @override
  Widget build(BuildContext context) {
    final realmFit = realmFitOf(realm);
    final two = realmFit.lines.length > 1;
    return Pressable(
        onTap: onTap,
        sink: 0,
        semantics: semantics,
        child: SizedBox(
          width: 214,
          height: 72,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 15, top: 11, width: 50, height: 50, child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: DecoratedBox(
                decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(0, -.4), radius: .9, colors: [Color(0xFF4E6AC0), Color(0xFF1A2450)])),
                child: Stack(clipBehavior: Clip.hardEdge, children: [
                  Positioned(left: -50, top: -20, width: 150, height: 225, child: KitImage(portrait, width: 150, height: 225)),
                ]),
              ),
            )),
            Positioned.fill(child: frame == null
                ? KitImage(Art.ui('hub/plate_profile'), width: 214, height: 72)
                : ColorFiltered(colorFilter: frame!, child: KitImage(Art.ui('hub/plate_profile'), width: 214, height: 72))),
            // the text keeps to the parchment (plate_profile.svg: x 76-186), clear of the right roller: a
            // long name (16 letters, F63) shrinks, a long realm (Spanish "Establecimiento de la Fundación 9")
            // breaks into two smaller lines and the name row moves up to make room
            Positioned(left: 76, top: two ? 14 : 17, width: plateTextWidth + 1, height: two ? 19 : 21, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              BrushText(nameHanzi, size: two ? 16 : 17),
              const SizedBox(width: 6),
              St(name, size: 11),
            ]))),
            Positioned(left: 77, top: two ? 35 : 41, width: plateTextWidth, child: FitLines(realmFit, color: K.goldEdge)),
            Positioned(left: 0, top: 46, child: MiniSeal(realmSeal)),
          ]),
        ),
      );
  }
}

/// A line of St text laid out for a box [width] wide: whole at [size] when it fits, else scaled down to
/// [minScale] at most, else broken at the space that best balances two lines (the last word, a level
/// number, stays with its line) at up to [twoLineMax].
class LineFit {
  final List<String> lines;
  final double size;
  final double width;
  const LineFit(this.lines, this.size, this.width);

  static double _w(String s, double size) =>
      (TextPainter(text: TextSpan(text: s, style: baloo(size)), textDirection: TextDirection.ltr, maxLines: 1)..layout()).width + 2; // + the outline

  factory LineFit.of(String text, {required double size, required double width, double minScale = .8, double? twoLineMax}) {
    final w = _w(text, size);
    if (w <= width) return LineFit([text], size, width);
    final words = text.split(' ');
    if (w * minScale <= width || words.length < 2) return LineFit([text], size * math.max(minScale, width / w), width);
    var best = <String>[text];
    var bestW = double.infinity;
    for (var i = 1; i < words.length; i++) {
      final a = words.take(i).join(' '), b = words.skip(i).join(' ');
      final m = math.max(_w(a, size), _w(b, size));
      if (m < bestW) {
        bestW = m;
        best = [a, b];
      }
    }
    return LineFit(best, math.min(twoLineMax ?? size, size * width / bestW), width);
  }
}

/// Draws a [LineFit]: each line is still wrapped in a scale-down box, so no font metric can overflow it.
class FitLines extends StatelessWidget {
  final LineFit fit;
  final Color color;
  const FitLines(this.fit, {super.key, this.color = K.white});
  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final (i, l) in fit.lines.indexed) ...[
          if (i > 0) const SizedBox(height: 1),
          SizedBox(width: fit.width, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(l, size: fit.size, color: color))),
        ],
      ]);
}

/// The currency plaque with the coin hanging off its left end and the value right-aligned (Jade adds `btn_plus`).
/// With [amount] the number counts to each new value (kit/ambient.dart CountUp) instead of jumping:
/// fmtNum, or whole numbers when [whole] (Jade).
class CurrencyBar extends StatelessWidget {
  final String coin; // Art.ui('hub/cur_stone') / Art.ui('hub/cur_jade')
  final String value;
  final double? amount;
  final bool whole;
  final VoidCallback? onPlus;
  final String plusLabel;
  final double width;
  const CurrencyBar({super.key, required this.coin, this.value = '', this.amount, this.whole = false, this.onPlus, this.plusLabel = '',
      this.width = 108});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: 26,
        child: Stack(clipBehavior: Clip.none, children: [
          // a B · hanging plaque (the pill redesign of 2026-11-29); the coin hangs over its left cap
          const Positioned.fill(child: PlaqueBox(height: 26, child: SizedBox.shrink())),
          Positioned(left: -13, top: -3, child: KitImage(coin, width: 32, height: 32)),
          // a very long value (a whole-number Jade purse) shrinks before it reaches the coin
          Positioned(left: 22, right: 26, top: 6, child: Align(alignment: Alignment.centerRight, child: FittedBox(fit: BoxFit.scaleDown,
              child: amount == null
                  ? St(value, size: 14)
                  : CountUp(amount!, format: whole ? (v) => '${v.round()}' : fmtNum, build: (s) => St(s, size: 14))))),
          if (onPlus != null) Positioned(right: -6, top: 0, child: RoundButton(RoundKind.plus, size: 26, onTap: onPlus, semantics: plusLabel)),
        ]),
      );
}

/// The Menu fan (56 x 56) with its label at y 50.
class MenuButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const MenuButton({super.key, required this.label, this.onTap});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        semantics: label,
        child: SizedBox(width: 56, height: 70, child: Stack(clipBehavior: Clip.none, children: [
          KitImage(Art.ui('hub/menu'), width: 56, height: 56, dropShadow: const Offset(0, 2)),
          Positioned(left: -20, right: -20, top: 50, child: St(label, size: 12, align: TextAlign.center)),
        ])),
      );
}

/// Data for the shared top bar.
class TopBarData {
  final String portrait, nameHanzi, name, realm, realmSeal, stones, jade;
  /// The raw amounts, when given the bars count up to changes.
  final double? stonesN, jadeN;
  /// The worn frame cosmetic's tint (ProfilePlate.frame).
  final ColorFilter? frame;
  const TopBarData({required this.portrait, required this.nameHanzi, required this.name, required this.realm, required this.realmSeal,
      required this.stones, required this.jade, this.stonesN, this.jadeN, this.frame});
}

/// The top bar's rows: the bars 36 px apart, so the two hanging coins (32 px) never touch.
const double _stonesTop = 16, _jadeTop = 52;

/// The even gaps of the Menu-less row, measured on the painted edges: 14 px from the screen's left edge
/// to the plate (box at x 14), 14 px from the plate's right roller (painted to x 219 of its 214 px box)
/// to the Jade coin's rim (painted 2 px inside its box, which hangs 13 px left of the bar), and 14 px
/// from the Jade "+" (its box ends 6 px past the bar) to the screen's right edge.
const double _edge = 14, _gap = 14, _platePainted = 205, _coinRim = 11;

/// The whole Hub top bar, positioned for a 390-wide Stack. Returns a list of Positioned children.
/// With [menu] (Train) the fan closes the row; without it (Hub: the fan is a side-rail icon) the bars
/// widen to keep the gaps even.
List<Widget> hubTopBar(TopBarData d, {VoidCallback? onProfile, VoidCallback? onJade, VoidCallback? onMenu,
    required String menuLabel, required String buyJadeLabel, required String profileLabel, bool menu = true}) {
  final left = menu ? 228.0 : _edge + _platePainted + _gap + _coinRim; // 244
  final width = menu ? 96.0 : 390 - _edge - 6 - left; // 126
  return [
    Positioned(left: _edge, top: 12, child: ProfilePlate(portrait: d.portrait, nameHanzi: d.nameHanzi, name: d.name, realm: d.realm,
        realmSeal: d.realmSeal, onTap: onProfile, semantics: profileLabel, frame: d.frame)),
    Positioned(left: left, top: _stonesTop, child: CurrencyBar(coin: Art.ui('hub/cur_stone'), value: d.stones, amount: d.stonesN, width: width)),
    Positioned(left: left, top: _jadeTop, child: CurrencyBar(coin: Art.ui('hub/cur_jade'), value: d.jade, amount: d.jadeN, whole: true, onPlus: onJade,
        plusLabel: buyJadeLabel, width: width)),
    if (menu) Positioned(left: 322, top: 9, child: MenuButton(label: menuLabel, onTap: onMenu)),
  ];
}
