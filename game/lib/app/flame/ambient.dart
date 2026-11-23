// Ambient motion on the Battle stage, at an idle game's pace (4-20 s periods, small amplitudes, soft
// alpha, nothing flashes): mist bands drifting between the parallax layers, a slow breathing sky light,
// and a particle preset per map (bamboo leaves, dust, fireflies + water glints, embers, ruin wisps and
// autumn leaves, drizzle and cloud wisps, marsh spores + bubbles, snow, dim dungeon motes).
//
// Everything is a pure function of the host's ambient clock and the stage scroll, so Reduce Motion (the
// host stops the clock) leaves a still frame. Randomness is seeded from the background key; paints, paths
// and shaders are built once per map, never per frame (this runs constantly on mid-range Android).

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

/// What the ambient layers read from the stage (BattleGame).
abstract class AmbientHost {
  /// Seconds of ambient time; it stops while Reduce Motion is on.
  double get ambientT;

  /// The stage scroll (the near layer moves 1x, BattleGame._Parallax).
  double get scroll;

  /// The shown background: map01..map17, dun01..dun05, tower.
  String get bgKey;

  /// Stage units the phone shows beyond each side of the 390 px stage (ui/kit/bleed.dart): the mist and
  /// the particles carry on into it.
  double get bleedX;
}

const _w = 390.0, _h = 560.0, _tau = math.pi * 2;

/// A stable 0..1 hash (per mist puff, per sparkle cycle).
double _hash(double v) {
  final s = math.sin(v * 12.9898 + 78.233) * 43758.5453;
  return s - s.floorToDouble();
}

/// Breathing 0..1 (cosine ease, so it never snaps).
double _breath(double t, double period, [double phase = 0]) => .5 - .5 * math.cos(t * _tau / period + phase);

/// A radial soft dot of unit radius [_r] in [c] (drawn translated + scaled; alpha comes from the paint).
const _r = 32.0;
Paint _softPaint(Color c) => Paint()
  ..shader = ui.Gradient.radial(Offset.zero, _r, [c, c.withValues(alpha: .45), c.withValues(alpha: 0)], const [0, .4, 1]);

// ------------------------------------------------------------------ presets

class _MistLook {
  final Color tint, light;
  final double alpha, lightA; // band peak alpha; sky light peak alpha (breathes 0 -> lightA)
  final double y; // the horizon band's centre
  const _MistLook(this.tint, this.alpha, this.light, this.lightA, {this.y = 352});
}

_MistLook _mistFor(String bg) => switch (bg) {
      'map01' => const _MistLook(Color(0xFFEAF4E0), .16, Color(0xFFFFF8E0), .05),
      'map02' => const _MistLook(Color(0xFFEFDDBC), .13, Color(0xFFFFE6BC), .05),
      'map03' => const _MistLook(Color(0xFFB8CCEE), .16, Color(0xFFC8DAFF), .05, y: 366),
      'map04' => const _MistLook(Color(0xFFF2A878), .11, Color(0xFFFFA868), .05),
      'map05' => const _MistLook(Color(0xFFCCC2DC), .12, Color(0xFFFFE6B4), .045),
      'map06' => const _MistLook(Color(0xFFBDB8D6), .16, Color(0xFFD2CEF0), .035),
      'map07' => const _MistLook(Color(0xFFB6CAA8), .16, Color(0xFFD8F0B0), .04),
      'map08' => const _MistLook(Color(0xFFD4E6F6), .16, Color(0xFFD8ECFF), .05),
      // M2 maps (MAPS-BRIEF moods): red noon heat, teal ghost mist, bright sea, cloud sea, lava night,
      // golden sunrise, violet void, starlit night, blood-red sky
      'map09' => const _MistLook(Color(0xFFF4C49A), .12, Color(0xFFFFE0A8), .06),
      'map10' => const _MistLook(Color(0xFFA6CCC4), .18, Color(0xFFC4E8E0), .04),
      'map11' => const _MistLook(Color(0xFFCCEEF4), .10, Color(0xFFF0FCFF), .06, y: 366),
      'map12' => const _MistLook(Color(0xFFF2F6FF), .18, Color(0xFFFFFAEA), .06),
      'map13' => const _MistLook(Color(0xFFE88A5C), .12, Color(0xFFFF9A50), .06),
      'map14' => const _MistLook(Color(0xFFEAE6B8), .12, Color(0xFFFFF0C0), .06),
      'map15' => const _MistLook(Color(0xFFB8A6E0), .14, Color(0xFFD8C8FF), .05),
      'map16' => const _MistLook(Color(0xFFA8B8E8), .12, Color(0xFFD0DCFF), .05, y: 366),
      'map17' => const _MistLook(Color(0xFFD88070), .12, Color(0xFFFF9070), .05),
      'dun01' => const _MistLook(Color(0xFF86AED6), .10, Color(0xFF9ED0FF), .03),
      'dun02' => const _MistLook(Color(0xFFB4B6BE), .10, Color(0xFFDCDCE4), .03),
      'dun03' => const _MistLook(Color(0xFF94B494), .08, Color(0xFFD8F0B0), .03),
      'dun04' => const _MistLook(Color(0xFFB4D2A0), .10, Color(0xFFF0F8C0), .04), // the overgrown garden: green-gold haze
      'dun05' => const _MistLook(Color(0xFFB0A0DC), .12, Color(0xFFD8C8FF), .04), // the labyrinth: violet void mist
      'tower' => const _MistLook(Color(0xFFE8C496), .06, Color(0xFFFFD8A0), .04),
      _ => const _MistLook(Color(0xFFC8D0DC), .10, Color(0xFFE0E8F4), .03),
    };

