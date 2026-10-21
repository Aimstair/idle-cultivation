// Inline stroke icons of the boards: the 24-unit `<svg viewBox="0 0 24 24">` glyphs drawn in
// medallions, chips and buttons (sub-nav, loadouts, lock, sort, chevrons, sword types...). A small
// SVG path parser (M L H V C S Q T A Z, absolute and relative) turns the boards' `d` strings into
// Flutter paths, so every glyph is the board's own path.

import 'package:flutter/widgets.dart';
import 'tokens.dart';

/// One glyph: stroked and/or filled path strings in a 24-unit box.
class GlyphDef {
  final List<String> strokes, fills;
  final double width;
  final bool round;
  const GlyphDef({this.strokes = const [], this.fills = const [], this.width = 2.4, this.round = true});
}

/// Circle and rounded-rect helpers as path strings (`<circle>`, `<rect rx>`).
String circlePath(double cx, double cy, double r) => 'M${cx - r} ${cy}a$r $r 0 1 0 ${2 * r} 0a$r $r 0 1 0 ${-2 * r} 0z';
String rectPath(double x, double y, double w, double h, double rx) =>
    'M${x + rx} ${y}h${w - 2 * rx}a$rx $rx 0 0 1 $rx ${rx}v${h - 2 * rx}a$rx $rx 0 0 1 ${-rx} ${rx}h${-(w - 2 * rx)}'
    'a$rx $rx 0 0 1 ${-rx} ${-rx}v${-(h - 2 * rx)}a$rx $rx 0 0 1 $rx ${-rx}z';

/// The boards' glyphs (paths copied from the F30-F34 / F53 markup).
abstract final class Glyphs {
  // Character sub-nav
  static final navOverview = GlyphDef(strokes: [circlePath(12, 8, 4), 'M4 21c0-4.4 3.6-7 8-7s8 2.6 8 7']);
  static const navEquipment = GlyphDef(strokes: ['M14 4l6 6L9 21l-6-6z', 'M3 15l6 6M18 2l4 4']);
  static const navTechniques = GlyphDef(strokes: [
    'M3 5h7a2 2 0 0 1 2 2v13a2 2 0 0 0-2-2H3z',
    'M21 5h-7a2 2 0 0 0-2 2v13a2 2 0 0 1 2-2h7z',
  ]);
  static const navBag = GlyphDef(strokes: ['M8 8c-3 2-5 5-5 9a4 4 0 0 0 4 4h10a4 4 0 0 0 4-4c0-4-2-7-5-9', 'M8 8h8l-1-4H9z']);
  static final navPets = GlyphDef(fills: [
    circlePath(6, 10, 2.2), circlePath(18, 10, 2.2), circlePath(9.5, 5.5, 2.2), circlePath(14.5, 5.5, 2.2),
    'M12 10c-3.5 0-6 3-6 6a3 3 0 0 0 3 3c1 0 2-.5 3-.5s2 .5 3 .5a3 3 0 0 0 3-3c0-3-2.5-6-6-6z',
  ]);
  static const navCosmetics = GlyphDef(strokes: ['M9 3l3 3 3-3 5 3-2 6-2-1v10H8V11l-2 1-2-6z', 'M12 6v7']);
  // Loadout medallions (F30)
  static const loMeditate = GlyphDef(strokes: [
    'M12 3c2.5 2.5 2.5 6.5 0 9-2.5-2.5-2.5-6.5 0-9z',
    'M3 11c4 .2 7 2.4 9 6-4-.2-7-2.4-9-6zM21 11c-4 .2-7 2.4-9 6 4-.2 7-2.4 9-6z',
    'M5 19c4 2 10 2 14 0',
  ]);
  static const loBattle = GlyphDef(strokes: ['M14 3h7v7L8 23l-7-7z', 'M5 16l3 3']);
  static const loTribulation = GlyphDef(fills: ['M13 2L5 13h5l-2 9 9-12h-5z'], strokes: ['M13 2L5 13h5l-2 9 9-12h-5z'], width: 1);
  // Controls
  static const wand = GlyphDef(strokes: ['M4 20L15 9M14 4v3M18 6l-2 2M20 10h-3M9 4l1 2'], width: 2.6);
  static const swordMini = GlyphDef(strokes: ['M14 3h7v7L8 23l-7-7z'], width: 3);
  static final lock = GlyphDef(strokes: [rectPath(5, 11, 14, 10, 2), 'M8 11V8a4 4 0 0 1 8 0v3'], width: 2.6);
  static const sort = GlyphDef(strokes: ['M4 6h16M4 12h10M4 18h5', 'M18 10v8M15 15l3 3 3-3'], width: 2.6);
  static const chevronRight = GlyphDef(strokes: ['M9 6l6 6-6 6'], width: 3.4);
  static const chevronDown = GlyphDef(strokes: ['M6 9l6 6 6-6'], width: 3.4);
  static const arrowRight = GlyphDef(strokes: ['M5 12h14M13 6l6 6-6 6'], width: 3);
  static const check = GlyphDef(strokes: ['M4 12l5 5L20 7'], width: 3.5);
  static const arrowUp = GlyphDef(strokes: ['M12 19V5M6 11l6-6 6 6'], width: 3.5);
  static const arrowDown = GlyphDef(strokes: ['M12 5v14M6 13l6 6 6-6'], width: 3.5);
  static final timer = GlyphDef(strokes: [circlePath(12, 13, 8), 'M12 9v4l3 2M9 3h6'], width: 2.6);
  // Sword type chips (F53)
  static const typeJian = GlyphDef(strokes: ['M4 20 16 8M14 6l4 4M16 4l4 4']);
  static const typeSaber = GlyphDef(strokes: ['M5 19C9 15 13 10 20 4M20 4l-1 6M20 4l-6 1']);
  static const typeGreat = GlyphDef(strokes: ['M3 21 15 9M13 5l6 6M17 3l4 4']);
}

