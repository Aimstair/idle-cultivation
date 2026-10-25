// The boards' gentle CSS motion (`_base.css` keyframes: pulse, bob, breathe, spin, rise, twinkle,
// plus the Hub's drift, wobble, sway, tapbob). `Looping` hands its builder the running time in
// seconds; the helpers below turn it into the keyframe values. Everything stops under Reduce Motion
// (MediaQuery.disableAnimations), like `@media (prefers-reduced-motion: reduce)`.

import 'dart:math' as math;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

bool reduceMotion(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Rebuilds [builder] every frame with the seconds since it appeared (0 forever under Reduce Motion).
/// The result sits behind a RepaintBoundary. For effects that only paint, prefer the ticker-driven
/// painters in ambient.dart (no rebuild per frame).
class Looping extends StatefulWidget {
  final Widget Function(BuildContext context, double t) builder;
  const Looping({super.key, required this.builder});
  @override
  State<Looping> createState() => _LoopingState();
}

class _LoopingState extends State<Looping> with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  double _t = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = reduceMotion(context);
    if (still) {
      _ticker?.dispose();
      _ticker = null;
      _t = 0;
    } else {
      _ticker ??= createTicker((e) => setState(() => _t = e.inMicroseconds / 1e6))..start();
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }

  // its own layer: a frame of this loop repaints only what it draws, not the whole screen around it
  @override
  Widget build(BuildContext context) => RepaintBoundary(child: widget.builder(context, _t));
}

/// Motion maths matching the CSS keyframes (ease-in-out halves approximated by a cosine).
abstract final class Kf {
  /// 0 -> 1 -> 0 over [period] (keyframes 0%, 50%, 100% with ease-in-out).
  static double wave(double t, double period, [double delay = 0]) => (1 - math.cos(2 * math.pi * ((t - delay) / period))) / 2;
  /// `pulse`: opacity .45 -> 1 -> .45.
  static double pulse(double t, [double period = 2.2, double delay = 0]) => .45 + .55 * wave(t, period, delay);
  /// `bob`: translateY 0 -> -[amp] -> 0.
  static double bob(double t, [double period = 2.4, double amp = 4]) => -amp * wave(t, period);
  /// `breathe`: opacity .55 -> 1, scale .96 -> 1.04.
  static ({double opacity, double scale}) breathe(double t, [double period = 4]) {
    final k = wave(t, period);
    return (opacity: .55 + .45 * k, scale: .96 + .08 * k);
  }

  /// `spin`: radians for a linear turn every [period] seconds.
  static double spin(double t, double period) => 2 * math.pi * ((t / period) % 1);
  /// Phase 0..1 of a looping animation with a delay (negative times wrap, like a started CSS loop).
  static double phase(double t, double period, [double delay = 0]) => (((t - delay) / period) % 1 + 1) % 1;
  static double easeOut(double x) => 1 - math.pow(1 - x.clamp(0.0, 1.0), 2).toDouble();
  /// `twinkle`: scale .4 -> 1.15, opacity .2 -> 1.
  static ({double opacity, double scale}) twinkle(double t, [double period = 1.9, double delay = 0]) {
    final k = wave(t, period, delay);
    return (opacity: .2 + .8 * k, scale: .4 + .75 * k);
  }

  /// `rise` (motes): 0% y0 scale .6 op 0 · 15% op 1 · 100% y -200 scale 1.1 op 0 (ease-out).
  static ({double dy, double scale, double opacity}) rise(double t, double period, double delay, [double dist = 200]) {
    final k = phase(t, period, delay);
    final e = easeOut(k);
    final op = k < .15 ? easeOut(k / .15) : 1 - easeOut((k - .15) / .85);
    return (dy: -dist * e, scale: .6 + .5 * e, opacity: op);
  }

  /// `drift` (petals, linear): translate(0,0) -> (-160, 260), rotate 0 -> 320deg; opacity 0 -> .95 (10%) -> 0.
  static ({Offset d, double angle, double opacity}) drift(double t, double period, double delay) {
    final k = phase(t, period, delay);
    final op = k < .1 ? .95 * k / .1 : .95 * (1 - (k - .1) / .9);
    return (d: Offset(-160 * k, 260 * k), angle: k * 320 * math.pi / 180, opacity: op);
  }

  /// `wobble`: still until 92%, then -9deg, 8deg, -4deg, 0 (4 s).
  static double wobble(double t, [double period = 4]) {
    final k = phase(t, period) * 100;
    double lerp(double a, double b, double x) => a + (b - a) * x;
    final deg = k < 92 ? 0.0 : k < 94 ? lerp(0, -9, (k - 92) / 2) : k < 96 ? lerp(-9, 8, (k - 94) / 2) : k < 98 ? lerp(8, -4, (k - 96) / 2) : lerp(-4, 0, (k - 98) / 2);
    return deg * math.pi / 180;
  }

  /// `sway`: rotate -7deg -> 7deg -> -7deg.
  static double sway(double t, [double period = 3.2, double deg = 7]) => (-deg + 2 * deg * wave(t, period)) * math.pi / 180;
}

/// A circle with a CSS `dashed` / `dotted` border (the halos, the active tile's ring).
class DashedCircle extends StatelessWidget {
  final double size, width;
  final Color color;
  final bool dotted;
  const DashedCircle({super.key, required this.size, required this.width, required this.color, this.dotted = false});
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _DashPainter(width, color, dotted));
}

class _DashPainter extends CustomPainter {
  final double width;
  final Color color;
  final bool dotted;
  _DashPainter(this.width, this.color, this.dotted);
  @override
  void paint(Canvas c, Size s) {
    final r = s.width / 2 - width / 2;
    final circ = 2 * math.pi * r;
    // Chrome: dashes ~2 x width long with equal gaps; dots = width with equal gaps
    final seg = dotted ? width * 2 : width * 5;
    final n = (circ / seg).round().clamp(4, 400);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = dotted ? StrokeCap.round : StrokeCap.butt;
    final rect = Rect.fromCircle(center: s.center(Offset.zero), radius: r);
    final on = dotted ? 0.001 : 2 * math.pi / n * .5;
    for (var i = 0; i < n; i++) {
      c.drawArc(rect, i * 2 * math.pi / n, on, false, p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter o) => o.color != color || o.width != width;
}

/// A soft radial glow (`radial-gradient(closest-side, c0, c1 s, transparent)`).
class RadialGlow extends StatelessWidget {
  final double width, height;
  final List<Color> colors;
  final List<double>? stops;
  final BorderRadius? radius;
  const RadialGlow({super.key, required this.width, required this.height, required this.colors, this.stops, this.radius});
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(width, height), painter: _GlowPainter(colors, stops));
}

class _GlowPainter extends CustomPainter {
  final List<Color> colors;
  final List<double>? stops;
  _GlowPainter(this.colors, this.stops);
  @override
  void paint(Canvas c, Size s) {
    // closest-side ellipse: scale a unit circle gradient to the box
    c.save();
    c.translate(s.width / 2, s.height / 2);
    c.scale(s.width / 2, s.height / 2);
    final p = Paint()..shader = RadialGradient(colors: colors, stops: stops).createShader(Rect.fromCircle(center: Offset.zero, radius: 1));
    c.drawCircle(Offset.zero, 1, p);
    c.restore();
  }

  @override
  bool shouldRepaint(_GlowPainter o) => o.colors != colors;
}