enum _Look {
  mote, // a small solid dot
  glow, // a solid core in a soft halo (fireflies, embers, spores)
  soft, // a halo only (out-of-focus foreground flakes)
  leaf, // a small leaf, rocking and flipping as it falls
  wisp, // a long soft ellipse (dust puffs, ghost wisps, cloud wisps)
  streak, // a thin slanted line (drizzle)
  glint, // a horizontal glint that fades in and out at a new spot each cycle (water)
  bubble, // a ring rising a few px and fading (marsh pools)
}

/// One kind of particle in a preset. Ranges are (min, max), picked per particle from the seeded rng.
class _Group {
  final _Look look;
  final int n;
  final bool front; // drawn over the fighters (keep these few and faint)
  final double y0, y1; // vertical band; falling/rising particles wrap inside it and fade at its edges
  final (double, double) vx, vy, r, a, swayP;
  final double sway; // side-to-side amplitude (px)
  final (double, double) blinkP; // soft pulse period (s); (0, 0) = steady; cycle length for glint/bubble
  final double blinkMin; // alpha floor of the pulse (0 = fully out, fireflies)
  final double par; // share of the stage scroll it moves with (1 = glued to the ground)
  final List<Color> colors;
  const _Group(this.look, this.n, this.colors,
      {this.front = false,
      this.y0 = -20,
      this.y1 = _h + 20,
      this.vx = (0, 0),
      this.vy = (0, 0),
      this.r = (1, 1.5),
      this.a = (.5, .7),
      this.sway = 0,
      this.swayP = (6, 10),
      this.blinkP = (0, 0),
      this.blinkMin = 0,
      this.par = .5});
}

// Wind blows to the left everywhere (the stage scrolls that way when the hero walks on).
const _bamboo = [Color(0xFFB4D67E), Color(0xFFCFE39A), Color(0xFF9CC873), Color(0xFFE2E7A4)];
const _autumn = [Color(0xFFE08A3C), Color(0xFFD9653A), Color(0xFFE8B04A)];