/// Draws a [GlyphDef] at [size] (the SVG's width/height) in [color].
class Glyph extends StatelessWidget {
  final GlyphDef def;
  final double size;
  final Color color;
  final double? width;
  const Glyph(this.def, {super.key, this.size = 24, this.color = K.goldEdge, this.width});
  @override
  Widget build(BuildContext context) =>
      IgnorePointer(child: CustomPaint(size: Size.square(size), painter: _GlyphPainter(def, color, width ?? def.width)));
}

final _cache = <String, Path>{};
Path svgPath(String d) => _cache.putIfAbsent(d, () => _parse(d));

class _GlyphPainter extends CustomPainter {
  final GlyphDef def;
  final Color color;
  final double width;
  _GlyphPainter(this.def, this.color, this.width);

  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 24);
    final fill = Paint()..color = color..isAntiAlias = true;
    for (final d in def.fills) {
      c.drawPath(svgPath(d), fill);
    }
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..isAntiAlias = true
      ..strokeCap = def.round ? StrokeCap.round : StrokeCap.butt
      ..strokeJoin = def.round ? StrokeJoin.round : StrokeJoin.miter;
    for (final d in def.strokes) {
      c.drawPath(svgPath(d), stroke);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_GlyphPainter o) => o.def != def || o.color != color || o.width != width;
}

final _tok = RegExp(r'[MmLlHhVvCcSsQqTtAaZz]|[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?');

Path _parse(String d) {
  final t = [for (final m in _tok.allMatches(d)) m.group(0)!];
  final p = Path();
  var i = 0;
  var cmd = 'M';
  var x = 0.0, y = 0.0, sx = 0.0, sy = 0.0;
  double? cx, cy; // last cubic / quad control point (for S / T)
  var lastQuad = false;
  bool isCmd(String s) => RegExp(r'^[A-Za-z]$').hasMatch(s);
  double n() => double.parse(t[i++]);
  bool flag() {
    // arc flags may be packed ("01"): take one character
    final s = t[i];
    if (s.length > 1 && (s.startsWith('0') || s.startsWith('1')) && !s.contains('.')) {
      t[i] = s.substring(1);
      return s[0] == '1';
    }
    i++;
    return s == '1';
  }

  while (i < t.length) {
    if (isCmd(t[i])) cmd = t[i++];
    final rel = cmd == cmd.toLowerCase();
    final ox = rel ? x : 0.0, oy = rel ? y : 0.0;
    switch (cmd.toUpperCase()) {
      case 'M':
        x = ox + n();
        y = oy + n();
        p.moveTo(x, y);
        sx = x;
        sy = y;
        cmd = rel ? 'l' : 'L'; // implicit lineto after the first pair
        cx = null;
      case 'L':
        x = ox + n();
        y = oy + n();
        p.lineTo(x, y);
        cx = null;
      case 'H':
        x = ox + n();
        p.lineTo(x, y);
        cx = null;
      case 'V':
        y = oy + n();
        p.lineTo(x, y);
        cx = null;
      case 'C':
        final x1 = ox + n(), y1 = oy + n(), x2 = ox + n(), y2 = oy + n();
        x = ox + n();
        y = oy + n();
        p.cubicTo(x1, y1, x2, y2, x, y);
        cx = x2;
        cy = y2;
        lastQuad = false;
      case 'S':
        final x1 = cx != null && !lastQuad ? 2 * x - cx : x, y1 = cy != null && !lastQuad ? 2 * y - cy : y;
        final x2 = ox + n(), y2 = oy + n();
        x = ox + n();
        y = oy + n();
        p.cubicTo(x1, y1, x2, y2, x, y);
        cx = x2;
        cy = y2;
        lastQuad = false;
      case 'Q':
        final x1 = ox + n(), y1 = oy + n();
        x = ox + n();
        y = oy + n();
        p.quadraticBezierTo(x1, y1, x, y);
        cx = x1;
        cy = y1;
        lastQuad = true;
      case 'T':
        final x1 = cx != null && lastQuad ? 2 * x - cx : x, y1 = cy != null && lastQuad ? 2 * y - cy : y;
        x = ox + n();
        y = oy + n();
        p.quadraticBezierTo(x1, y1, x, y);
        cx = x1;
        cy = y1;
        lastQuad = true;
      case 'A':
        final rx = n(), ry = n(), rot = n();
        final large = flag(), sweep = flag();
        x = ox + n();
        y = oy + n();
        p.arcToPoint(Offset(x, y), radius: Radius.elliptical(rx.abs(), ry.abs()), rotation: rot, largeArc: large, clockwise: sweep);
        cx = null;
      case 'Z':
        p.close();
        x = sx;
        y = sy;
        cx = null;
        if (i < t.length && !isCmd(t[i])) cmd = rel ? 'l' : 'L';
      default:
        i++;
    }
  }
  return p;
}
