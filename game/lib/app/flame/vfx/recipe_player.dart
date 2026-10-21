// Plays the combat-art VFX recipes (art/vfx/recipes/<art>.json, VFX-BRIEF "Recipe") on the Flame battle
// stage. A recipe is a timeline of sprite steps (parts of the art or `kit:fx_*` particles) anchored to
// the hero, the enemy or the enemy side, plus particles at the hit, an optional loop (auras, fields)
// and status hooks. Times are in ms from the cast.
//
// Formalised recipe gaps (CLAUDE.md): `rotate` / `alignToPath` / `squashY` / `offset` / `fromOffset` /
// `toOffset` on steps; particles with `when` (hit, onBreak, onEnd, onStatus:<s>, t=<ms>), `converge`
// and `gravity`; `loop` with `pulse` and `rotateDegPerSec` that lasts while the buff/field is up;
// `onStatus` step lists; Root holds the vine coil while the enemy is rooted. Not played: `hitTimes`
// (multi-hit arts are M2) and `clipBelow`.

import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart' show rootBundle;

Color? _hex(Object? s) {
  if (s is! String || !s.startsWith('#')) return null;
  return Color(int.parse('FF${s.substring(1)}', radix: 16));
}

(double, double) _pair(Object? v, double a, double b) {
  if (v is List && v.length >= 2) return ((v[0] as num).toDouble(), (v[1] as num).toDouble());
  return (a, b);
}

Offset _off(Object? v) => v is List && v.length >= 2 ? Offset((v[0] as num).toDouble(), (v[1] as num).toDouble()) : Offset.zero;

double ease(String? e, double k) {
  k = k.clamp(0.0, 1.0);
  switch (e) {
    case 'easeIn':
      return k * k;
    case 'easeOut':
      return 1 - (1 - k) * (1 - k);
    case 'easeInOut':
      return k < .5 ? 2 * k * k : 1 - math.pow(-2 * k + 2, 2) / 2;
    case 'easeOutBack':
      const c1 = 1.70158, c3 = c1 + 1;
      return 1 + c3 * math.pow(k - 1, 3) + c1 * math.pow(k - 1, 2);
    default:
      return k;
  }
}

class VfxPart {
  final String asset; // full asset path of the 2.0x WebP
  final Size display;
  final Offset anchor; // 0..1 inside the sprite
  const VfxPart(this.asset, this.display, this.anchor);
}

class VfxStep {
  final double t, dur;
  final String part; // part key or kit:fx_*
  final String? at, from, to, ease;
  final Offset offset, fromOffset, toOffset;
  final Color? tint;
  final (double, double) scale, opacity, rotate;
  final bool alignToPath;
  final double squashY;
  final int trailCount;
  final double trailGap;
  VfxStep.fromJson(Map<String, dynamic> j)
      : t = (j['t'] as num? ?? 0).toDouble(),
        dur = (j['dur'] as num? ?? 100).toDouble(),
        part = j['part'] as String,
        at = j['at'] as String?,
        from = j['from'] as String?,
        to = j['to'] as String?,
        ease = j['ease'] as String?,
        offset = _off(j['offset']),
        fromOffset = _off(j['fromOffset']),
        toOffset = _off(j['toOffset']),
        tint = _hex(j['tint']),
        scale = _pair(j['scale'], 1, 1),
        opacity = _pair(j['opacity'], 1, 1),
        rotate = _pair(j['rotate'], 0, 0),
        alignToPath = j['alignToPath'] == true,
        squashY = (j['squashY'] as num? ?? 1).toDouble(),
        trailCount = ((j['trail'] as Map?)?['count'] as num? ?? 0).toInt(),
        trailGap = ((j['trail'] as Map?)?['gapMs'] as num? ?? 30).toDouble();
  double get end => t + dur;
}

