// A small renderer for the boards' inline `<svg>` illustrations (the Alchemy cauldron, the Forge anvil
// and hammer, the wheel of samsara): each [Shape] is an SVG path string with a solid or gradient fill
// and/or stroke, optional opacity and a rotation about a point, drawn in the SVG's viewBox units.
// Gradients use objectBoundingBox units like SVG's defaults (x1..y2 / cx, cy, r as fractions of the
// shape's bounds), so the paths and stops are copied from the board markup as they are.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import 'glyph.dart';

/// A gradient stop list in the SVG's terms (offset 0..1, colour with its stop-opacity applied).
typedef Stops = List<(double, Color)>;

/// `<linearGradient x1 y1 x2 y2>` in bounding-box fractions.
class LinG {
  final double x1, y1, x2, y2;
  final Stops stops;
  const LinG(this.stops, {this.x1 = 0, this.y1 = 0, this.x2 = 0, this.y2 = 1});
  Shader shader(Rect b) => LinearGradient(
        begin: Alignment(x1 * 2 - 1, y1 * 2 - 1),
        end: Alignment(x2 * 2 - 1, y2 * 2 - 1),
        colors: [for (final s in stops) s.$2],
        stops: [for (final s in stops) s.$1],
      ).createShader(b);
}

/// `<radialGradient cx cy r>` in bounding-box fractions (an ellipse on a non-square box, as in SVG).
class RadG {
  final double cx, cy, r;
  final Stops stops;
  const RadG(this.stops, {this.cx = .5, this.cy = .5, this.r = .5});
  /// Built on the unit square and mapped onto the bounds, so a wide box gets an elliptical gradient.
  Shader shader(Rect b) => ui.Gradient.radial(
        Offset(cx, cy),
        r,
        [for (final s in stops) s.$2],
        [for (final s in stops) s.$1],
        TileMode.clamp,
        Float64List.fromList([
          math.max(b.width, 1e-6), 0, 0, 0, //
          0, math.max(b.height, 1e-6), 0, 0, //
          0, 0, 1, 0, //
          b.left, b.top, 0, 1,
        ]),
      );
}

/// One SVG element as a path: [fill] / [stroke] are a [Color], a [LinG] or a [RadG].
class Shape {
  final String d;
  final Object? fill, stroke;
  final double width, opacity;
  final bool round, roundJoin;
  /// `transform="rotate(deg cx cy)"` then `translate(tx ty)` (applied as SVG lists them: translate first).
  final double rotate, rcx, rcy, tx, ty;
  const Shape(this.d, {this.fill, this.stroke, this.width = 1, this.opacity = 1, this.round = false, this.roundJoin = false,
      this.rotate = 0, this.rcx = 0, this.rcy = 0, this.tx = 0, this.ty = 0});
}

/// SVG primitive helpers as path strings.
String ellipsePath(double cx, double cy, double rx, double ry) =>
    'M${cx - rx} ${cy}a$rx $ry 0 1 0 ${2 * rx} 0a$rx $ry 0 1 0 ${-2 * rx} 0z';
String circleD(double cx, double cy, double r) => circlePath(cx, cy, r);
String rectD(double x, double y, double w, double h, [double rx = 0]) =>
    rx <= 0 ? 'M$x ${y}h${w}v${h}h${-w}z' : rectPath(x, y, w, h, rx);

/// Paints [shapes] from a [viewBox] into the widget's size.
class ShapeArt extends StatelessWidget {
  final List<Shape> shapes;
  final Size viewBox;
  final double width, height;
  const ShapeArt(this.shapes, {super.key, required this.viewBox, required this.width, required this.height});
  @override
  Widget build(BuildContext context) =>
      IgnorePointer(child: CustomPaint(size: Size(width, height), painter: ShapePainter(shapes, viewBox)));
}

class ShapePainter extends CustomPainter {
  final List<Shape> shapes;
  final Size viewBox;
  ShapePainter(this.shapes, this.viewBox);

  static void paintShapes(Canvas c, List<Shape> shapes) {
    for (final s in shapes) {
      final p = svgPath(s.d);
      c.save();
      if (s.tx != 0 || s.ty != 0) c.translate(s.tx, s.ty);
      if (s.rotate != 0) {
        c.translate(s.rcx, s.rcy);
        c.rotate(s.rotate * math.pi / 180);
        c.translate(-s.rcx, -s.rcy);
      }
      final b = p.getBounds();
      Paint paintOf(Object o) {
        final pt = Paint()..isAntiAlias = true;
        if (o is Color) {
          pt.color = o.withValues(alpha: o.a * s.opacity);
        } else {
          pt.color = Color.fromRGBO(0, 0, 0, s.opacity);
          pt.shader = o is LinG ? o.shader(b) : (o as RadG).shader(b);
        }
        return pt;
      }

      if (s.fill != null) c.drawPath(p, paintOf(s.fill!));
      if (s.stroke != null) {
        c.drawPath(
            p,
            paintOf(s.stroke!)
              ..style = PaintingStyle.stroke
              ..strokeWidth = s.width
              ..strokeCap = s.round ? StrokeCap.round : StrokeCap.butt
              ..strokeJoin = s.round || s.roundJoin ? StrokeJoin.round : StrokeJoin.miter);
      }
      c.restore();
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / viewBox.width, size.height / viewBox.height);
    paintShapes(canvas, shapes);
    canvas.restore();
  }

  @override
  bool shouldRepaint(ShapePainter o) => !identical(o.shapes, shapes);
}