List<_Group> _particlesFor(String bg) => switch (bg) {
      // Misty Bamboo Grove: bamboo leaves drifting down, pollen catching the light
      'map01' => const [
          _Group(_Look.leaf, 11, _bamboo, vx: (-8, -3), vy: (9, 15), r: (6, 8.5), a: (.62, .85), sway: 14, swayP: (5, 8)),
          _Group(_Look.mote, 8, [Color(0xFFFFF6D0)], y0: 150, y1: 430, vx: (-4, -1.5), r: (1, 1.6), a: (.4, .65), sway: 6, swayP: (8, 13), blinkP: (7, 12), blinkMin: .25, par: .4),
          _Group(_Look.leaf, 2, _bamboo, front: true, vx: (-12, -7), vy: (16, 21), r: (9, 11), a: (.26, .34), sway: 18, swayP: (5, 7), par: 1.1),
        ],
      // Bandit Pass: warm dust motes and low dust puffs along the road
      'map02' => const [
          _Group(_Look.mote, 18, [Color(0xFFFFF4DC), Color(0xFFF2D8A4), Color(0xFFFFFAEC)], y0: 250, y1: 470, vx: (-10, -4), vy: (-1, 1), r: (1, 1.9), a: (.35, .6), sway: 5, swayP: (6, 10), blinkP: (8, 14), blinkMin: .35),
          _Group(_Look.wisp, 3, [Color(0xFFE6D2A8)], y0: 385, y1: 425, vx: (-9, -6), r: (14, 20), a: (.05, .08), sway: 4, swayP: (12, 18), par: .8),
          _Group(_Look.soft, 3, [Color(0xFFF6E4C0)], front: true, y0: 300, y1: 520, vx: (-16, -10), r: (2.4, 3), a: (.16, .22), sway: 6, swayP: (7, 10), par: 1.2),
        ],
      // Moonlit Lake: fireflies blinking softly, glints on the water under the dock
      'map03' => const [
          _Group(_Look.glow, 14, [Color(0xFFEAF7A0), Color(0xFFD8F28A), Color(0xFFFFF2B0)], y0: 270, y1: 440, vx: (-2, 2), r: (1.5, 2.1), a: (.8, 1), sway: 18, swayP: (7, 13), blinkP: (4, 8), par: .7),
          _Group(_Look.glint, 6, [Color(0xFFDDEBFF)], y0: 464, y1: 548, r: (4, 8), a: (.35, .55), blinkP: (5, 9), par: 1),
          _Group(_Look.glow, 2, [Color(0xFFEAF7A0)], front: true, y0: 380, y1: 520, vx: (-2, 2), r: (2.2, 2.6), a: (.32, .4), sway: 22, swayP: (9, 13), blinkP: (5, 8), par: 1.2),
        ],
      // Ember Hills: embers rising with a gentle shimmer
      'map04' => const [
          _Group(_Look.glow, 15, [Color(0xFFFFB04A), Color(0xFFFFD27A), Color(0xFFFF8A3A)], y0: 140, y1: 570, vx: (-4, 1), vy: (-17, -9), r: (.9, 1.6), a: (.55, .85), sway: 10, swayP: (4, 7), blinkP: (3, 5), blinkMin: .55, par: .6),
          _Group(_Look.glow, 3, [Color(0xFFFFC060)], front: true, y0: 200, y1: 570, vx: (-5, 0), vy: (-24, -18), r: (2, 2.5), a: (.28, .36), sway: 12, swayP: (5, 7), blinkP: (3, 5), blinkMin: .6, par: 1.2),
        ],
      // Old Sect Ruins: faint ghostly wisps, dust, a few autumn leaves from the maples
      'map05' => const [
          _Group(_Look.wisp, 4, [Color(0xFFD6CCEA)], y0: 330, y1: 420, vx: (-5, -3), r: (12, 18), a: (.06, .1), sway: 6, swayP: (12, 18), par: .6),
          _Group(_Look.mote, 12, [Color(0xFFF4E6C4), Color(0xFFE0D6F0)], y0: 200, y1: 450, vx: (-6, -3), vy: (-1, 1), r: (.8, 1.5), a: (.2, .4), sway: 5, swayP: (8, 12), blinkP: (9, 14), blinkMin: .3),
          _Group(_Look.leaf, 5, _autumn, vx: (-7, -3), vy: (8, 13), r: (5, 7), a: (.5, .7), sway: 13, swayP: (5, 8)),
          _Group(_Look.leaf, 1, _autumn, front: true, vx: (-11, -8), vy: (17, 20), r: (9, 10), a: (.28, .3), sway: 16, swayP: (6, 7), par: 1.1),
        ],
      // Thunder Peak: a steady light drizzle and cloud wisps (no lightning)
      'map06' => const [
          _Group(_Look.wisp, 3, [Color(0xFFC8C4DE)], y0: 110, y1: 230, vx: (-8, -5), r: (20, 28), a: (.06, .1), sway: 5, swayP: (14, 20), par: .3),
          _Group(_Look.streak, 18, [Color(0xFFD8DCF0)], vx: (-36, -29), vy: (120, 150), r: (10, 15), a: (.1, .17)),
          _Group(_Look.streak, 3, [Color(0xFFE4E8F8)], front: true, vx: (-46, -40), vy: (165, 190), r: (18, 22), a: (.07, .1), par: 1.1),
        ],
      // Poison Marsh: spores rising, small bubbles on the pools
      'map07' => const [
          _Group(_Look.glow, 13, [Color(0xFFC6F08A), Color(0xFFAEE07A), Color(0xFFE4F7A8)], y0: 200, y1: 530, vx: (-3, 1), vy: (-10, -5), r: (1, 1.7), a: (.5, .8), sway: 12, swayP: (6, 10), blinkP: (5, 9), blinkMin: .4, par: .6),
          _Group(_Look.bubble, 4, [Color(0xFFCDEBB0)], y0: 444, y1: 520, r: (1.5, 2.4), a: (.32, .45), blinkP: (4, 7), par: 1),
          _Group(_Look.glow, 2, [Color(0xFFD4F49A)], front: true, y0: 300, y1: 570, vx: (-3, 0), vy: (-14, -10), r: (2.2, 2.6), a: (.28, .34), sway: 14, swayP: (7, 9), blinkP: (6, 8), blinkMin: .5, par: 1.2),
        ],
      // Frozen Abyss: snow, with a few big out-of-focus flakes in front
      'map08' => const [
          _Group(_Look.mote, 24, [Color(0xFFFFFFFF), Color(0xFFE6F2FF)], vx: (-6, -2), vy: (12, 24), r: (.9, 2), a: (.55, .85), sway: 10, swayP: (5, 9)),
          _Group(_Look.soft, 4, [Color(0xFFF4FAFF)], front: true, vx: (-9, -5), vy: (26, 34), r: (2.8, 3.6), a: (.3, .4), sway: 12, swayP: (6, 9), par: 1.1),
        ],
      // Crimson Desert: wind-blown sand streaming left, low dust puffs
      'map09' => const [
          _Group(_Look.mote, 22, [Color(0xFFF6D2A6), Color(0xFFE8B888), Color(0xFFFFE6C4)], y0: 250, y1: 470, vx: (-26, -14), vy: (-1, 1), r: (.8, 1.5), a: (.35, .6), sway: 3, swayP: (4, 7)),
          _Group(_Look.wisp, 3, [Color(0xFFEAC8A0)], y0: 385, y1: 425, vx: (-14, -9), r: (16, 22), a: (.06, .09), sway: 4, swayP: (10, 16), par: .8),
          _Group(_Look.soft, 3, [Color(0xFFF8DEBC)], front: true, y0: 300, y1: 520, vx: (-32, -22), r: (2.2, 2.8), a: (.15, .2), sway: 4, swayP: (6, 9), par: 1.2),
        ],
      // Ghost Mist Forest: blue ghost-fire wisps drifting and blinking, mist puffs
      'map10' => const [
          _Group(_Look.glow, 10, [Color(0xFF8EE8F0), Color(0xFFB0F4FF), Color(0xFF7AD0E8)], y0: 230, y1: 450, vx: (-3, 2), vy: (-3, 1), r: (1.6, 2.4), a: (.6, .9), sway: 16, swayP: (7, 12), blinkP: (5, 9), blinkMin: .15, par: .6),
          _Group(_Look.wisp, 4, [Color(0xFFB8DCD8)], y0: 330, y1: 420, vx: (-5, -3), r: (14, 20), a: (.07, .11), sway: 6, swayP: (12, 18), par: .6),
          _Group(_Look.glow, 1, [Color(0xFFA8F0FF)], front: true, y0: 320, y1: 520, vx: (-3, 0), r: (2.6, 3), a: (.25, .32), sway: 20, swayP: (9, 12), blinkP: (6, 8), blinkMin: .2, par: 1.2),
        ],
      // Azure Sea Isles: glints on the water, sea spray motes
      'map11' => const [
          _Group(_Look.glint, 8, [Color(0xFFF4FCFF)], y0: 450, y1: 548, r: (4, 9), a: (.4, .6), blinkP: (4, 8), par: 1),
          _Group(_Look.mote, 10, [Color(0xFFFFFFFF), Color(0xFFDDF4FF)], y0: 250, y1: 450, vx: (-8, -3), vy: (-2, 1), r: (.8, 1.4), a: (.3, .55), sway: 6, swayP: (6, 10), blinkP: (7, 11), blinkMin: .3),
        ],
      // Sky Bridge Peaks: cloud wisps sailing past, bright high-air motes
      'map12' => const [
          _Group(_Look.wisp, 5, [Color(0xFFF4F8FF)], y0: 150, y1: 300, vx: (-10, -6), r: (22, 30), a: (.08, .13), sway: 5, swayP: (14, 20), par: .3),
          _Group(_Look.mote, 12, [Color(0xFFFFFFF0), Color(0xFFFFF4D8)], y0: 180, y1: 460, vx: (-7, -3), vy: (-2, 1), r: (.8, 1.4), a: (.3, .55), sway: 6, swayP: (7, 11), blinkP: (8, 12), blinkMin: .3),
          _Group(_Look.wisp, 1, [Color(0xFFF8FBFF)], front: true, y0: 420, y1: 520, vx: (-16, -12), r: (28, 32), a: (.06, .08), sway: 4, swayP: (14, 18), par: 1.1),
        ],
      // Scorched Volcano: embers rising, grey ash falling
      'map13' => const [
          _Group(_Look.glow, 14, [Color(0xFFFF9A3A), Color(0xFFFFC860), Color(0xFFFF6A2A)], y0: 140, y1: 570, vx: (-4, 1), vy: (-20, -11), r: (.9, 1.7), a: (.55, .9), sway: 10, swayP: (4, 7), blinkP: (3, 5), blinkMin: .55, par: .6),
          _Group(_Look.mote, 12, [Color(0xFFB8B0AC), Color(0xFF9C948E)], vx: (-6, -2), vy: (10, 18), r: (.9, 1.6), a: (.35, .55), sway: 8, swayP: (5, 9)),
          _Group(_Look.glow, 2, [Color(0xFFFFB050)], front: true, y0: 200, y1: 570, vx: (-5, 0), vy: (-26, -18), r: (2, 2.5), a: (.28, .36), sway: 12, swayP: (5, 7), blinkP: (3, 5), blinkMin: .6, par: 1.2),
        ],
      // Spirit Beast Plains: wildflower petals and pollen in the sunrise breeze
      'map14' => const [
          _Group(_Look.leaf, 9, [Color(0xFFF4C8D8), Color(0xFFFFE6A0), Color(0xFFE8F0B0)], vx: (-9, -4), vy: (7, 12), r: (4.5, 6.5), a: (.55, .8), sway: 14, swayP: (5, 8)),
          _Group(_Look.mote, 10, [Color(0xFFFFF4C8)], y0: 180, y1: 450, vx: (-5, -2), vy: (-1, 1), r: (1, 1.6), a: (.35, .6), sway: 6, swayP: (8, 12), blinkP: (7, 11), blinkMin: .3, par: .4),
          _Group(_Look.leaf, 1, [Color(0xFFF4C8D8)], front: true, vx: (-12, -8), vy: (15, 19), r: (8, 9), a: (.26, .32), sway: 16, swayP: (6, 7), par: 1.1),
        ],
      // Shattered Realm: violet motes and floating pebbles drifting slowly up
      'map15' => const [
          _Group(_Look.glow, 12, [Color(0xFFC8A8FF), Color(0xFFE0CCFF), Color(0xFF9E86F0)], y0: 160, y1: 520, vx: (-2, 2), vy: (-6, -3), r: (1, 1.8), a: (.45, .75), sway: 10, swayP: (8, 13), blinkP: (6, 10), blinkMin: .3, par: .5),
          _Group(_Look.mote, 8, [Color(0xFF8C8098)], y0: 250, y1: 480, vx: (-2, 1), vy: (-4, -2), r: (1.6, 2.4), a: (.4, .6), sway: 4, swayP: (10, 16), par: .7),
        ],
      // Star Sea Ruins: star glints on the shallows and soft star motes
      'map16' => const [
          _Group(_Look.glint, 8, [Color(0xFFDCE6FF)], y0: 460, y1: 548, r: (3, 7), a: (.4, .6), blinkP: (4, 8), par: 1),
          _Group(_Look.glow, 10, [Color(0xFFE8F0FF), Color(0xFFC8D8FF), Color(0xFFFFF0D8)], y0: 120, y1: 420, vx: (-1, 1), vy: (-1, 1), r: (.8, 1.5), a: (.5, .85), sway: 4, swayP: (9, 14), blinkP: (3, 6), blinkMin: .1, par: .3),
        ],
      // Demon Border: embers and drifting ash under a red sky
      'map17' => const [
          _Group(_Look.glow, 12, [Color(0xFFFF6A3A), Color(0xFFFFA050), Color(0xFFE84A30)], y0: 160, y1: 570, vx: (-6, -1), vy: (-15, -8), r: (.9, 1.6), a: (.5, .85), sway: 10, swayP: (4, 7), blinkP: (3, 5), blinkMin: .5, par: .6),
          _Group(_Look.mote, 10, [Color(0xFF8C7470), Color(0xFFB09088)], vx: (-8, -3), vy: (8, 14), r: (.9, 1.5), a: (.3, .5), sway: 8, swayP: (5, 9)),
        ],
      'dun01' => const [
          _Group(_Look.glow, 13, [Color(0xFF9EDCFF), Color(0xFFC8F0FF)], y0: 150, y1: 480, vx: (-2, 2), vy: (-4, -2), r: (.8, 1.4), a: (.35, .6), sway: 12, swayP: (8, 14), blinkP: (6, 10), blinkMin: .2),
        ],
      'dun02' => const [
          _Group(_Look.mote, 12, [Color(0xFFD8D4CC)], y0: 180, y1: 460, vx: (-3, 1), vy: (-2, 0), r: (.8, 1.4), a: (.2, .35), sway: 8, swayP: (9, 14), blinkP: (8, 12), blinkMin: .3),
          _Group(_Look.wisp, 3, [Color(0xFFB8C0C8)], y0: 340, y1: 420, vx: (-4, -2), r: (14, 20), a: (.06, .09), sway: 5, swayP: (14, 20), par: .6),
        ],
      'dun03' => const [
          _Group(_Look.glow, 12, [Color(0xFFE8F0A0), Color(0xFFB8E08A)], y0: 180, y1: 470, vx: (-2, 2), vy: (-4, -1), r: (.9, 1.5), a: (.4, .65), sway: 14, swayP: (8, 13), blinkP: (5, 9), blinkMin: .15),
        ],
      // Herb King's Garden: drifting pollen and a few falling petals
      'dun04' => const [
          _Group(_Look.glow, 11, [Color(0xFFFFF0A0), Color(0xFFE8F8B0)], y0: 180, y1: 470, vx: (-3, 1), vy: (-3, -1), r: (.9, 1.5), a: (.4, .65), sway: 12, swayP: (7, 12), blinkP: (5, 9), blinkMin: .2),
          _Group(_Look.leaf, 6, [Color(0xFFF4C8D8), Color(0xFFD8F0A8)], vx: (-7, -3), vy: (6, 10), r: (4, 6), a: (.45, .7), sway: 12, swayP: (5, 8)),
        ],
      // Void Labyrinth: violet motes and slow wisps between the walls
      'dun05' => const [
          _Group(_Look.glow, 12, [Color(0xFFC8A8FF), Color(0xFFE0CCFF), Color(0xFF9E86F0)], y0: 160, y1: 500, vx: (-2, 2), vy: (-5, -2), r: (1, 1.7), a: (.4, .7), sway: 10, swayP: (8, 13), blinkP: (5, 9), blinkMin: .2, par: .5),
          _Group(_Look.wisp, 3, [Color(0xFFB8A8E0)], y0: 330, y1: 420, vx: (-4, -2), r: (14, 20), a: (.06, .09), sway: 5, swayP: (14, 20), par: .6),
        ],
      // Trial Tower: incense dust in the hall's warm light
      'tower' => const [
          _Group(_Look.mote, 12, [Color(0xFFFFE2A0), Color(0xFFFFF0D0)], y0: 160, y1: 460, vx: (-2, 2), vy: (-4, -2), r: (.8, 1.4), a: (.2, .4), sway: 8, swayP: (9, 14), blinkP: (8, 12), blinkMin: .3),
        ],
      _ => const [
          _Group(_Look.mote, 12, [Color(0xFFDCE4F0)], y0: 160, y1: 460, vx: (-2, 2), vy: (-3, -1), r: (.8, 1.4), a: (.2, .38), sway: 8, swayP: (9, 14), blinkP: (8, 12), blinkMin: .3),
        ],
    };

