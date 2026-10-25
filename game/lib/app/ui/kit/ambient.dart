// Calm ambient life on top of the boards' design (the user, on a phone: "everything is static, make it
// more lively"). Nothing here moves layout: the Cultivation Grounds breathe (a slow Ken Burns), soft
// light rays shimmer and a particle preset per ground drifts by; slots glint, bars catch a sheen,
// numbers count, seals charge. Periods 4-30 s, small amplitudes, low opacity, eased, no flashing.
//
// Cost on a mid-range phone: each effect owns one ticker that only writes a ValueNotifier, and the
// painters listen to it (`CustomPaint(repaint:)`), so a frame repaints a few small layers behind
// RepaintBoundaries and rebuilds nothing. Paints and particle tables are made once. Under Reduce Motion
// (MediaQuery.disableAnimations) there is no ticker and every effect settles: the ground image is
// drawn exactly as on the board, transient sheens and particles are not drawn.

import 'dart:math' as math;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'motion.dart';

// ============================================================================ the clock

/// A State whose ticker writes the seconds since it started into [clock] (painters repaint from it).
/// No ticker under Reduce Motion ([still]); [clockRuns] lets a subclass park it while idle.
abstract class AmbientState<T extends StatefulWidget> extends State<T> with SingleTickerProviderStateMixin<T> {
  final clock = ValueNotifier<double>(0);
  Ticker? _ticker;
  bool still = false;

  /// Override to stop the ticker while there is nothing to animate (it restarts via [syncClock]).
  bool get clockRuns => true;

  /// Called every frame with the running time; the default writes it to [clock].
  void onClock(double t) => clock.value = t;

  void syncClock() {
    if (still || !clockRuns) {
      _ticker?.stop();
      return;
    }
    _ticker ??= createTicker((e) => onClock(e.inMicroseconds / 1e6));
    if (!_ticker!.isActive) _ticker!.start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    still = reduceMotion(context);
    syncClock();
  }

  @override
  void dispose() {
    _ticker?.dispose();
    clock.dispose();
    super.dispose();
  }
}

/// Deterministic 0..1 noise for particle tables (same field every run, no Random).
double _hash(int i, int salt) {
  final x = math.sin(i * 12.9898 + salt * 78.233) * 43758.5453;
  return x - x.floorToDouble();
}

double _wave(double t, double period, [double delay = 0]) => Kf.wave(t, period, delay);

/// Smooth 0 -> 1 -> 0 envelope over a particle's life k (fade in the first [a], out the last [b]).
double _env(double k, [double a = .15, double b = .25]) => k < a ? Kf.easeOut(k / a) : k > 1 - b ? 1 - (k - (1 - b)) / b : 1.0;

// ============================================================================ Cultivation Grounds

enum _Fx { dust, leaves, fireflies, steam, wisps, sparks, spores, snow }

/// Per-ground look: the particle kind, its colour, how many, and the light-ray tint (null = no rays).
class _Preset {
  final _Fx fx;
  final int count;
  final Color color;
  final Color? rays;
  const _Preset(this.fx, this.count, this.color, this.rays);
}

const _warm = Color(0xFFFFE9B8);
const _dust = _Preset(_Fx.dust, 14, Color(0xFFFFF1C8), _warm);
const _presets = <String, _Preset>{
  'humble_hut': _dust,
  'village_courtyard': _dust,
  'pass_fort_drill_yard': _dust,
  'bamboo_hermitage': _Preset(_Fx.leaves, 11, Color(0xFF8CC872), Color(0xFFF2FFD6)),
  'moonlit_lake_pavilion': _Preset(_Fx.fireflies, 14, Color(0xFFF4F0A0), null),
  'ember_hot_springs': _Preset(_Fx.steam, 10, Color(0xFFFFF4EC), Color(0xFFFFC890)),
  'ruined_meditation_hall': _Preset(_Fx.wisps, 10, Color(0xFFC6A8FF), Color(0xFFFFF0D0)),
  'thunderstruck_summit': _Preset(_Fx.sparks, 18, Color(0xFFE8DEFF), Color(0xFFD8C8FF)),
  'venom_steeped_pools': _Preset(_Fx.spores, 16, Color(0xFFBEFF84), Color(0xFFC8FFB0)),
  'glacial_cave_of_stillness': _Preset(_Fx.snow, 22, Color(0xFFFFFFFF), Color(0xFFD8F0FF)),
};