class VfxParticles {
  final String kit, at;
  final int count;
  final double spread, dur;
  final Color? tint;
  final String? when;
  final bool converge, gravity;
  VfxParticles.fromJson(Map<String, dynamic> j)
      : kit = j['kit'] as String,
        at = j['at'] as String? ?? 'enemy.center',
        count = (j['count'] as num? ?? 4).toInt(),
        spread = (j['spread'] as num? ?? 40).toDouble(),
        dur = (j['dur'] as num? ?? 300).toDouble(),
        tint = _hex(j['tint']),
        when = j['when'] as String?,
        converge = j['converge'] == true,
        gravity = j['gravity'] == true;
}

class VfxRecipe {
  final String id, target;
  final Map<String, VfxPart> parts;
  final List<VfxStep> steps;
  final double hitAt, shakePx;
  final List<VfxParticles> particles;
  final String? loopPart;
  final double loopMs, loopRotate;
  final (double, double)? loopPulseScale, loopPulseOpacity;
  final double loopPulsePeriod;
  final Map<String, List<VfxStep>> onStatus;
  final List<VfxStep> onBreak;
  VfxRecipe._(this.id, this.target, this.parts, this.steps, this.hitAt, this.shakePx, this.particles, this.loopPart, this.loopMs,
      this.loopRotate, this.loopPulseScale, this.loopPulseOpacity, this.loopPulsePeriod, this.onStatus, this.onBreak);

  factory VfxRecipe.fromJson(Map<String, dynamic> j) {
    final parts = <String, VfxPart>{};
    (j['parts'] as Map? ?? {}).forEach((k, v) {
      final m = v as Map;
      final file = (m['file'] as String).replaceAll('.svg', '');
      final d = _pair(m['display'], 100, 100);
      final a = _pair(m['anchor'], .5, .5);
      parts[k as String] = VfxPart('assets/m1/vfx/arts/2.0x/$file.webp', Size(d.$1, d.$2), Offset(a.$1, a.$2));
    });
    List<VfxStep> steps(Object? l) => [for (final s in (l as List? ?? const [])) VfxStep.fromJson(Map<String, dynamic>.from(s as Map))];
    final loop = j['loop'] as Map?;
    final pulse = loop?['pulse'] as Map?;
    final onStatus = <String, List<VfxStep>>{};
    (j['onStatus'] as Map? ?? {}).forEach((k, v) => onStatus[k as String] = steps(v));
    return VfxRecipe._(
      j['art'] as String,
      j['target'] as String? ?? 'single',
      parts,
      steps(j['timeline']),
      (j['hitAt'] as num? ?? 300).toDouble(),
      (j['shakePx'] as num? ?? 0).toDouble(),
      [for (final p in (j['particles'] as List? ?? const [])) VfxParticles.fromJson(Map<String, dynamic>.from(p as Map))],
      loop?['part'] as String?,
      (loop?['durationMs'] as num? ?? 0).toDouble(),
      (loop?['rotateDegPerSec'] as num? ?? 0).toDouble(),
      pulse == null ? null : _pair(pulse['scale'], 1, 1),
      pulse == null ? null : _pair(pulse['opacity'], 1, 1),
      (pulse?['periodMs'] as num? ?? 1600).toDouble(),
      onStatus,
      steps(j['onBreak']),
    );
  }

  /// The end of the main timeline (ms).
  double get length => steps.fold(0.0, (a, s) => math.max(a, s.end));

  /// Every image this recipe draws.
  Iterable<String> get assets sync* {
    for (final p in parts.values) {
      yield p.asset;
    }
    for (final s in [...steps, ...onBreak, for (final l in onStatus.values) ...l]) {
      if (s.part.startsWith('kit:')) yield kitAsset(s.part.substring(4));
    }
    for (final p in particles) {
      yield kitAsset(p.kit);
    }
  }
}

String kitAsset(String name) => 'assets/m1/ui/kit/vfx/2.0x/$name.webp';

/// All recipes of the M1 arts, loaded from assets/vfx_recipes/.
class VfxLibrary {
  final Map<String, VfxRecipe> recipes = {};
  final Images images = Images(prefix: '');

