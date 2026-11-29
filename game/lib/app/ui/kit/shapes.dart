// The two shapes that replace the stadium "pill" (user decision 2026-11-29, design/pill-redesign/):
//  A · carved tablet: chamfered corners, for every BUTTON (TabletBox; KitButton draws with it).
//  B · hanging plaque: squared body with gold end caps, for INFO containers, chips, tags and rewards
//      (PlaqueBox; KitPill / KitChip / KitMini / TagPill draw with it).
// Both are painted, never 9-slice, so they stay crisp at every size, and both keep all their parts inside
// their own layout box (end caps and the press shadow included) so they never touch a neighbour.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'tokens.dart';

/// Fill of a tablet or plaque.
enum ShapeTone { rose, well, gold, jade, red, off }

class _Fill {
  final List<Color> face;
  final List<double> stops;
  final Color rimTop, rimMid, rimBottom;
  final Color bevel; // the darker band along the bottom edge of buttons
  const _Fill(this.face, this.stops, this.rimTop, this.rimMid, this.rimBottom, this.bevel);
}

const _goldRim = (K.goldEdge, K.goldRim, K.gold4);

_Fill _fill(ShapeTone t) => switch (t) {
      ShapeTone.rose => _Fill(const [K.rose1, K.rose2, K.rose3], const [0, .4, 1], _goldRim.$1, _goldRim.$2, _goldRim.$3, const Color(0x593C1404)),
      ShapeTone.well => const _Fill([Color(0xD11A0804), Color(0xD11A0804)], [0, 1], K.roseRim, K.roseRim, K.roseRim, Color(0x00000000)),
      ShapeTone.gold => _Fill(const [K.gold1, K.gold2, K.goldDeep, K.gold3], const [0, .3, .78, 1], _goldRim.$1, _goldRim.$2, _goldRim.$3, const Color(0x73965010)),
      ShapeTone.jade => _Fill(const [K.jadeBar1, K.jadeBar2, K.jade3], const [0, .42, 1], _goldRim.$1, _goldRim.$2, _goldRim.$3, const Color(0x73043C28)),
      ShapeTone.red => _Fill(const [K.lac1, K.lac2, K.lac3], const [0, .55, 1.2], _goldRim.$1, _goldRim.$2, _goldRim.$3, const Color(0x80460602)),
      ShapeTone.off => const _Fill([Color(0xFF8E8478), Color(0xFF5E564E)], [0, 1], Color(0xFF8A8076), Color(0xFF7A7066), Color(0xFF5A524A), Color(0x40000000)),
    };

LinearGradient _rimGrad(_Fill f) => LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [f.rimTop, f.rimMid, f.rimBottom], stops: const [0, .45, 1]);
LinearGradient _faceGrad(_Fill f) => LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: f.face,
    stops: f.stops.map((s) => s.clamp(0.0, 1.0)).toList());
const _sheen = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [Color(0x24FFFFFF), Color(0x00FFFFFF)], stops: [0, .45]);

// ───────────────────────────── A · carved tablet (buttons) ─────────────────────────────

/// Octagon with corners cut by [c].
Path _octagon(Rect r, double c) {
  c = math.min(c, math.min(r.width, r.height) / 2);
  return Path()
    ..moveTo(r.left + c, r.top)
    ..lineTo(r.right - c, r.top)
    ..lineTo(r.right, r.top + c)
    ..lineTo(r.right, r.bottom - c)
    ..lineTo(r.right - c, r.bottom)
    ..lineTo(r.left + c, r.bottom)
    ..lineTo(r.left, r.bottom - c)
    ..lineTo(r.left, r.top + c)
    ..close();
}

/// The chamfer for a tablet of height [h]: 5 px on chips-sized buttons up to 10 px on main buttons.
double tabletChamfer(double h) => (h * .2).clamp(5.0, 10.0);

class _TabletPainter extends CustomPainter {
  final ShapeTone tone;
  final double depth; // press shadow under the face, inside the box
  final bool pressed;
  const _TabletPainter(this.tone, this.depth, this.pressed);

  @override
  void paint(Canvas canvas, Size size) {
    final f = _fill(tone);
    final faceH = size.height - depth;
    final dy = pressed ? depth * .6 : 0.0;
    final outer = Rect.fromLTWH(0, dy, size.width, faceH);
    final c = tabletChamfer(faceH);
    // press shadow (the darker base the face sits on)
    if (depth > 0) {
      canvas.drawPath(_octagon(Rect.fromLTWH(0, depth, size.width, faceH), c), Paint()..color = K.rose3);
    }
    canvas.drawPath(_octagon(outer, c), Paint()..color = K.rose); // 1 px outline
    final rim = outer.deflate(1);
    canvas.drawPath(_octagon(rim, c - .6), Paint()..shader = _rimGrad(f).createShader(rim));
    final face = rim.deflate(1.5);
    final facePath = _octagon(face, c - 1.4);
    canvas.drawPath(facePath, Paint()..shader = _faceGrad(f).createShader(face));
    canvas.save();
    canvas.clipPath(facePath);
    canvas.drawRect(face, Paint()..shader = _sheen.createShader(face));
    if (f.bevel.a > 0) canvas.drawRect(Rect.fromLTRB(face.left, face.bottom - 3, face.right, face.bottom), Paint()..color = f.bevel);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TabletPainter o) => o.tone != tone || o.depth != depth || o.pressed != pressed;
}