/// The active Cultivation Ground, alive: wrap the ground's KitImage (`child`, filling the 390 x 844
/// screen). (a) a ~30 s Ken Burns breathe (scale 1 -> 1.025, a few px of pan, never past the edge),
/// (b) soft light rays (opacity <= .08 x [rays]), (c) the ground's particle preset. Reduce Motion
/// draws just the child, as on the board.
class GroundAmbience extends StatefulWidget {
  final String groundId;
  final Widget child;
  /// Ray strength (1 = the hub's <= .08; F70's small vignette uses a little more).
  final double rays;
  const GroundAmbience(this.groundId, {super.key, required this.child, this.rays = 1});
  @override
  State<GroundAmbience> createState() => _GroundAmbienceState();
}

class _GroundAmbienceState extends AmbientState<GroundAmbience> {
  // kept across the screen's frequent rebuilds (its particle table and ray shader are made once)
  _GroundPainter? _painter;

  @override
  Widget build(BuildContext context) {
    final image = RepaintBoundary(child: widget.child);
    if (still) return image;
    final preset = _presets[widget.groundId] ?? _dust;
    final painter = _painter = (_painter != null && _painter!.p == preset && _painter!.rayGain == widget.rays)
        ? _painter!
        : _GroundPainter(preset, clock, widget.rays);
    return ClipRect(
      child: Stack(fit: StackFit.expand, children: [
        // (a) Ken Burns: k = 0..1 over 30 s; the pan direction turns once every 70 s and is bounded by
        // the scale's spare margin, so no edge ever shows
        RepaintBoundary(child: ValueListenableBuilder<double>(
          valueListenable: clock,
          child: image,
          builder: (c, t, child) {
            final k = _wave(t, 30);
            final a = 2 * math.pi * t / 70;
            return Transform.translate(
              offset: Offset(3.5 * k * math.cos(a), 6 * k * math.sin(a)),
              child: Transform.scale(scale: 1 + .025 * k, child: child),
            );
          },
        )),
        // (b) + (c) one painter for the rays and the particles
        IgnorePointer(child: RepaintBoundary(child: CustomPaint(painter: painter))),
      ]),
    );
  }
}

/// One particle's fixed numbers (base position and four 0..1 seeds).
typedef _P = ({double x, double y, double a, double b, double c, double d});

class _GroundPainter extends CustomPainter {
  final _Preset p;
  final ValueNotifier<double> clock;
  final double rayGain;
  final List<_P> parts;
  final Paint _fill = Paint();
  final Paint _soft = Paint();
  final Paint _ray = Paint();
  Path? _rayPath;
  Size? _raySize;

  _GroundPainter(this.p, this.clock, this.rayGain)
      : parts = _table(p),
        super(repaint: clock) {
    _soft.maskFilter = MaskFilter.blur(BlurStyle.normal, switch (p.fx) { _Fx.steam => 9, _Fx.wisps => 4, _ => 3 });
  }