  Future<void> load(Iterable<String> ids) async {
    for (final id in ids) {
      try {
        final r = VfxRecipe.fromJson(jsonDecode(await rootBundle.loadString('assets/vfx_recipes/$id.json')) as Map<String, dynamic>);
        for (final a in r.assets.toSet()) {
          if (!images.containsKey(a)) await images.load(a);
        }
        recipes[id] = r;
      } catch (_) {
        // a missing recipe or sprite: the art still lands (number + banner), without its VFX
      }
    }
  }

  ui.Image? image(String asset) => images.containsKey(asset) ? images.fromCache(asset) : null;
}

/// Where a recipe anchor sits right now (`hero.hand`, `enemy.center`, ...).
typedef AnchorFn = Offset Function(String name);

class _Particle {
  final ui.Image img;
  final Offset origin, dir;
  final double dist, dur, size, spin;
  final Color? tint;
  final bool converge, gravity;
  double t = 0;
  _Particle(this.img, this.origin, this.dir, this.dist, this.dur, this.size, this.spin, this.tint, this.converge, this.gravity);
}

class _Run {
  final VfxRecipe r;
  final List<VfxStep> steps;
  double t = 0; // ms
  bool hitDone = false;
  final bool Function()? loopAlive;
  final bool Function()? holdAlive; // Root: keep the coil wrapped
  double loopT = -1, loopFade = 1, holdT = -1;
  _Run(this.r, this.steps, {this.loopAlive, this.holdAlive});
}

/// The component that draws every running recipe (one per stage).
class VfxPlayer extends Component {
  final VfxLibrary lib;
  final AnchorFn anchor;
  final void Function(double px) shake;
  final List<_Run> _runs = [];
  final List<_Particle> _parts = [];
  final _rng = math.Random();
  VfxPlayer(this.lib, this.anchor, this.shake) : super(priority: 40);

  bool has(String art) => lib.recipes.containsKey(art);
  double hitAt(String art) => lib.recipes[art]?.hitAt ?? 0;

  /// Starts [art]'s recipe. [status] is the status the hit applied (root, freeze...), [loopAlive] keeps
  /// a buff/field loop running while it returns true, [holdAlive] holds the Root coil.
  void play(String art, {String? status, bool Function()? loopAlive, bool Function()? holdAlive}) {
    final r = lib.recipes[art];
    if (r == null) return;
    final steps = [...r.steps];
    final extra = status == null ? null : r.onStatus[status];
    if (extra != null) {
      final at = r.hitAt;
      for (final s in extra) {
        steps.add(_shift(s, at));
      }
    }
    _runs.add(_Run(r, steps, loopAlive: loopAlive, holdAlive: status == 'root' ? holdAlive : null));
  }

  /// The shield broke: the aura shatters (water_mirror_shield onBreak).
  void breakLoop(String art) {
    for (final run in _runs) {
      if (run.r.id == art && run.loopT >= 0) {
        run.loopFade = 0;
        for (final s in run.r.onBreak) {
          run.steps.add(_shift(s, run.t));
        }
        _burst(run.r, 'onBreak');
      }
    }
  }

  void clear() {
    _runs.clear();
    _parts.clear();
  }

  VfxStep _shift(VfxStep s, double by) => VfxStep.fromJson({
        't': s.t + by, 'dur': s.dur, 'part': s.part, 'at': s.at, 'from': s.from, 'to': s.to, 'ease': s.ease,
        'offset': [s.offset.dx, s.offset.dy], 'fromOffset': [s.fromOffset.dx, s.fromOffset.dy], 'toOffset': [s.toOffset.dx, s.toOffset.dy],
        if (s.tint != null) 'tint': '#${(s.tint!.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
        'scale': [s.scale.$1, s.scale.$2], 'opacity': [s.opacity.$1, s.opacity.$2], 'rotate': [s.rotate.$1, s.rotate.$2],
        'alignToPath': s.alignToPath, 'squashY': s.squashY,
      });

