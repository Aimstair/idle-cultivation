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
// phone, so a wider box only shows more of the picture). Vertical gradient bands: [EdgeBand]; full-stage
// radial / diagonal gradients: [BleedGradient]; stage-coordinate painters: [BleedPaint]; scrolling maps:
// BleedMapScroll / MapArtEdges (map.dart); Battle: the Flame view itself reaches into the bleed.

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

/// A layer drawn with a vertical gradient (a band along the top or bottom stage edge, or a full-stage
/// fill), carried into the bleed: it keeps its board size and stops on the stage (stretched sideways
/// only), and the bleed above / below the stage takes [above] / [below], the layer's colour at that
/// edge (null: the layer doesn't touch that edge). Use it instead of [Bleed] for vertical gradients, so
/// a taller phone doesn't shift their stops.
class EdgeBand extends StatelessWidget {
  final Widget child;
  final Color? above, below;
  /// A band along the top of the stage, [outer] its colour at the stage's top edge.
  const EdgeBand.top({super.key, required Color outer, required this.child}) : above = outer, below = null;
  /// A band along the foot of the stage, [outer] its colour at the stage's bottom edge.
  const EdgeBand.bottom({super.key, required Color outer, required this.child}) : above = null, below = outer;
  /// A full-stage layer.
  const EdgeBand.both({super.key, required this.above, required this.below, required this.child});

  @override
  Widget build(BuildContext context) {
    final b = StageBleed.of(context);
    if (b == EdgeInsets.zero) return child;
    return Stack(clipBehavior: Clip.none, fit: StackFit.expand, children: [
      Positioned(left: -b.left, right: -b.right, top: above != null ? -b.top : 0, bottom: below != null ? -b.bottom : 0, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (above != null) SizedBox(height: b.top, child: ColoredBox(color: above!)),
        Expanded(child: child),
        if (below != null) SizedBox(height: b.bottom, child: ColoredBox(color: below!)),
      ])),
    ]);
  }
}

/// A gradient laid out over this box as on the board and carried on over the bleed by the gradient
/// itself (its edge colours clamp beyond its extent): use it for full-stage radial or diagonal
/// gradients, so their geometry doesn't change on a taller or wider phone.
class BleedGradient extends StatelessWidget {
  final Gradient gradient;
  const BleedGradient(this.gradient, {super.key});
  @override
  Widget build(BuildContext context) {
    final b = StageBleed.of(context);
    return Bleed(child: CustomPaint(painter: _GradientPainter(gradient, b)));
  }
}

class _GradientPainter extends CustomPainter {
  final Gradient gradient;
  final EdgeInsets b;
  _GradientPainter(this.gradient, this.b);
  @override
  void paint(Canvas canvas, Size size) {
    final box = Rect.fromLTWH(b.left, b.top, size.width - b.horizontal, size.height - b.vertical);
    canvas.drawRect(Offset.zero & size, Paint()..shader = gradient.createShader(box));
  }

  @override
  bool shouldRepaint(_GradientPainter o) => o.gradient != gradient || o.b != b;
}

/// Paints [painter], written in this box's coordinates (a full-stage painter: 390 x 844), over the
/// bleed too: the canvas spans the phone and (0, 0) stays at the box's corner, so whatever the painter
/// draws past its box (a sky's gradient, hills run on past the sides) shows in the bleed.
class BleedPaint extends StatelessWidget {
  final CustomPainter painter;
  const BleedPaint(this.painter, {super.key});
  @override
  Widget build(BuildContext context) {
    final b = StageBleed.of(context);
    return Bleed(child: CustomPaint(painter: _ShiftedPainter(painter, b)));
  }
}

class _ShiftedPainter extends CustomPainter {
  final CustomPainter inner;
  final EdgeInsets b;
  _ShiftedPainter(this.inner, this.b);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(b.left, b.top);
    inner.paint(canvas, Size(size.width - b.horizontal, size.height - b.vertical));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShiftedPainter o) => o.b != b || o.inner.runtimeType != inner.runtimeType || inner.shouldRepaint(o.inner);
}
