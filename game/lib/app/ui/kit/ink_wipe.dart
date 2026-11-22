// The ink wipe between the play screens (play_view.dart): a wash of dark ink sweeps across with a
// brush-lobed leading edge, a paler wash running just ahead of it, a few splashes and a trail of gold
// qi dust; it covers the screen (the swap happens under it), a seal and one short line rest on the ink,
// then the ink passes on the same way and the new screen shows through. Retreat: left to right; back to
// battle: right to left. The boss entrance uses the same ink as a band across the stage.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'bleed.dart';
import 'seals.dart';
import 'text.dart';
import 'tokens.dart';

/// [progress] 0..1 covers, 1..2 leaves; [fromRight] mirrors it. [seal] and [line] rest on the ink while
/// it covers.
class InkWipe extends StatelessWidget {
  final double progress;
  final bool fromRight;
  final String? seal, line;
  const InkWipe({super.key, required this.progress, this.fromRight = false, this.seal, this.line});

  @override
  Widget build(BuildContext context) {
    // the seal shows while the ink is (nearly) over the whole screen
    final p = progress;
    final show = p < .8 ? 0.0 : p < 1 ? (p - .8) / .2 : p < 1.25 ? 1 - (p - 1) / .25 : 0.0;
    return IgnorePointer(child: Stack(clipBehavior: Clip.none, children: [
      // the ink covers the whole phone (bleed.dart)
      Positioned.fill(child: Bleed(child: CustomPaint(painter: InkWipePainter(p, fromRight: fromRight)))),
      if (seal != null && show > 0)
        Positioned.fill(child: Opacity(opacity: show.clamp(0.0, 1.0), child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Transform.scale(scale: 1.12 - .12 * show, child: Seal(seal!, size: 64, fontSize: 30, angle: -8)),
          if (line != null) ...[const SizedBox(height: 14), St(line!, size: 16, color: K.goldEdge)],
        ])))),
    ]));
  }
}

class InkWipePainter extends CustomPainter {
  final double p;
  final bool fromRight;
  /// Boss entrance: only a horizontal band of the canvas is inked ([band] in canvas coordinates), with
  /// cloudy top and bottom edges.
  final Rect? band;
  final double alpha;
  InkWipePainter(this.p, {this.fromRight = false, this.band, this.alpha = 1});

  static const _ink0 = Color(0xFF241219), _ink1 = Color(0xFF0E070B);
  static const _amp = 26.0, _feather = 70.0;

  /// The brush lobes of an edge at height [y] (three sines, so it never looks regular).
  static double _lobe(double y, double seed) =>
      _amp * (.55 * math.sin(y * .021 + seed) + .3 * math.sin(y * .057 + seed * 2.3) + .15 * math.sin(y * .13 + seed * 4.1));