  void _burst(VfxRecipe r, String? when) {
    for (final p in r.particles) {
      if (p.when != when) continue;
      final img = lib.image(kitAsset(p.kit));
      if (img == null) continue;
      final o = anchor(p.at);
      for (var i = 0; i < p.count && _parts.length < 60; i++) {
        final a = _rng.nextDouble() * math.pi * 2;
        _parts.add(_Particle(img, o, Offset(math.cos(a), math.sin(a)), p.spread * (.5 + .5 * _rng.nextDouble()), p.dur * (.75 + .5 * _rng.nextDouble()),
            .55 + .45 * _rng.nextDouble(), (_rng.nextDouble() - .5) * 6, p.tint, p.converge, p.gravity));
      }
    }
  }

  @override
  void update(double dt) {
    final ms = dt * 1000;
    for (final run in _runs) {
      run.t += ms;
      if (!run.hitDone && run.t >= run.r.hitAt) {
        run.hitDone = true;
        _burst(run.r, null);
        if (run.r.shakePx > 0) shake(run.r.shakePx);
      }
      for (final p in run.r.particles) {
        final w = p.when;
        if (w != null && w.startsWith('t=')) {
          final at = double.tryParse(w.substring(2)) ?? 0;
          if (run.t - ms < at && run.t >= at) _burst(run.r, w);
        }
      }
      if (run.r.loopPart != null && run.loopT < 0 && run.t >= run.r.length) run.loopT = 0;
      if (run.loopT >= 0) {
        run.loopT += ms;
        final alive = run.loopAlive?.call() ?? (run.loopT < run.r.loopMs);
        if (!alive || run.loopT > run.r.loopMs + 2000) run.loopFade = math.max(0, run.loopFade - ms / 250);
      }
      if (run.holdAlive != null && run.t >= run.r.hitAt + 200) {
        if (run.holdT < 0) run.holdT = 0;
        run.holdT += ms;
      }
    }
    _runs.removeWhere((run) {
      final len = run.steps.fold(0.0, (a, s) => math.max(a, s.end));
      final loopDone = run.r.loopPart == null || (run.loopT >= 0 && run.loopFade <= 0);
      final holdDone = run.holdAlive == null || !(run.holdAlive!()) || run.holdT > 8000;
      return run.t > len && loopDone && holdDone;
    });
    for (final p in _parts) {
      p.t += ms;
    }
    _parts.removeWhere((p) => p.t >= p.dur);
  }

  @override
  void render(Canvas canvas) {
    final c = canvas;
    for (final run in _runs) {
      final holding = run.holdAlive != null && run.holdAlive!() && run.holdT >= 0;
      for (final s in run.steps) {
        // Root: skip the fade-out steps of the coil while the enemy is rooted
        if (holding && s.t > run.r.hitAt + 200 && (s.part == 'impact' || s.part == 'ground')) continue;
        if (run.t < s.t || run.t > s.end) continue;
        _drawStep(c, run.r, s, run.t);
        for (var i = 1; i <= s.trailCount; i++) {
          final tt = run.t - i * s.trailGap;
          if (tt >= s.t) _drawStep(c, run.r, s, tt, alpha: 1 - i / (s.trailCount + 1));
        }
      }
      if (holding) {
        final breathe = 1 + .02 * math.sin(run.holdT / 1000 * math.pi * 2 / 1.6);
        for (final (part, op) in [('ground', .6), ('impact', .85)]) {
          final pd = run.r.parts[part];
          if (pd != null) _drawSprite(c, pd.asset, pd.display, pd.anchor, anchor('enemy.feet'), breathe, breathe, 0, op, null);
        }
      }
      if (run.loopT >= 0 && run.loopFade > 0) {
        final pd = run.r.parts[run.r.loopPart];
        if (pd != null) {
          final ph = (run.loopT / run.r.loopPulsePeriod) * math.pi * 2;
          final w = (1 - math.cos(ph)) / 2;
          final ps = run.r.loopPulseScale, po = run.r.loopPulseOpacity;
          final sc = ps == null ? 1 + .01 * math.sin(ph) : ps.$1 + (ps.$2 - ps.$1) * w;
          var op = po == null ? (run.r.loopPart == 'field' ? .85 : .55 + .05 * w) : po.$1 + (po.$2 - po.$1) * w;
          op *= run.loopFade * math.min(1, run.loopT / 200);
          final at = run.r.loopPart == 'field' ? anchor('enemySide.center') : anchor('hero.center');
          final dx = run.r.loopPart == 'field' ? 6 * math.sin(run.loopT / 1000 * math.pi * 2 * .4) : 0.0;
          _drawSprite(c, pd.asset, pd.display, pd.anchor, at + Offset(dx, 0), sc, sc, run.loopT / 1000 * run.r.loopRotate * math.pi / 180, op, null);
        }
      }
    }
    for (final p in _parts) {
      final k = (p.t / p.dur).clamp(0.0, 1.0);
      final e = 1 - (1 - k) * (1 - k);
      final d = p.converge ? p.dist * (1 - e) : p.dist * e;
      var at = p.origin + p.dir * d;
      if (p.gravity) at += Offset(0, 60 * k * k);
      final w = p.img.width / 2 * p.size, h = p.img.height / 2 * p.size;
      _drawImage(c, p.img, Size(w, h), const Offset(.5, .5), at, 1, 1, p.spin * k, (1 - k) * (k < .1 ? k / .1 : 1), p.tint);
    }
  }

