// The Hub top bar (F01/F02, 14-UI-Tutorial §1.2): the profile scroll plate (portrait window, brush +
// English name, realm, the realm seal hanging off its corner; no progress bar), the Spirit Stone and
// Jade bars, and the Menu fan. Board geometry: plate at (2, 3) 214 x 72, bars at (222, 8) and
// (222, 40) 108 x 26, Menu at (332, 0) 56 x 70; on phones the bar sits 9 px lower and 12 px in from
// each side (rounded display corners and the cover crop), so the bars are 96 wide (hubTopBar).

import 'package:flutter/widgets.dart';
import 'ambient.dart';
import 'art.dart';
import 'buttons.dart';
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

  @override
  Widget build(BuildContext context) => Pressable(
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
            // a long name (16 letters, F63) shrinks to the plate's scroll (its right rim sits near x 204)
            Positioned(left: 76, top: 17, width: 126, height: 21, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              BrushText(nameHanzi, size: 17),
              const SizedBox(width: 6),
              St(name, size: 11),
            ]))),
            Positioned(left: 77, top: 41, width: 126, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                child: St(realm, size: 13.5, color: K.goldEdge))),
            Positioned(left: 0, top: 46, child: MiniSeal(realmSeal)),
          ]),
        ),
      );
}

/// `bar_currency` with the coin hanging off its left end and the value right-aligned (Jade adds `btn_plus`).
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
          Positioned.fill(child: KitImage(Art.ui('hub/bar_currency'))),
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

/// The whole Hub top bar, positioned for a 390-wide Stack. Returns a list of Positioned children.
List<Widget> hubTopBar(TopBarData d, {VoidCallback? onProfile, VoidCallback? onJade, VoidCallback? onMenu,
    required String menuLabel, required String buyJadeLabel, required String profileLabel}) => [
      Positioned(left: 14, top: 12, child: ProfilePlate(portrait: d.portrait, nameHanzi: d.nameHanzi, name: d.name, realm: d.realm,
          realmSeal: d.realmSeal, onTap: onProfile, semantics: profileLabel, frame: d.frame)),
      Positioned(left: 228, top: 17, child: CurrencyBar(coin: Art.ui('hub/cur_stone'), value: d.stones, amount: d.stonesN, width: 96)),
      Positioned(left: 228, top: 49, child: CurrencyBar(coin: Art.ui('hub/cur_jade'), value: d.jade, amount: d.jadeN, whole: true, onPlus: onJade,
          plusLabel: buyJadeLabel, width: 96)),
      Positioned(left: 322, top: 9, child: MenuButton(label: menuLabel, onTap: onMenu)),
    ];
