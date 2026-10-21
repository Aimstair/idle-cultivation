// Multi-colour inline SVG art of the boards (the F66 Menu's illustrated entries, the F57 Jade Shop
// icons): each element is the board's own path data with its fill (flat or a vertical gradient over
// the element's box, as SVG's default objectBoundingBox), stroke and group transform, painted on the
// board's viewBox. Single-colour stroke glyphs use `Glyph` (glyph.dart) instead.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'glyph.dart';

/// `<ellipse>` as path data.
String ellipsePath(double cx, double cy, double rx, double ry) =>
    'M${cx - rx} ${cy}a$rx $ry 0 1 0 ${2 * rx} 0a$rx $ry 0 1 0 ${-2 * rx} 0z';

class SvgEl {
  final String d;
  final Color? fill;
  final List<Color>? grad; // vertical linear gradient (x1=0 y1=0 x2=0 y2=1)
  final List<double>? stops;
  final Color? stroke;
  final double sw;
  final double opacity;
  final bool roundCap, roundJoin;
  /// Group transform: translate(tx ty) rotate(rot).
  final double tx, ty, rot;
  const SvgEl(this.d, {this.fill, this.grad, this.stops, this.stroke, this.sw = 2.4, this.opacity = 1, this.roundCap = true,
      this.roundJoin = true, this.tx = 0, this.ty = 0, this.rot = 0});
}

class SvgArt {
  final double viewBox;
  final List<SvgEl> els;
  const SvgArt(this.els, {this.viewBox = 64});
}

/// Paints [art] in a [size] box.
class SvgArtIcon extends StatelessWidget {
  final SvgArt art;
  final double size;
  const SvgArtIcon(this.art, {super.key, this.size = 64});
  @override
  Widget build(BuildContext context) => IgnorePointer(child: CustomPaint(size: Size.square(size), painter: _SvgArtPainter(art)));
}

class _SvgArtPainter extends CustomPainter {
  final SvgArt art;
  _SvgArtPainter(this.art);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / art.viewBox);
    for (final e in art.els) {
      final p = svgPath(e.d);
      canvas.save();
      if (e.tx != 0 || e.ty != 0) canvas.translate(e.tx, e.ty);
      if (e.rot != 0) canvas.rotate(e.rot * math.pi / 180);
      final a = (e.opacity * 255).round();
      if (e.fill != null || e.grad != null) {
        final f = Paint()..isAntiAlias = true;
        if (e.grad != null) {
          final b = p.getBounds();
          f.shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: e.grad!, stops: e.stops).createShader(b);
          if (e.opacity < 1) f.color = Color.fromARGB(a, 0, 0, 0);
        } else {
          f.color = e.fill!.withAlpha((e.fill!.a * 255 * e.opacity).round());
        }
        canvas.drawPath(p, f);
      }
      if (e.stroke != null && e.sw > 0) {
        canvas.drawPath(p, Paint()
          ..isAntiAlias = true
          ..style = PaintingStyle.stroke
          ..strokeWidth = e.sw
          ..strokeCap = e.roundCap ? StrokeCap.round : StrokeCap.butt
          ..strokeJoin = e.roundJoin ? StrokeJoin.round : StrokeJoin.miter
          ..color = e.stroke!.withAlpha((e.stroke!.a * 255 * e.opacity).round()));
      }
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SvgArtPainter o) => o.art != art;
}