  void _drawStep(Canvas c, VfxRecipe r, VfxStep s, double tt, {double alpha = 1}) {
    final k = ease(s.ease, (tt - s.t) / s.dur);
    Offset pos;
    double angle = 0;
    if (s.from != null && s.to != null) {
      final a = anchor(s.from!) + s.fromOffset, b = anchor(s.to!) + s.toOffset;
      pos = Offset.lerp(a, b, k)!;
      if (s.alignToPath) angle = math.atan2(b.dy - a.dy, b.dx - a.dx);
    } else {
      pos = anchor(s.at ?? 'enemy.center') + s.offset;
    }
    angle += (s.rotate.$1 + (s.rotate.$2 - s.rotate.$1) * k) * math.pi / 180;
    final sc = s.scale.$1 + (s.scale.$2 - s.scale.$1) * k;
    final sy = s.squashY < 1 ? s.squashY + (1 - s.squashY) * k : 1.0;
    final op = (s.opacity.$1 + (s.opacity.$2 - s.opacity.$1) * k) * alpha;
    if (s.part.startsWith('kit:')) {
      final a = kitAsset(s.part.substring(4));
      final img = lib.image(a);
      if (img == null) return;
      _drawImage(c, img, Size(img.width / 2, img.height / 2), const Offset(.5, .5), pos, sc, sc * sy, angle, op, s.tint);
    } else {
      final pd = r.parts[s.part];
      if (pd == null) return;
      _drawSprite(c, pd.asset, pd.display, pd.anchor, pos, sc, sc * sy, angle, op, s.tint);
    }
  }

  void _drawSprite(Canvas c, String asset, Size display, Offset anchorF, Offset pos, double sx, double sy, double angle, double op, Color? tint) {
    final img = lib.image(asset);
    if (img != null) _drawImage(c, img, display, anchorF, pos, sx, sy, angle, op, tint);
  }

  void _drawImage(Canvas c, ui.Image img, Size display, Offset anchorF, Offset pos, double sx, double sy, double angle, double op, Color? tint) {
    if (op <= 0.003 || sx <= 0 || sy <= 0) return;
    final paint = Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Color.fromRGBO(255, 255, 255, op.clamp(0.0, 1.0));
    if (tint != null) paint.colorFilter = ColorFilter.mode(tint, BlendMode.modulate);
    c.save();
    c.translate(pos.dx, pos.dy);
    if (angle != 0) c.rotate(angle);
    c.scale(sx, sy);
    final dst = Rect.fromLTWH(-display.width * anchorF.dx, -display.height * anchorF.dy, display.width, display.height);
    c.drawImageRect(img, Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()), dst, paint);
    c.restore();
  }
}