/// A · carved tablet: the shape of every button. [depth] is the press base under the face (kept inside
/// [height]); [pressed] drops the face onto it.
class TabletBox extends StatelessWidget {
  final ShapeTone tone;
  final double height;
  final double? width;
  final double depth;
  final bool pressed;
  final EdgeInsets padding;
  final Widget child;
  const TabletBox({super.key, this.tone = ShapeTone.jade, this.height = 44, this.width, this.depth = 3, this.pressed = false,
      this.padding = const EdgeInsets.symmetric(horizontal: 14), required this.child});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _TabletPainter(tone, depth, pressed),
          child: Padding(
            padding: EdgeInsets.only(bottom: depth, top: pressed ? depth * .6 : 0) + padding,
            child: Center(widthFactor: 1, child: child),
          ),
        ),
      );
}

// ───────────────────────────── B · hanging plaque (info, chips, tags, rewards) ─────────────────────────────

/// End-cap width for a plaque of height [h] (5 / 6 / 8 px).
double plaqueCap(double h) => h < 22 ? 5 : (h < 34 ? 6 : 8);

class _PlaquePainter extends CustomPainter {
  final ShapeTone tone;
  final bool caps;
  const _PlaquePainter(this.tone, this.caps);

  @override
  void paint(Canvas canvas, Size size) {
    final f = _fill(tone);
    final cap = caps ? plaqueCap(size.height) : 0.0;
    final inset = caps ? 2.0 : 0.0; // the body is a little shorter than the caps
    final body = Rect.fromLTRB(cap - 2, inset, size.width - cap + 2, size.height - inset);
    final rr = RRect.fromRectAndRadius(body, const Radius.circular(3));
    canvas.drawRRect(rr.inflate(0), Paint()..color = K.rose);
    final rim = rr.deflate(1);
    canvas.drawRRect(rim, Paint()..shader = _rimGrad(f).createShader(rim.outerRect));
    final face = rim.deflate(1.5);
    canvas.drawRRect(face, Paint()..shader = _faceGrad(f).createShader(face.outerRect));
    canvas.drawRRect(face, Paint()..shader = _sheen.createShader(face.outerRect));
    if (!caps) return;
    // gold end caps (the Hub banner's rollers), full height
    final capGrad = tone == ShapeTone.red || tone == ShapeTone.jade
        ? const [Color(0xFF4A1A08), Color(0xFF8A4A1E), Color(0xFFB8783A), Color(0xFF5A2A10)]
        : const [K.gold4, K.gold2, K.goldEdge, K.gold3];
    for (final x in [0.0, size.width - cap]) {
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(x, 0, cap, size.height), const Radius.circular(2));
      canvas.drawRRect(r, Paint()..color = K.rose);
      final inner = r.deflate(1);
      canvas.drawRRect(inner, Paint()..shader = LinearGradient(colors: capGrad, stops: const [0, .45, .55, 1]).createShader(inner.outerRect));
    }
  }

  @override
  bool shouldRepaint(_PlaquePainter o) => o.tone != tone || o.caps != caps;
}

/// B · hanging plaque: info containers (icon + value), chips ("MO 5"), tags and reward lines. Icons go
/// before numbers instead of words (user rule: the Jade icon + "×500", not "500x Jade").
class PlaqueBox extends StatelessWidget {
  final ShapeTone tone;
  final double height;
  final double? width;
  final bool caps;
  final EdgeInsets padding;
  final Widget child;
  const PlaqueBox({super.key, this.tone = ShapeTone.rose, this.height = 26, this.width, this.caps = true,
      this.padding = const EdgeInsets.symmetric(horizontal: 8), required this.child});
  @override
  Widget build(BuildContext context) {
    final cap = caps ? plaqueCap(height) : 0.0;
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _PlaquePainter(tone, caps),
        child: Padding(
          padding: EdgeInsets.fromLTRB(cap + padding.left - 2, 0, cap + padding.right - 2, 0),
          child: Center(widthFactor: 1, child: child),
        ),
      ),
    );
  }
}

/// A plaque row of icon + text with the standard gap, e.g. a reward: `PlaqueRow(icon: jadeIcon, text: '×500')`.
class PlaqueRow extends StatelessWidget {
  final List<Widget> children;
  final double gap;
  const PlaqueRow({super.key, required this.children, this.gap = 5});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(width: gap), children[i]],
      ]);
}
