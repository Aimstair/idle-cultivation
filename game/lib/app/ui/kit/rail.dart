// `.ico` rail icon (F01 side rails, Menu grid): a 64 x 64 illustrated icon that breaks out of its
// own disc, the `.st` label underneath (y 56, 13 px), and its status: `.bdg` number / "!", a ribbon
// tag ("Best Value!" tilted at the top-left, "FREE" centred on top), a timer chip, or the locked
// state (grayscale .85, brightness .75, `lock_badge` at (38, 30), the unlock realm as the label).

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'art.dart';
import 'buttons.dart';
import 'chips.dart';
import 'motion.dart';
import 'text.dart';
import 'tokens.dart';

enum RailMotion { none, wobble, sway }

class RailIcon extends StatelessWidget {
  final String icon; // Art.ui('hub/map')
  final String label;
  final VoidCallback? onTap;
  final String? badge;
  final String? bestValueTag, freeTag, chip;
  final bool locked;
  final RailMotion motion;
  final String? semantics;
  const RailIcon({super.key, required this.icon, required this.label, this.onTap, this.badge, this.bestValueTag, this.freeTag,
      this.chip, this.locked = false, this.motion = RailMotion.none, this.semantics});

  @override
  Widget build(BuildContext context) {
    Widget image = KitImage(icon, width: 64, height: 64, dropShadow: const Offset(0, 2), filter: locked ? grayBright(.85, .75) : null);
    if (motion != RailMotion.none) {
      final child = image;
      image = Looping(builder: (c, t) => Transform.rotate(
            angle: motion == RailMotion.wobble ? Kf.wobble(t) : Kf.sway(t),
            // wobble: transform-origin 50% 90%; sway2: 50% 8%
            alignment: motion == RailMotion.wobble ? const Alignment(0, .8) : const Alignment(0, -.84),
            child: child,
          ));
    }
    return Pressable(
      onTap: onTap,
      sink: 2,
      semantics: semantics ?? label,
      child: SizedBox(
        width: 64,
        height: 74,
        child: Stack(clipBehavior: Clip.none, children: [
          image,
          if (locked) Positioned(left: 38, top: 30, child: KitImage(Art.ui('kit/map/lock_badge'), width: 24, height: 24)),
          Positioned(left: -20, right: -20, top: 56, child: St(label, size: 13, align: TextAlign.center)),
          if (badge != null) Positioned(right: -1, top: 0, child: KitBadge(badge!)),
          if (bestValueTag != null)
            Positioned(left: -2, top: -8, child: Transform.rotate(angle: -8 * math.pi / 180, alignment: Alignment.center,
                child: RibbonTag.bestValue(bestValueTag!))),
          if (freeTag != null) Positioned(left: -20, right: -20, top: -4, child: Center(child: RibbonTag.free(freeTag!))),
          if (chip != null) Positioned(left: -20, right: -20, top: -4, child: Center(child: KitChip(chip!, size: 10))),
        ]),
      ),
    );
  }
}

/// The round Auto (Routine) button above the Train tile: 56 x 56 hourglass, label at y 48.
class AutoButton extends StatelessWidget {
  final String label;
  final bool on;
  final VoidCallback? onTap;
  final String? semantics;
  const AutoButton({super.key, required this.label, this.on = true, this.onTap, this.semantics});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        semantics: semantics ?? label,
        child: SizedBox(width: 56, height: 66, child: Stack(clipBehavior: Clip.none, children: [
          KitImage(Art.ui('hub/act_auto'), width: 56, height: 56, opacity: on ? 1 : .45, dropShadow: const Offset(0, 2)),
          Positioned(left: -20, right: -20, top: 48, child: St(label, size: 12, align: TextAlign.center, color: on ? K.white : K.dim)),
        ])),
      );
}