int _seed(String s) {
  var h = 0x2545F491;
  for (final c in s.codeUnits) {
    h = (h * 31 + c) & 0x7FFFFFFF;
  }
  return h;
}

/// A group's particles, rolled once per map.
class _Swarm {
  final _Group g;
  final Float64List x0, y0, vx, vy, swayW, ph, ph2, r, a, blinkW;
  final Int32List col;
  final List<Paint> soft; // halos for glow / soft / wisp, one per colour
  _Swarm(this.g, math.Random rng)
      : x0 = Float64List(g.n),
        y0 = Float64List(g.n),
        vx = Float64List(g.n),
        vy = Float64List(g.n),
        swayW = Float64List(g.n),
        ph = Float64List(g.n),
        ph2 = Float64List(g.n),
        r = Float64List(g.n),
        a = Float64List(g.n),
        blinkW = Float64List(g.n),
        col = Int32List(g.n),
        soft = [for (final c in g.colors) _softPaint(c)] {
    double pick((double, double) p) => p.$1 + (p.$2 - p.$1) * rng.nextDouble();
    for (var i = 0; i < g.n; i++) {
      x0[i] = rng.nextDouble() * _wrapW;
      y0[i] = g.y0 + (g.y1 - g.y0) * rng.nextDouble();
      vx[i] = pick(g.vx);
      vy[i] = pick(g.vy);
      swayW[i] = _tau / pick(g.swayP);
      ph[i] = rng.nextDouble() * _tau;
      ph2[i] = rng.nextDouble() * _tau;
      r[i] = pick(g.r);
      a[i] = pick(g.a);
      final bp = pick(g.blinkP);
      blinkW[i] = bp > 0 ? 1 / bp : 0; // cycles per second
      col[i] = rng.nextInt(g.colors.length);
    }
  }

