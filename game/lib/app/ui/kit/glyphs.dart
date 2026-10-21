// The small inline-SVG icons of the boards (lock, kills, drops, retreat arrow, chevrons, clock, ad,
// sweep, retry, star, bolt, lotus, mountain, sliders, close), drawn from the boards' own path data on
// a 24 x 24 viewBox. `PictIcon(Pict.lock, size: 10, color: K.goldEdge)` is
// `<svg width="10" viewBox="0 0 24 24" stroke="#FFE7A0" ...>`.

import 'package:flutter/widgets.dart';

/// One shape of a glyph: an SVG path (`d`), a circle or a rounded rect; stroked or filled.
class PictShape {
  final String? d;
  final double cx, cy, r; // circle
  final Rect? rect;
  final double rx;
  final bool fill;
  const PictShape.path(this.d, {this.fill = false}) : cx = 0, cy = 0, r = 0, rect = null, rx = 0;
  const PictShape.circle(this.cx, this.cy, this.r, {this.fill = false}) : d = null, rect = null, rx = 0;
  const PictShape.rect(this.rect, {this.rx = 0, this.fill = false}) : d = null, cx = 0, cy = 0, r = 0;
}

class Pict {
  final List<PictShape> shapes;
  final double stroke;
  final bool roundJoin;
  const Pict(this.shapes, {this.stroke = 2.6, this.roundJoin = false});

  static const lock = Pict([PictShape.rect(Rect.fromLTWH(5, 11, 14, 10), rx: 2), PictShape.path('M8 11V8a4 4 0 0 1 8 0v3')], stroke: 3.2);
  static const kills = Pict([PictShape.path('M14 3h7v7L9 22l-7-7z')], stroke: 2.6);
  static const drops = Pict([PictShape.path('M5 9h14l-1 11H6z'), PictShape.path('M9 9V6a3 3 0 0 1 6 0v3')], stroke: 2.4);
  static const retreat = Pict([PictShape.path('M20 12H6M11 6l-6 6 6 6')], stroke: 3);
  static const chevronDown = Pict([PictShape.path('M6 9l6 6 6-6')], stroke: 3.4);
  static const chevronRight = Pict([PictShape.path('M9 5l7 7-7 7')], stroke: 4, roundJoin: true);
  static const sliders = Pict([
    PictShape.path('M4 7h10M18 7h2M4 17h4M12 17h8'), PictShape.circle(16, 7, 2.4), PictShape.circle(10, 17, 2.4),
  ], stroke: 2.6);
  static const clock = Pict([PictShape.circle(12, 12, 9), PictShape.path('M12 7v5l3 2')], stroke: 2.8);
  static const stopwatch = Pict([PictShape.circle(12, 13, 8), PictShape.path('M12 9v4l3 2M9 2h6')], stroke: 2.4);
  static const up = Pict([PictShape.path('M12 20V5M6 11l6-6 6 6')], stroke: 3.4);
  static const upShort = Pict([PictShape.path('M12 19V5M6 11l6-6 6 6')], stroke: 3.2, roundJoin: true);
  static const down = Pict([PictShape.path('M12 4v15M6 13l6 6 6-6')], stroke: 3.4);
  static const check = Pict([PictShape.path('M5 13l5 5L20 7')], stroke: 4.5, roundJoin: true);
  static const checkSmall = Pict([PictShape.path('M4 12l5 5L20 7')], stroke: 4, roundJoin: true);
  static const ad = Pict([PictShape.rect(Rect.fromLTWH(3, 5, 18, 14), rx: 2), PictShape.path('M10 9l5 3-5 3z', fill: true)], stroke: 2.4, roundJoin: true);
  static const adOutline = Pict([PictShape.rect(Rect.fromLTWH(3, 5, 18, 14), rx: 2), PictShape.path('M10 9l5 3-5 3z')], stroke: 3, roundJoin: true);
  static const sweep = Pict([PictShape.path('M4 20l6-6M14 4l6 6-8 8-6-6z')], stroke: 2.4, roundJoin: true);
  static const retry = Pict([PictShape.path('M3 12a9 9 0 1 0 3-6.7'), PictShape.path('M3 4v5h5')], stroke: 2.6, roundJoin: true);
  static const star = Pict([PictShape.path('M12 2l3 6.5 7 .8-5.2 4.8 1.5 7L12 17.6 5.7 21l1.5-7L2 9.3l7-.8z', fill: true)], stroke: 1.5);
  static const bolt = Pict([PictShape.path('M13 2L5 13h5l-2 9 9-12h-5z', fill: true)]);
  static const lotus = Pict([PictShape.path('M12 3c3 3 3 7 0 10-3-3-3-7 0-10zM4 12c4-1 7 1 8 5-4 1-7-1-8-5zm16 0c-4-1-7 1-8 5 4 1 7-1 8-5z', fill: true)]);
  static const mountain = Pict([PictShape.path('M4 18 9 8l3 6 3-9 5 13z')], stroke: 2.8, roundJoin: true);
  static const close = Pict([PictShape.path('M6 6l12 12M18 6L6 18')], stroke: 4);
}