  /// Where each kind lives on the 390 x 844 screen (from the ground art: pools, water, floor).
  static List<_P> _table(_Preset p) {
    final salt = p.fx.index * 7 + 3;
    // steam leaves the hot-spring pools; spores the venom pools
    const steamSrc = <Offset>[Offset(70, 520), Offset(150, 560), Offset(40, 640), Offset(310, 650), Offset(200, 700),
        Offset(110, 740), Offset(340, 560), Offset(250, 600), Offset(20, 470), Offset(370, 720)];
    return [
      for (var i = 0; i < p.count; i++)
        () {
          final a = _hash(i, salt), b = _hash(i, salt + 1), c = _hash(i, salt + 2), d = _hash(i, salt + 3);
          final (x, y) = switch (p.fx) {
            _Fx.dust => (20 + 350 * a, 150 + 430 * b),
            _Fx.leaves => (60 + 380 * a, -30.0),
            _Fx.fireflies => (16 + 358 * a, 200 + 560 * b),
            _Fx.steam => (steamSrc[i % steamSrc.length].dx, steamSrc[i % steamSrc.length].dy),
            _Fx.wisps => (40 + 310 * a, 300 + 380 * b),
            _Fx.sparks => (30 + 330 * a, 560 + 220 * b),
            _Fx.spores => (40 + 310 * a, 640 + 140 * b),
            _Fx.snow => (10 + 390 * a, -20.0),
          };
          return (x: x, y: y, a: a, b: b, c: c, d: d);
        }(),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    if (p.rays != null) _paintRays(canvas, size, t);
    final base = p.color;
    for (var i = 0; i < parts.length; i++) {
      final q = parts[i];
      switch (p.fx) {
        case _Fx.dust:
          // slow drift right and up through the light, a lazy bob, fading in and out over 18-28 s
          final per = 18 + 10 * q.a, k = Kf.phase(t, per, q.d * per);
          final x = q.x + 34 * k + 6 * math.sin(2 * math.pi * (t / (7 + 4 * q.b) + q.c));
          final y = q.y - 46 * k + 4 * math.sin(2 * math.pi * (t / (9 + 3 * q.c) + q.a));
          final op = .55 * math.sin(math.pi * k) * (.55 + .45 * q.b);
          _soft.color = base.withValues(alpha: op * .45);
          canvas.drawCircle(Offset(x, y), 3.5, _soft);
          _fill.color = const Color(0xFFFFFBEE).withValues(alpha: op);
          canvas.drawCircle(Offset(x, y), .9 + 1.1 * q.c, _fill);
        case _Fx.leaves:
          // bamboo leaves falling and swaying down the screen (13-20 s), turning gently
          final per = 13 + 7 * q.a, k = Kf.phase(t, per, q.d * per);
          final sw = math.sin(2 * math.pi * (t / (4 + 2 * q.b) + q.c));
          final x = q.x - 90 * k + 22 * sw, y = q.y + 820 * k;
          final op = .62 * _env(k, .08, .2);
          _fill.color = Color.lerp(base, const Color(0xFFC8E08A), q.b)!.withValues(alpha: op);
          canvas.save();
          canvas.translate(x, y);
          canvas.rotate(.5 + .55 * sw + q.c);
          canvas.drawOval(_leaf, _fill);
          canvas.restore();
        case _Fx.fireflies:
          // wandering over the water, glowing up and down slowly (3.5-6.5 s); never a blink
          final x = q.x + 22 * math.sin(2 * math.pi * t / (9 + 5 * q.a) + 6 * q.c) + 9 * math.sin(2 * math.pi * t / (4 + 3 * q.b));
          final y = q.y + 14 * math.sin(2 * math.pi * t / (7 + 4 * q.b) + 6 * q.d);
          final glow = .2 + .8 * _wave(t, 3.5 + 3 * q.a, 6 * q.c);
          final o = Offset(x, y);
          _soft.color = base.withValues(alpha: .42 * glow);
          canvas.drawCircle(o, 6.5, _soft);
          _fill.color = const Color(0xFFFFFDE0).withValues(alpha: .9 * glow);
          canvas.drawCircle(o, 1.8, _fill);
          // water glints under the moon: a few short streaks breathing on the reflection
          if (i < 6) {
            final gx = 214 + 34 * (q.a - .5), gy = 300 + 40.0 * i;
            _fill.color = const Color(0xFFFFF6D8).withValues(alpha: .16 * _wave(t, 5 + 2 * q.b, 4 * q.c));
            canvas.drawRRect(RRect.fromLTRBR(gx - 10 - 8 * q.d, gy, gx + 10 + 8 * q.d, gy + 1.6, const Radius.circular(1)), _fill);
          }
        case _Fx.steam:
          // soft wisps rising from the pools and widening (7-12 s)
          final per = 7 + 5 * q.a, k = Kf.phase(t, per, q.d * per);
          final e = Kf.easeOut(k);
          final x = q.x + 12 * math.sin(2 * math.pi * (k * .9 + q.c)) + 10 * k, y = q.y - 150 * e;
          _soft.color = base.withValues(alpha: .17 * math.sin(math.pi * k));
          canvas.drawCircle(Offset(x, y), 12 + 18 * k, _soft);
        case _Fx.wisps:
          // faint violet spirit wisps drifting on slow loops
          final x = q.x + 26 * math.sin(2 * math.pi * t / (14 + 8 * q.a) + 6 * q.c);
          final y = q.y + 18 * math.sin(2 * math.pi * t / (11 + 6 * q.b) + 6 * q.d) - 10 * _wave(t, 9 + 4 * q.c);
          _soft.color = base.withValues(alpha: .1 + .2 * _wave(t, 6 + 3 * q.b, 5 * q.a));
          canvas.drawCircle(Offset(x, y), 4 + 3 * q.c, _soft);
        case _Fx.sparks:
          // tiny static-charged motes drifting up and fading (no flashes)
          final per = 9 + 6 * q.a, k = Kf.phase(t, per, q.d * per);
          final x = q.x + 12 * math.sin(2 * math.pi * (t / (5 + 3 * q.b) + q.c)), y = q.y - 130 * k;
          _soft.color = const Color(0xFF9C86F0).withValues(alpha: .25 * math.sin(math.pi * k));
          canvas.drawCircle(Offset(x, y), 3.2, _soft);
          _fill.color = base.withValues(alpha: .7 * math.sin(math.pi * k));
          canvas.drawCircle(Offset(x, y), .9 + .5 * q.c, _fill);
        case _Fx.spores:
          // glowing spores rising from the pools (12-20 s)
          final per = 12 + 8 * q.a, k = Kf.phase(t, per, q.d * per);
          final x = q.x + 10 * math.sin(2 * math.pi * (t / (6 + 3 * q.b) + q.c)), y = q.y - 270 * k;
          final op = math.sin(math.pi * k);
          _soft.color = base.withValues(alpha: .22 * op);
          canvas.drawCircle(Offset(x, y), 4.5, _soft);
          _fill.color = base.withValues(alpha: .6 * op);
          canvas.drawCircle(Offset(x, y), 1.2 + q.c, _fill);
        case _Fx.snow:
          // slow snowfall with a sideways sway (14-24 s top to bottom)
          final per = 14 + 10 * q.a, k = Kf.phase(t, per, q.d * per);
          final x = q.x - 24 * k + 16 * math.sin(2 * math.pi * (t / (5 + 4 * q.b) + q.c)), y = q.y + 880 * k;
          _fill.color = base.withValues(alpha: (.35 + .4 * q.b) * _env(k, .06, .12));
          canvas.drawCircle(Offset(x, y), .9 + 1.3 * q.c, _fill);
      }
    }
  }

  static const _leaf = Rect.fromLTWH(-5, -1.4, 10, 2.8);

  /// Three soft rays from above the top edge, each breathing (.03-.08) and leaning +-1 deg.
  void _paintRays(Canvas canvas, Size size, double t) {
    if (_rayPath == null || _raySize != size) {
      _raySize = size;
      // one ray shape (a long thin wedge) reused for all three; the shader fades it down the screen
      _rayPath = Path()
        ..moveTo(-10, 0)
        ..lineTo(10, 0)
        ..lineTo(46, size.height * .82)
        ..lineTo(-46, size.height * .82)
        ..close();
      _ray.shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [p.rays!, p.rays!.withValues(alpha: .45), p.rays!.withValues(alpha: 0)], stops: const [0, .45, 1])
          .createShader(Rect.fromLTWH(-46, 0, 92, size.height * .82));
    }
    const xs = <double>[.24, .52, .8], tilt = <double>[.32, .24, .16];
    for (var i = 0; i < 3; i++) {
      final a = (.03 + .05 * _wave(t, 9 + 2.5 * i, i * 3.0)) * rayGain;
      _ray.color = Color.fromRGBO(255, 255, 255, a.clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(size.width * xs[i], -size.height * .06);
      canvas.rotate(tilt[i] + .018 * math.sin(2 * math.pi * t / (21 + 4 * i)));
      canvas.drawPath(_rayPath!, _ray);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_GroundPainter o) => o.p != p || o.clock != clock || o.rayGain != rayGain;
}

// ============================================================================ static-screen motes

/// A faint drifting mote layer for the static screens (behind their content): [count] warm motes,
/// opacity <= .25, 16-26 s drifts. Nothing under Reduce Motion.
class AmbientMotes extends StatefulWidget {
  final int count;
  final Color color;
  const AmbientMotes({super.key, this.count = 10, this.color = const Color(0xFFFFE7B0)});
  @override
  State<AmbientMotes> createState() => _AmbientMotesState();
}

class _AmbientMotesState extends AmbientState<AmbientMotes> {
  @override
  Widget build(BuildContext context) => still
      ? const SizedBox.expand()
      : IgnorePointer(child: RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: _MotesPainter(widget.count, widget.color, clock))));
}