  static const _wrapW = _w + 80; // particles wrap 40 px off each side
}

double _wrap(double v, double lo, double span) => lo + (v - lo) % span;

// ------------------------------------------------------------------ components

/// The mist and sky light. [low] = false: the horizon band + sky light, between the far and mid layers;
/// [low] = true: a fainter ground haze between the mid and near layers (it shows where the mid layer
/// covers the whole sky, e.g. Thunder Peak, Spirit Vein Cave).
class AmbientMist extends Component {
  final AmbientHost host;
  final bool low;
  AmbientMist(this.host, {required this.low, super.priority});

  String? _key;
  _MistLook _look = _mistFor('');
  late Paint _puff, _light;

  void _build() {
    _key = host.bgKey;
    _look = _mistFor(host.bgKey);
    _puff = _softPaint(_look.tint);
    _light = Paint()
      ..shader = ui.Gradient.radial(Offset.zero, _r, [_look.light, _look.light.withValues(alpha: 0)]);
  }

  @override
  void render(Canvas canvas) {
    if (host.bgKey != _key) _build();
    final c = canvas;
    final t = host.ambientT;
    if (!low && _look.lightA > 0) {
      // the sky light: a broad glow from the top, breathing 0 -> lightA over 17 s
      _light.color = Color.fromRGBO(0, 0, 0, _look.lightA * _breath(t, 17));
      c.save();
      c.translate(_w / 2, 40);
      c.scale(320 / _r, 260 / _r);
      c.drawCircle(Offset.zero, _r, _light);
      c.restore();
    }
    // a chain of soft puffs drifting left (wind + a share of the stage scroll), breathing in and out
    final cy = low ? _look.y + 46 : _look.y;
    final rx = low ? 120.0 : 150.0, ry = low ? 18.0 : 32.0, gap = rx * 1.55;
    final shift = (low ? 6.0 : 4.0) * t + host.scroll * (low ? .6 : .35);
    final alpha = _look.alpha * (low ? .7 : 1) * (.55 + .45 * _breath(t, low ? 20 : 14, low ? 2 : 0));
    _puff.color = Color.fromRGBO(0, 0, 0, alpha);
    final bx = host.bleedX;
    final first = ((shift - rx - bx) / gap).floor();
    for (var k = first; k * gap - shift < _w + bx + rx * 1.3; k++) {
      final h1 = _hash(k.toDouble()), h2 = _hash(k + 31.7);
      final x = k * gap - shift;
      final y = cy + (h1 - .5) * (low ? 8 : 16) + 3 * math.sin(t * _tau / 19 + k);
      final sx = rx * (.8 + .4 * h2), sy = ry * (.8 + .4 * h1);
      c.save();
      c.translate(x, y);
      c.scale(sx / _r, sy / _r);
      c.drawCircle(Offset.zero, _r, _puff);
      c.restore();
    }
  }
}