  Path _edgePath(Size s, double x0, double seed, {required bool fillLeft, double shift = 0}) {
    final path = Path();
    final h = s.height;
    final outside = fillLeft ? -_feather - 40 : s.width + _feather + 40;
    path.moveTo(outside, -10);
    for (var y = -10.0; y <= h + 10; y += 8) {
      path.lineTo(x0 + shift + _lobe(y, seed), y);
    }
    path.lineTo(outside, h + 10);
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (p <= 0 || p >= 2) return;
    canvas.save();
    if (band != null) {
      canvas.clipPath(_bandClip(size, band!));
    }
    if (fromRight) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final w = size.width;
    final span = w + 2 * _feather;
    final fill = Paint()
      ..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_ink0, _ink1])
          .createShader(Offset.zero & size);
    final a = alpha.clamp(0.0, 1.0);
    if (p <= 1) {
      // covering: everything left of the leading edge
      final e = -_feather + Curves.easeInOut.transform(p) * span;
      // the paler wash running ahead
      canvas.drawPath(_edgePath(size, e, 1.7, fillLeft: true, shift: 30),
          Paint()..color = Color.fromRGBO(40, 22, 28, .45 * a));
      canvas.drawPath(_edgePath(size, e, 1.7, fillLeft: true, shift: 14),
          Paint()..color = Color.fromRGBO(32, 16, 22, .6 * a));
      canvas.saveLayer(Offset.zero & size, Paint()..color = Color.fromRGBO(0, 0, 0, a));
      final ink = _edgePath(size, e, .4, fillLeft: true);
      canvas.drawPath(ink, fill);
      _streaks(canvas, size, ink);
      canvas.restore();
      _splashes(canvas, size, e, a * (1 - p * .6));
      _dust(canvas, size, e, a);
    } else {
      // leaving: everything right of the trailing edge, a soft paler trail behind it
      final k = Curves.easeInOut.transform(p - 1);
      final e = -_feather + k * span;
      canvas.drawPath(_edgePath(size, e, 2.9, fillLeft: false, shift: -26), Paint()..color = Color.fromRGBO(40, 22, 28, .35 * a * (1 - k)));
      canvas.saveLayer(Offset.zero & size, Paint()..color = Color.fromRGBO(0, 0, 0, a));
      final ink = _edgePath(size, e, 2.9, fillLeft: false);
      canvas.drawPath(ink, fill);
      _streaks(canvas, size, ink);
      canvas.restore();
      _dust(canvas, size, e - 10, a * (1 - k), behind: true);
    }
    canvas.restore();
  }

  /// Dry-brush streaks: faint lighter horizontal strokes inside the ink, so it reads as a wash.
  void _streaks(Canvas c, Size s, Path ink) {
    // the wash's depth: a warmer, lighter pool in the middle of the ink
    c.drawPath(ink, Paint()
      ..shader = RadialGradient(center: const Alignment(0, -.1), radius: .75,
          colors: const [Color(0x4A5A2A36), Color(0x1A3A1A24), Color(0x00000000)], stops: const [0, .55, 1]).createShader(Offset.zero & s));
    // dry-brush hairs: thin strokes fading in and out along their length (no hard ends)
    final r = math.Random(11);
    final paint = Paint();
    for (var i = 0; i < 22; i++) {
      final y = r.nextDouble() * s.height;
      final h = 1 + r.nextDouble() * 2.6;
      final x0 = -40 + r.nextDouble() * s.width * .7, x1 = x0 + 140 + r.nextDouble() * 280;
      final a = .05 + r.nextDouble() * .08;
      paint.shader = LinearGradient(colors: [const Color(0x00A0645A), Color.fromRGBO(170, 110, 90, a), const Color(0x00A0645A)])
          .createShader(Rect.fromLTRB(x0, y, x1, y + h));
      c.save();
      c.clipPath(ink);
      c.drawRect(Rect.fromLTRB(x0, y, x1, y + h), paint);
      c.restore();
    }
  }

  /// Ink splashes flung just ahead of the leading edge.
  void _splashes(Canvas c, Size s, double e, double a) {
    final r = math.Random(5);
    final paint = Paint();
    for (var i = 0; i < 9; i++) {
      final y = r.nextDouble() * s.height;
      final d = 14 + r.nextDouble() * 40;
      final rad = 1 + r.nextDouble() * 2.6;
      paint.color = Color.fromRGBO(16, 8, 12, (.75 * a).clamp(0.0, 1.0));
      c.drawCircle(Offset(e + _lobe(y, .4) + d, y), rad, paint);
    }
  }

  /// A trail of gold qi dust along the edge (ahead of it while covering, behind it while leaving).
  void _dust(Canvas c, Size s, double e, double a, {bool behind = false}) {
    if (a <= 0) return;
    final r = math.Random(23);
    final paint = Paint();
    for (var i = 0; i < 26; i++) {
      final y = r.nextDouble() * s.height;
      final d = (behind ? -1 : 1) * (4 + r.nextDouble() * 26);
      final rad = .8 + r.nextDouble() * 1.8;
      paint.color = Color.fromRGBO(255, 214, 120, (a * (.35 + r.nextDouble() * .45)).clamp(0.0, 1.0));
      c.drawCircle(Offset(e + _lobe(y, .4) + d, y), rad, paint);
    }
  }

  /// The boss band: a horizontal strip with cloudy (lobed) top and bottom edges.
  static Path _bandClip(Size s, Rect b) {
    final path = Path()..moveTo(-10, b.top + _cloud(-10, 0));
    for (var x = -10.0; x <= s.width + 10; x += 6) {
      path.lineTo(x, b.top + _cloud(x, 0));
    }
    for (var x = s.width + 10; x >= -10; x -= 6) {
      path.lineTo(x, b.bottom + _cloud(x, 2.2));
    }
    path.close();
    return path;
  }

  /// Cloud lobes: rounded bumps, larger at the screen's sides.
  static double _cloud(double x, double seed) {
    final bump = (math.sin(x * .045 + seed)).abs();
    return (seed == 0 ? 1 : -1) * (14 * bump + 8 * math.sin(x * .013 + seed));
  }

  @override
  bool shouldRepaint(InkWipePainter o) => o.p != p || o.fromRight != fromRight || o.band != band || o.alpha != alpha;
}