class _MotesPainter extends CustomPainter {
  final int count;
  final Color color;
  final ValueNotifier<double> clock;
  final Paint _glow = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
  final Paint _dot = Paint();
  _MotesPainter(this.count, this.color, this.clock) : super(repaint: clock);

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    for (var i = 0; i < count; i++) {
      final a = _hash(i, 41), b = _hash(i, 42), c = _hash(i, 43), d = _hash(i, 44);
      final per = 16 + 10 * a, k = Kf.phase(t, per, d * per);
      final x = size.width * (.06 + .88 * b) + 14 * math.sin(2 * math.pi * (t / (8 + 5 * c) + a));
      final y = size.height * (.22 + .64 * c) - 90 * k;
      final op = .25 * math.sin(math.pi * k);
      final o = Offset(x, y);
      _glow.color = color.withValues(alpha: op * .6);
      canvas.drawCircle(o, 3.5, _glow);
      _dot.color = color.withValues(alpha: op);
      canvas.drawCircle(o, 1.1 + .8 * c, _dot);
    }
  }

  @override
  bool shouldRepaint(_MotesPainter o) => o.count != count || o.color != color || o.clock != clock;
}

// ============================================================================ bars

/// A soft sheen sweeping along a bar's fill every [period] s (1.3 s pass, white at <= .22), and, when
/// [full], a slow brighten breathing over the fill (4 s). Place it over the fill, inside its clip.
/// [boost]: the pool is refilling at the x4 refill boost (2026-10-25, 03-Economy): a brighter, faster
/// sheen (a .9 s pass every 1.6 s, white at <= .5) and a light wash join in, and ease out over ~.6 s
/// once the pool is full. The ticker only repaints during a pass (or while full / boosted). Under
/// Reduce Motion nothing moves: a boosted fill is just drawn a little brighter.
class BarSheen extends StatefulWidget {
  final bool vertical, full, boost;
  final double period;
  const BarSheen({super.key, this.vertical = false, this.full = false, this.boost = false, this.period = 6});
  @override
  State<BarSheen> createState() => _BarSheenState();
}