/// The map's particles; [front] = the few faint ones drawn over the fighters.
class AmbientParticles extends Component {
  final AmbientHost host;
  final bool front;
  AmbientParticles(this.host, {required this.front, super.priority});

  String? _key;
  final List<_Swarm> _swarms = [];
  final _fill = Paint();
  final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  // a leaf 2 units long pointing along +x (scaled by the particle's size)
  final _leaf = Path()
    ..moveTo(-1, 0)
    ..quadraticBezierTo(-.1, -.42, 1, 0)
    ..quadraticBezierTo(-.1, .42, -1, 0)
    ..close();

  void _build() {
    _key = host.bgKey;
    _swarms.clear();
    final rng = math.Random(_seed(host.bgKey) + (front ? 7 : 0));
    for (final g in _particlesFor(host.bgKey)) {
      if (g.front == front) _swarms.add(_Swarm(g, rng));
    }
  }

  @override
  void render(Canvas canvas) {
    if (host.bgKey != _key) _build();
    final t = host.ambientT, scroll = host.scroll;
    // past 40 px of side bleed (the wrap band) the swarm repeats one wrap width out, at the same density
    final copies = host.bleedX > 40;
    for (final s in _swarms) {
      _draw(canvas, s, t, scroll);
      if (copies) {
        for (final dx in const [-_Swarm._wrapW, _Swarm._wrapW]) {
          canvas.save();
          canvas.translate(dx, 0);
          _draw(canvas, s, t, scroll);
          canvas.restore();
        }
      }
    }
  }

