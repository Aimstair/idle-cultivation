// The activity tiles (14-UI-Tutorial §1.5) with the boards' exact geometry: a 118 px dark fade,
// `ledge_divider` at bottom 98, Battle / Cultivate / Train tiles with their chips. Each board draws
// the active tile its own way, reproduced here per active activity:
//   F01 Cultivate active: centre 104 x 114 (92 px icon, bob), jade glow + dashed ring; sides 88 x 102.
//   F02 Train active:     right 104 x 114 at right 14 (violet glow + ring); centre 88 x 102.
//   F10 Battle active:    left 88 x 102 with a red glow + 76 px ring; centre stays 104 x 114.
// A tile's chip (the zone "Grove Z3", a lock's realm) is centred over its icon (user, 2026-11-29; the
// boards hung it off the icon's top-right corner).

import 'package:flutter/widgets.dart';
import 'art.dart';
import 'bleed.dart';
import 'buttons.dart';
import 'chips.dart';
import 'motion.dart';
import 'text.dart';
import 'tokens.dart';

enum TileKind { battle, cultivate, train }

class TileData {
  final String label, chip;
  final bool locked;
  final VoidCallback? onTap;
  final String semantics;
  const TileData({required this.label, required this.chip, this.locked = false, this.onTap, this.semantics = ''});
}

class ActivityTilesBar extends StatelessWidget {
  final TileKind active;
  final TileData battle, cultivate, train;
  const ActivityTilesBar({super.key, required this.active, required this.battle, required this.cultivate, required this.train});

  /// Children for the full-screen 390 x 844 Stack (bottom-anchored).
  List<Widget> positioned() => [
        // the fade reaches the phone's sides and foot (bleed.dart)
        Positioned(left: 0, right: 0, bottom: 0, height: 118, child: const IgnorePointer(child: EdgeBand.bottom(outer: K.rose3, child: DecoratedBox(decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Color(0x001A0804), Color(0xD11A0804), K.rose3], stops: [0, .4, 1])))))),
        Positioned(left: 0, bottom: 98, child: IgnorePointer(child: KitImage(Art.ui('hub/ledge_divider'), width: 390, height: 16))),
        // Battle
        Positioned(left: 22, bottom: 8, child: _side(TileKind.battle, battle, 'hub/act_battle', K.tileBattle, K.tileBattle,
            glow: active == TileKind.battle ? const [Color(0xE6FF9678), Color(0x59E0533D), Color(0x00E0533D)] : null)),
        // Cultivate
        if (active == TileKind.train)
          Positioned(left: 151, bottom: 8, child: _side(TileKind.cultivate, cultivate, 'hub/act_cultivate', K.tileCultivateChip, K.tileCultivate))
        else
          Positioned(left: 143, bottom: 10, child: _big(cultivate, 'hub/act_cultivate', K.tileCultivateChip, K.tileCultivate,
              glow: active == TileKind.cultivate ? const [Color(0xE6A0FFD6), Color(0x593FC79A), Color(0x003FC79A)] : null)),
        // Train
        if (active == TileKind.train)
          Positioned(right: 14, bottom: 10, child: _big(train, 'hub/act_train', K.tileTrain, K.tileTrainOn,
              glow: const [Color(0xE6E6DCFF), Color(0x598C7BD9), Color(0x008C7BD9)]))
        else
          Positioned(right: 22, bottom: 8, child: _side(TileKind.train, train, 'hub/act_train', K.tileTrain, K.tileTrain)),
      ];

  Widget _lockable(TileData d, Widget child) => Pressable(onTap: d.onTap, sink: 2, semantics: d.semantics, child: child);

  Widget _side(TileKind k, TileData d, String icon, Color chipColor, Color labelColor, {List<Color>? glow}) => _lockable(d, SizedBox(
        width: 88,
        height: 102,
        child: Stack(clipBehavior: Clip.none, children: [
          if (glow != null) ...[
            Positioned(left: -4, top: -6, child: Looping(builder: (c, t) => Opacity(opacity: Kf.pulse(t),
                child: RadialGlow(width: 96, height: 96, colors: glow, stops: const [0, .6, 1])))),
            Positioned(left: 6, top: 4, child: Looping(builder: (c, t) => Transform.rotate(angle: Kf.spin(t, 10),
                child: const DashedCircle(size: 76, width: 2.5, color: Color(0xE6FFE7A0))))),
          ],
          Positioned(left: 4, top: 2, child: KitImage(Art.ui(icon), width: 80, height: 80, opacity: d.locked ? .45 : (glow != null ? 1 : .95))),
          if (d.locked) Positioned(left: 50, top: 44, child: KitImage(Art.ui('kit/map/lock_badge'), width: 24, height: 24)),
          if (d.chip.isNotEmpty) Positioned(left: -20, right: -20, top: 0, child: Center(child: KitChip(d.chip, color: chipColor))),
          Positioned(left: -20, right: -20, bottom: 2, child: St(d.label, size: 15, color: labelColor, align: TextAlign.center)),
        ]),
      ));

  Widget _big(TileData d, String icon, Color chipColor, Color labelColor, {List<Color>? glow}) => _lockable(d, SizedBox(
        width: 104,
        height: 114,
        child: Stack(clipBehavior: Clip.none, children: [
          if (glow != null) ...[
            Positioned(left: 2, top: 2, child: Looping(builder: (c, t) => Opacity(opacity: Kf.pulse(t),
                child: RadialGlow(width: 100, height: 100, colors: glow, stops: const [0, .6, 1])))),
            Positioned(left: 10, top: 10, child: Looping(builder: (c, t) => Transform.rotate(angle: Kf.spin(t, 10),
                child: const DashedCircle(size: 84, width: 2.5, color: Color(0xE6FFE7A0))))),
          ],
          Positioned(left: 6, top: 2, child: glow != null
              ? Looping(builder: (c, t) => Transform.translate(offset: Offset(0, Kf.bob(t)), child: KitImage(Art.ui(icon), width: 92, height: 92)))
              : KitImage(Art.ui(icon), width: 92, height: 92, opacity: .95)),
          if (d.chip.isNotEmpty) Positioned(left: -20, right: -20, top: 6, child: Center(child: KitChip(d.chip, color: chipColor))),
          Positioned(left: -20, right: -20, bottom: 0, child: St(d.label, size: 16, color: labelColor, align: TextAlign.center)),
        ]),
      ));

  @override
  Widget build(BuildContext context) => SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: positioned()));
}