/// The eased 0..1 strength of the boost look, shared by a sheen's state and its painter.
class _BoostLevel {
  double v;
  _BoostLevel(this.v);
}

class _BarSheenState extends AmbientState<BarSheen> {
  // each bar starts its cycle at its own offset so a screen of bars never sweeps in step
  late final double _offset = _hash(identityHashCode(this) % 997, 5) * widget.period;
  bool _was = false;
  // starts at its target, so a screen opened mid-refill shows the boost at once (no fade-in)
  late final _BoostLevel _boost = _BoostLevel(widget.boost ? 1 : 0);
  double? _last;

  @override
  void onClock(double t) {
    final dt = _last == null ? 0.0 : (t - _last!).clamp(0.0, .1);
    _last = t;
    final target = widget.boost ? 1.0 : 0.0;
    _boost.v += (target - _boost.v) * (1 - math.exp(-dt / .2)); // eases in/out in ~.6 s
    if ((_boost.v - target).abs() < .002) _boost.v = target;
    final now = Kf.phase(t + _offset, widget.period) * widget.period < _BarSheenPainter.pass;
    if (now || _was || widget.full || _boost.v > 0) clock.value = t + _offset;
    _was = now;
  }

  @override
  Widget build(BuildContext context) => still
      ? (widget.boost
          ? const IgnorePointer(child: ColoredBox(color: Color(0x14FFFFF0), child: SizedBox.expand()))
          : const SizedBox.expand())
      : IgnorePointer(child: RepaintBoundary(child: CustomPaint(size: Size.infinite,
          painter: _BarSheenPainter(clock, widget.vertical, widget.full, widget.period, _boost))));
}