  void _draw(Canvas c, _Swarm s, double t, double scroll) {
    final g = s.g;
    final span = g.y1 - g.y0;
    for (var i = 0; i < g.n; i++) {
      final color = g.colors[s.col[i]];
      var alpha = s.a[i];
      if (g.look == _Look.glint || g.look == _Look.bubble) {
        // one fade in/out per cycle, at a new spot each cycle (glued to the ground: moves with the scroll)
        final cyc = t * s.blinkW[i] + s.ph[i] / _tau;
        final n = cyc.floorToDouble(), u = cyc - n;
        final x = _wrap(_hash(n * 7.1 + i) * _Swarm._wrapW - scroll * g.par, -40, _Swarm._wrapW);
        final y0 = g.y0 + span * _hash(n * 3.3 + i * 1.7);
        final f = math.sin(u * math.pi);
        if (g.look == _Look.glint) {
          _fill.color = color.withValues(alpha: alpha * f * f);
          final hw = s.r[i] * (.6 + .4 * f);
          c.drawOval(Rect.fromLTRB(x - hw, y0 - .7, x + hw, y0 + .7), _fill);
        } else {
          _stroke
            ..strokeWidth = .8
            ..color = color.withValues(alpha: alpha * f);
          c.drawCircle(Offset(x, y0 - 12 * u), s.r[i] * (.6 + .6 * u), _stroke);
        }
        continue;
      }
      final sway = g.sway * math.sin(t * s.swayW[i] + s.ph[i]);
      final x = _wrap(s.x0[i] + s.vx[i] * t + sway - scroll * g.par, -40, _Swarm._wrapW);
      double y;
      if (s.vy[i] == 0) {
        // drifters bob gently inside their band
        y = s.y0[i] + .45 * g.sway * math.sin(t * s.swayW[i] * .7 + s.ph2[i]);
      } else {
        y = _wrap(s.y0[i] + s.vy[i] * t, g.y0, span);
        // fade in/out over 30 px at the band's edges, so wrapping never pops
        alpha *= math.min(1.0, math.min(y - g.y0, g.y1 - y) / 30).clamp(0.0, 1.0);
      }
      if (s.blinkW[i] > 0) {
        final k = _breath(t, 1 / s.blinkW[i], s.ph2[i]);
        alpha *= g.blinkMin + (1 - g.blinkMin) * k * k;
      }
      if (alpha <= .005) continue;
      final r = s.r[i];
      switch (g.look) {
        case _Look.mote:
          _fill.color = color.withValues(alpha: alpha);
          c.drawCircle(Offset(x, y), r, _fill);
        case _Look.glow:
          _soft(c, s.soft[s.col[i]], x, y, r * 5, r * 5, alpha * .55);
          _fill.color = color.withValues(alpha: alpha);
          c.drawCircle(Offset(x, y), r, _fill);
        case _Look.soft:
          _soft(c, s.soft[s.col[i]], x, y, r * 1.6, r * 1.6, alpha);
        case _Look.wisp:
          _soft(c, s.soft[s.col[i]], x, y, r * 3, r, alpha);
        case _Look.leaf:
          // rocks with its sway and flips (the x scale breathes through 0.3) as it falls
          final rot = s.ph[i] + .7 * math.sin(t * s.swayW[i] + s.ph[i] + 1.2);
          final flip = .3 + .7 * math.cos(t * s.swayW[i] * .8 + s.ph2[i]).abs();
          _fill.color = color.withValues(alpha: alpha);
          c.save();
          c.translate(x, y);
          c.rotate(rot);
          c.scale(r * flip, r);
          c.drawPath(_leaf, _fill);
          c.restore();
        case _Look.streak:
          // slanted with the wind (falls left), length r
          _stroke
            ..strokeWidth = g.front ? 1.3 : 1
            ..color = color.withValues(alpha: alpha);
          c.drawLine(Offset(x, y), Offset(x - r * .24, y + r), _stroke);
        case _Look.glint || _Look.bubble:
          break;
      }
    }
  }

  void _soft(Canvas c, Paint p, double x, double y, double rx, double ry, double alpha) {
    p.color = Color.fromRGBO(0, 0, 0, alpha);
    c.save();
    c.translate(x, y);
    c.scale(rx / _r, ry / _r);
    c.drawCircle(Offset.zero, _r, p);
    c.restore();
  }
}
