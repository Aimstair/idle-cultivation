// Full-bleed screens (decided 2026-11-23 with the user: no black bars on any phone shape).
//
// The boards are a fixed 390 x 844 stage. PhoneFrame (router/routes.dart) always shows the whole stage
// (contain fit, the UI is never trimmed) and lets screens draw past its edges into the rest of the
// screen: on a taller phone there is extra room above and below, on a wider one (system bars showing,
// foldables, tablets) extra room left and right. [StageBleed] carries those margins in stage units;
// [Bleed] stretches a full-stage background layer over them, so the edges show the screen's own art.
//
// Rule for screens: wrap each full-screen background / scrim layer (the ground or battle art, the
// map, dark gradients across the whole screen, modal dims) in [Bleed]. UI stays inside 390 x 844.
// Art drawn with BoxFit.cover keeps filling (the 1080 x 1920 backgrounds are 9:16, wider than any
// phone, so a wider box only shows more of the picture).

import 'package:flutter/widgets.dart';

/// Stage units visible beyond each edge of the 390 x 844 stage (x = left and right, y = top and bottom).
class StageBleed extends InheritedWidget {
  final double x, y;
  const StageBleed({super.key, required this.x, required this.y, required super.child});

  static StageBleed? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<StageBleed>();

  /// The margins, zero outside a PhoneFrame (tests, captures at exactly 390 x 844).
  static EdgeInsets of(BuildContext context) {
    final b = maybeOf(context);
    return b == null ? EdgeInsets.zero : EdgeInsets.symmetric(horizontal: b.x, vertical: b.y);
  }

  @override
  bool updateShouldNotify(StageBleed old) => old.x != x || old.y != y;
}

/// Stretches [child] over the stage bleed on the chosen edges. Use it on a layer that touches those
/// stage edges: a full-stage background (`Positioned.fill`, all edges), a band along the top of the
/// stage (`bottom: false`) or along the bottom (`top: false`), and so on.
class Bleed extends StatelessWidget {
  final Widget child;
  final bool left, top, right, bottom;
  const Bleed({super.key, required this.child, this.left = true, this.top = true, this.right = true, this.bottom = true});

  /// Sideways only (e.g. art that already scrolls vertically past the stage).
  const Bleed.horizontal({super.key, required this.child}) : left = true, right = true, top = false, bottom = false;

  @override
  Widget build(BuildContext context) {
    final b = StageBleed.of(context);
    if (b == EdgeInsets.zero) return child;
    return Stack(clipBehavior: Clip.none, fit: StackFit.expand, children: [
      Positioned(left: left ? -b.left : 0, top: top ? -b.top : 0, right: right ? -b.right : 0, bottom: bottom ? -b.bottom : 0, child: child),
    ]);
  }
}

/// A ClipRect for a screen's root that still lets [Bleed] layers reach the phone's edges: it clips to
/// the stage plus the bleed instead of to the stage (the frame clips to the phone anyway).
class BleedClipRect extends StatelessWidget {
  final Widget child;
  const BleedClipRect({super.key, required this.child});
  @override
  Widget build(BuildContext context) => ClipRect(clipper: _BleedRect(StageBleed.of(context)), child: child);
}

class _BleedRect extends CustomClipper<Rect> {
  final EdgeInsets b;
  _BleedRect(this.b);
  @override
  Rect getClip(Size size) => Rect.fromLTRB(-b.left, -b.top, size.width + b.right, size.height + b.bottom);
  @override
  bool shouldReclip(_BleedRect o) => o.b != b;
}