class _BarSheenPainter extends CustomPainter {
  static const pass = 1.3;
  // the boosted sweep: faster and brighter than the idle one
  static const fastPeriod = 1.6, fastPass = .9;
  final ValueNotifier<double> clock;
  final bool vertical, full;
  final double period;
  final _BoostLevel boost;
  final Paint _band = Paint();
  final Paint _fast = Paint();
  final Paint _wash = Paint();
  Size? _for;
  _BarSheenPainter(this.clock, this.vertical, this.full, this.period, this.boost) : super(repaint: clock);

  double get _w => 26;
  double get _fw => 34;

  /// One band at progress [k] (0..1): bottom -> top along a pool pillar, left -> right along a bar.
  void _sweep(Canvas canvas, Size size, Paint p, double k, double w) {
    canvas.save();
    if (vertical) {
      canvas.translate(0, size.height - k * (size.height + w));
      canvas.drawRect(Rect.fromLTWH(0, 0, size.width, w), p);
    } else {
      canvas.translate(-w + k * (size.width + w), 0);
      canvas.drawRect(Rect.fromLTWH(0, 0, w, size.height), p);
    }
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = clock.value;
    if (_for != size) {
      _for = size;
      // the band's gradient across its own width, built once per size; moved with a translate
      _band.shader = LinearGradient(
        begin: vertical ? Alignment.bottomCenter : Alignment.centerLeft,
        end: vertical ? Alignment.topCenter : Alignment.centerRight,
        colors: const [Color(0x00FFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)],
      ).createShader(vertical ? Rect.fromLTWH(0, 0, size.width, _w) : Rect.fromLTWH(0, 0, _w, size.height));
      _fast.shader = LinearGradient(
        begin: vertical ? Alignment.bottomCenter : Alignment.centerLeft,
        end: vertical ? Alignment.topCenter : Alignment.centerRight,
        colors: const [Color(0x00FFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)],
      ).createShader(vertical ? Rect.fromLTWH(0, 0, size.width, _fw) : Rect.fromLTWH(0, 0, _fw, size.height));
    }
    // keep the bands on the fill: a band entering or leaving would otherwise tint the empty well above it
    canvas.clipRect(Offset.zero & size);
    final b = boost.v;
    var wash = full ? .1 * Kf.wave(t, 4) : 0.0;
    if (b > 0) wash = math.max(wash, b * (.07 + .04 * Kf.wave(t, fastPeriod))); // refilling: the fill runs brighter
    if (wash > 0) {
      _wash.color = Color.fromRGBO(255, 255, 240, wash);
      canvas.drawRect(Offset.zero & size, _wash);
    }
    if (b > 0) {
      final fs = Kf.phase(t, fastPeriod) * fastPeriod;
      if (fs < fastPass) {
        _fast.color = Color.fromRGBO(255, 255, 255, .5 * b);
        _sweep(canvas, size, _fast, Curves.easeInOut.transform(fs / fastPass), _fw);
      }
    }
    final s = Kf.phase(t, period) * period;
    if (s >= pass) return;
    _band.color = Color.fromRGBO(255, 255, 255, .22 * (1 - .5 * b)); // the idle sweep steps back while boosted
    _sweep(canvas, size, _band, Curves.easeInOut.transform(s / pass), _w);
  }

  @override
  bool shouldRepaint(_BarSheenPainter o) =>
      o.clock != clock || o.vertical != vertical || o.full != full || o.period != period || o.boost != boost;
}

/// The soft glow around a nearly full bar (>= 95 %), breathing over 4 s. Sized to the bar's box plus
/// [spread]; place it behind the bar.
class FullGlow extends StatefulWidget {
  final Color color;
  final double radius;
  const FullGlow({super.key, required this.color, this.radius = 7});
  @override
  State<FullGlow> createState() => _FullGlowState();
}

class _FullGlowState extends AmbientState<FullGlow> {
  @override
  Widget build(BuildContext context) => IgnorePointer(child: RepaintBoundary(child: CustomPaint(size: Size.infinite,
      painter: _FullGlowPainter(clock, widget.color, widget.radius, still))));
}