/// Paints a [Pict] at [size] (24-unit viewBox scaled), stroke/fill in [color]; filled shapes of a
/// star get an optional [outline].
class PictIcon extends StatelessWidget {
  final Pict glyph;
  final double size;
  final Color color;
  final Color? outline;
  final double? strokeWidth;
  const PictIcon(this.glyph, {super.key, this.size = 14, required this.color, this.outline, this.strokeWidth});
  @override
  Widget build(BuildContext context) =>
      IgnorePointer(child: CustomPaint(size: Size.square(size), painter: _PictPainter(glyph, color, outline, strokeWidth ?? glyph.stroke)));
}

class _PictPainter extends CustomPainter {
  final Pict g;
  final Color color;
  final Color? outline;
  final double sw;
  _PictPainter(this.g, this.color, this.outline, this.sw);

  static final _cache = <String, Path>{};

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.round
      ..strokeJoin = g.roundJoin ? StrokeJoin.round : StrokeJoin.miter
      ..color = color
      ..isAntiAlias = true;
    final fill = Paint()..color = color..isAntiAlias = true;
    for (final s in g.shapes) {
      Path p;
      if (s.d != null) {
        p = _cache.putIfAbsent(s.d!, () => parsePictPath(s.d!));
      } else if (s.rect != null) {
        p = Path()..addRRect(RRect.fromRectAndRadius(s.rect!, Radius.circular(s.rx)));
      } else {
        p = Path()..addOval(Rect.fromCircle(center: Offset(s.cx, s.cy), radius: s.r));
      }
      if (s.fill) {
        canvas.drawPath(p, fill);
        if (outline != null) canvas.drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = sw..color = outline!..strokeJoin = StrokeJoin.round);
      } else {
        canvas.drawPath(p, stroke);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PictPainter o) => o.g != g || o.color != color || o.sw != sw || o.outline != outline;
}

/// A small SVG path-data parser (M L H V C S Q A Z, absolute and relative, implicit repeats).
Path parsePictPath(String d) {
  final path = Path();
  final tokens = RegExp(r'[MmLlHhVvCcSsQqAaZz]|-?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?').allMatches(d).map((m) => m.group(0)!).toList();
  var i = 0;
  var cmd = 'M';
  var x = 0.0, y = 0.0, sx = 0.0, sy = 0.0, lcx = 0.0, lcy = 0.0;
  bool isCmd(String t) => RegExp(r'^[A-Za-z]$').hasMatch(t);
  double n() => double.parse(tokens[i++]);
  while (i < tokens.length) {
    if (isCmd(tokens[i])) cmd = tokens[i++];
    final rel = cmd == cmd.toLowerCase();
    final c = cmd.toUpperCase();
    switch (c) {
      case 'M':
        final nx = n(), ny = n();
        x = rel ? x + nx : nx;
        y = rel ? y + ny : ny;
        path.moveTo(x, y);
        sx = x;
        sy = y;
        cmd = rel ? 'l' : 'L'; // implicit lineto after a moveto
      case 'L':
        final nx = n(), ny = n();
        x = rel ? x + nx : nx;
        y = rel ? y + ny : ny;
        path.lineTo(x, y);
      case 'H':
        final nx = n();
        x = rel ? x + nx : nx;
        path.lineTo(x, y);
      case 'V':
        final ny = n();
        y = rel ? y + ny : ny;
        path.lineTo(x, y);
      case 'C':
        var x1 = n(), y1 = n(), x2 = n(), y2 = n(), ex = n(), ey = n();
        if (rel) {
          x1 += x; y1 += y; x2 += x; y2 += y; ex += x; ey += y;
        }
        path.cubicTo(x1, y1, x2, y2, ex, ey);
        lcx = x2;
        lcy = y2;
        x = ex;
        y = ey;
      case 'S':
        var x2 = n(), y2 = n(), ex = n(), ey = n();
        if (rel) {
          x2 += x; y2 += y; ex += x; ey += y;
        }
        path.cubicTo(2 * x - lcx, 2 * y - lcy, x2, y2, ex, ey);
        lcx = x2;
        lcy = y2;
        x = ex;
        y = ey;
      case 'Q':
        var x1 = n(), y1 = n(), ex = n(), ey = n();
        if (rel) {
          x1 += x; y1 += y; ex += x; ey += y;
        }
        path.quadraticBezierTo(x1, y1, ex, ey);
        x = ex;
        y = ey;
      case 'A':
        final rx = n(), ry = n(), rot = n(), large = n(), sweep = n();
        var ex = n(), ey = n();
        if (rel) {
          ex += x;
          ey += y;
        }
        path.arcToPoint(Offset(ex, ey), radius: Radius.elliptical(rx, ry), rotation: rot, largeArc: large != 0, clockwise: sweep != 0);
        x = ex;
        y = ey;
      case 'Z':
        path.close();
        x = sx;
        y = sy;
        if (i < tokens.length && !isCmd(tokens[i])) i++; // stray number after Z
      default:
        i++;
    }
  }
  return path;
}