class _FullGlowPainter extends CustomPainter {
  final ValueNotifier<double> clock;
  final Color color;
  final double radius;
  final bool still;
  final Paint _p = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
  _FullGlowPainter(this.clock, this.color, this.radius, this.still) : super(repaint: clock);
  @override
  void paint(Canvas canvas, Size size) {
    // a settled .3 under Reduce Motion, else .15-.45
    final a = still ? .3 : .15 + .3 * Kf.wave(clock.value, 4);
    _p.color = color.withValues(alpha: a);
    canvas.drawRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(3), Radius.circular(radius)), _p);
  }

  @override
  bool shouldRepaint(_FullGlowPainter o) => o.color != color || o.radius != radius || o.still != still || o.clock != clock;
}

// ============================================================================ slots

/// A slow diagonal glint across an item slot (Spirit tier and up, NEW items): a .9 s pass every
/// [period] s at white <= .3, clipped to the frame's rounded box. Nothing under Reduce Motion.
class SlotGlint extends StatefulWidget {
  final double radius, period;
  /// Seeds the slot's offset in the cycle so a grid of slots never glints in step.
  final int seed;
  const SlotGlint({super.key, this.radius = 10, this.period = 6.5, this.seed = 0});
  @override
  State<SlotGlint> createState() => _SlotGlintState();
}

class _SlotGlintState extends AmbientState<SlotGlint> {
  late final double _offset = _hash(widget.seed, 9) * widget.period;
  bool _was = false;

  @override
  void onClock(double t) {
    final now = Kf.phase(t + _offset, widget.period) * widget.period < _GlintPainter.pass;
    if (now || _was) clock.value = t + _offset;
    _was = now;
  }

  @override
  Widget build(BuildContext context) => still
      ? const SizedBox.expand()
      : IgnorePointer(child: RepaintBoundary(child: ClipRRect(borderRadius: BorderRadius.circular(widget.radius),
          child: CustomPaint(size: Size.infinite, painter: _GlintPainter(clock, widget.period)))));
}

class _GlintPainter extends CustomPainter {
  static const pass = .9;
  final ValueNotifier<double> clock;
  final double period;
  final Paint _p = Paint();
  Size? _for;
  _GlintPainter(this.clock, this.period) : super(repaint: clock);

  @override
  void paint(Canvas canvas, Size size) {
    final s = Kf.phase(clock.value, period) * period;
    if (s >= pass || size.isEmpty) return;
    final w = size.width * .32;
    if (_for != size) {
      _for = size;
      _p.shader = const LinearGradient(colors: [Color(0x00FFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)])
          .createShader(Rect.fromLTWH(0, 0, w, size.height * 2));
    }
    final k = Curves.easeInOut.transform(s / pass);
    // fade the band in and out at the ends of its pass
    _p.color = Color.fromRGBO(255, 255, 255, .3 * math.sin(math.pi * k));
    canvas.save();
    canvas.translate(-w * 1.6 + k * (size.width + w * 2.6), -size.height * .5);
    canvas.skew(-.45, 0);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, size.height * 2), _p);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlintPainter o) => o.clock != clock || o.period != period;
}

// ============================================================================ modals

/// The breakthrough gate's charge behind a realm seal: a warm glow breathing (3.2 s) and one ring
/// rippling outward every 2.6 s. [size] is the glow box, centred on the seal. A soft still glow
/// under Reduce Motion.
class SealCharge extends StatefulWidget {
  final double size;
  final Color glow, ring;
  const SealCharge({super.key, this.size = 120, this.glow = const Color(0xFFFFD87A), this.ring = const Color(0xFFB8862E)});
  @override
  State<SealCharge> createState() => _SealChargeState();
}

class _SealChargeState extends AmbientState<SealCharge> {
  @override
  Widget build(BuildContext context) => IgnorePointer(child: RepaintBoundary(child: CustomPaint(size: Size.square(widget.size),
      painter: _SealChargePainter(clock, widget.glow, widget.ring, still))));
}

class _SealChargePainter extends CustomPainter {
  final ValueNotifier<double> clock;
  final Color glow, ring;
  final bool still;
  final Paint _g = Paint();
  final Paint _r = Paint()..style = PaintingStyle.stroke;
  Size? _for;
  _SealChargePainter(this.clock, this.glow, this.ring, this.still) : super(repaint: clock);

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value, c = size.center(Offset.zero), r = size.width / 2;
    if (_for != size) {
      _for = size;
      _g.shader = RadialGradient(colors: [glow.withValues(alpha: .75), glow.withValues(alpha: .28), glow.withValues(alpha: 0)], stops: const [0, .5, 1])
          .createShader(Rect.fromCircle(center: c, radius: r));
    }
    final k = still ? .5 : _wave(t, 3.2);
    _g.color = Color.fromRGBO(255, 255, 255, .45 + .45 * k);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(.9 + .12 * k);
    canvas.translate(-c.dx, -c.dy);
    canvas.drawCircle(c, r, _g);
    canvas.restore();
    if (still) return;
    // two rings offset by half a cycle so the charge reads as continuous, each easing out and fading
    for (var i = 0; i < 2; i++) {
      final p = Kf.phase(t, 2.6, i * 1.3), e = Kf.easeOut(p);
      _r
        ..color = ring.withValues(alpha: .42 * (1 - p))
        ..strokeWidth = 2.2 - 1.2 * p;
      canvas.drawCircle(c, r * (.42 + .55 * e), _r);
    }
  }

  @override
  bool shouldRepaint(_SealChargePainter o) => o.glow != glow || o.ring != ring || o.still != still || o.clock != clock;
}

/// A one-time soft reveal: [child] fades in and settles from scale [from] to 1 (1.1 s, ease-out cubic,
/// after [delay]). Shown at rest under Reduce Motion.
class RevealIn extends StatefulWidget {
  final Widget child;
  final double from;
  final Duration delay;
  /// The point the scale settles towards (the visible centre when the child is cropped).
  final Alignment alignment;
  const RevealIn({super.key, required this.child, this.from = 1.08, this.delay = const Duration(milliseconds: 150),
      this.alignment = Alignment.center});
  @override
  State<RevealIn> createState() => _RevealInState();
}

class _RevealInState extends State<RevealIn> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotion(context)) {
      _c.value = 1;
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (c, child) {
          final k = Curves.easeOutCubic.transform(_c.value);
          return Opacity(opacity: k, child: Transform.scale(scale: widget.from + (1 - widget.from) * k, alignment: widget.alignment, child: child));
        },
      );
}

// ============================================================================ numbers

/// A HUD number that counts to its new [value] (400 ms, ease-out cubic) instead of jumping; [build]
/// draws the formatted text. Jumps under Reduce Motion.
class CountUp extends StatefulWidget {
  final double value;
  final String Function(double v) format;
  final Widget Function(String text) build;
  const CountUp(this.value, {super.key, required this.format, required this.build});
  @override
  State<CountUp> createState() => _CountUpState();
}

class _CountUpState extends State<CountUp> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
  late double _from = widget.value, _to = widget.value;

  double get _shown => _from + (_to - _from) * Curves.easeOutCubic.transform(_c.value);

  @override
  void didUpdateWidget(CountUp old) {
    super.didUpdateWidget(old);
    if (widget.value == _to) return;
    if (reduceMotion(context) || !widget.value.isFinite) {
      _from = _to = widget.value;
      _c.value = 1;
      return;
    }
    _from = _c.isAnimating ? _shown : _to;
    _to = widget.value;
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: _c, builder: (c, _) => widget.build(widget.format(_c.isAnimating ? _shown : _to)));
}

// ============================================================================ the hero's tap

/// One soft qi ring per tap expanding from the dantian (600 ms, ease-out, low alpha) plus a faint
/// fill glow. [rings] are the start times (seconds on [now]'s clock), at most three.
class QiRipplePainter extends CustomPainter {
  static const life = .6;
  final List<double> rings;
  final double now;
  final Offset center;
  final Color color;
  final Paint _s = Paint()..style = PaintingStyle.stroke;
  final Paint _f = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
  QiRipplePainter(this.rings, this.now, this.center, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    for (final r0 in rings) {
      final k = ((now - r0) / life).clamp(0.0, 1.0);
      if (k >= 1) continue;
      final e = Kf.easeOut(k);
      _f.color = color.withValues(alpha: .22 * (1 - k));
      canvas.drawCircle(center, 10 + 26 * e, _f);
      _s
        ..color = color.withValues(alpha: .5 * (1 - k) * (1 - k))
        ..strokeWidth = 2.6 - 1.6 * k;
      canvas.drawCircle(center, 12 + 62 * e, _s);
    }
  }

  @override
  bool shouldRepaint(QiRipplePainter o) => true; // only built while a ring is alive
}
