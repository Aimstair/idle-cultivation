// What the play screen (`/`: F01 Hub, F02 Train, F10 Battle) shows, and the scripted moves between them.
//
// The sim switches the activity at once; this app-side model only delays what the screen shows, so the
// sim's timing never changes (14-UI-Tutorial §2.2):
//  - retreat: HP falls under the retreat point. A warning beat on Battle (0.9 s: the hero's HP bar pulses
//    red, a soft red vignette, the 傷 "Low HP · retreating" strip, the hero fades into mist), then an ink
//    wash wipes across (0.5 s), the screen swaps to Train (Meditate for a Mortal Body) under the ink, and
//    the ink leaves (0.55 s). 2.15 s in all.
//  - back: HP reaches the resume point and the sim fights again: a short beat on Train (the recovery chip
//    turns gold), then the same wipe the other way back to Battle. 1.45 s.
// Under Reduce Motion the warning holds .7 s still, then the screen swaps with no wipe; the way back swaps
// at once. At high debug speed (time x100) nothing waits.
//
// The boss entrance ([BossIntro]) is the third scripted moment: the battle dims, an ink band rolls in to
// war drums (`stg_boss_intro`), the boss's silhouette resolves, its name plate and 首領 seal stamp in,
// and only then does the fight start. 3.4 s, skippable by a tap after the first second.

import '../core/model.dart';
import '../core/sim.dart';

enum PlayKey { hub, train, battle }

enum PlayFx { retreat, back }

class PlayView {
  // ---- retreat (s)
  static const warn = .9, coverIn = .5, hold = .2, coverOut = .55;
  static const swapRetreat = warn + coverIn, endRetreat = swapRetreat + hold + coverOut; // 1.4, 2.15
  // ---- back to battle (s)
  static const backBeat = .35, backIn = .45, backHold = .15, backOut = .5;
  static const swapBack = backBeat + backIn, endBack = swapBack + backHold + backOut; // .8, 1.45
  // ---- Reduce Motion
  static const stillWarn = .7;

  PlayKey shown = PlayKey.hub;
  PlayFx? fx;
  bool still = false;
  double _t = 0;
  /// Board fixtures: the move held at this time (s).
  double? freezeAt;
  bool _init = false, _retreatFlag = false, _wasRecovering = false, _swapped = false;
  /// Where the retreat went ('train' | 'meditate'): the wipe's seal and line.
  String retreatTo = 'train';

  /// Seconds into the current move.
  double get t => freezeAt ?? _t;

  /// A retreat waits for the resume point (the default routine), or a Routine's battle step waits on it.
  static bool recovering(GameState s) => s.routineReturnToBattle || (s.routineOn && s.routineWait);

  /// The screen the state asks for.
  static PlayKey natural(GameState s, Sim sim) =>
      s.activity == Activity.battle || sim.inDungeon ? PlayKey.battle : s.activity == Activity.train ? PlayKey.train : PlayKey.hub;

  /// What shows now (before the first update: what the state asks for).
  PlayKey key(GameState s, Sim sim) => _init ? shown : natural(s, sim);

  /// The sim retreated this tick (controller, 'retreat' event).
  void onRetreat(String to) {
    _retreatFlag = true;
    retreatTo = to;
  }

  /// The warning beat's clock on Battle (s since the retreat), null when none runs.
  double? get warnT => fx == PlayFx.retreat && t < (still ? stillWarn : swapRetreat) ? t : null;

  /// The back move's beat on Train / Hub (0..1 over its first .35 s, then 1 until the swap), null when none.
  double? get backBeatK => fx == PlayFx.back && t < swapBack ? (t / backBeat).clamp(0.0, 1.0) : null;

  /// The ink wipe: 0..1 while it covers (from the left on a retreat, from the right on the way back), 1..2
  /// while it leaves; null when there is none on screen.
  double? get wipe {
    if (fx == null || still) return null;
    final (start, inS, holdS, outS) =
        fx == PlayFx.retreat ? (warn, coverIn, hold, coverOut) : (backBeat, backIn, backHold, backOut);
    final k = t - start;
    if (k < 0) return null;
    if (k < inS) return k / inS;
    if (k < inS + holdS) return 1;
    final o = (k - inS - holdS) / outS;
    return o >= 1 ? null : 1 + o;
  }

  /// Advances the presentation one frame ([dt] real seconds). [fast]: debug time x100, no moves.
  void update(GameState s, Sim sim, double dt, {required bool fast}) {
    final want = natural(s, sim);
    final rec = recovering(s);
    if (!_init) {
      _init = true;
      shown = want;
      _wasRecovering = rec;
      _retreatFlag = false;
      return;
    }
    final inRetreat = fx == PlayFx.retreat;
    if (fx != null) {
      if (freezeAt == null) _t += dt;
      final swap = still ? (fx == PlayFx.retreat ? stillWarn : 0.0) : (fx == PlayFx.retreat ? swapRetreat : swapBack);
      final end = still ? swap : (fx == PlayFx.retreat ? endRetreat : endBack);
      if (fx == PlayFx.retreat && want == PlayKey.battle && t < swap) {
        fx = null; // back in the fight before the swap (a tap on Battle): nothing to move
        shown = PlayKey.battle;
      } else if (t >= swap && !_swapped) {
        // once, under the ink: a refill that ends meanwhile gets its own way back after this move
        shown = want;
        _swapped = true;
      }
      if (fx != null && t >= end && freezeAt == null) fx = null;
    } else if (want != shown) {
      if (!fast && _retreatFlag && shown == PlayKey.battle) {
        _start(PlayFx.retreat);
      } else if (!fast && _wasRecovering && want == PlayKey.battle) {
        _start(PlayFx.back);
        if (still) shown = want;
      } else {
        shown = want;
      }
    }
    _retreatFlag = false;
    // a recovery that ends while the retreat's move still runs (a fast refill) is remembered, so the way
    // back gets its wipe as soon as the move ends
    _wasRecovering = inRetreat && shown != PlayKey.battle ? (_wasRecovering || rec) : rec;
  }

  void _start(PlayFx f) {
    fx = f;
    _t = 0;
    _swapped = false;
  }

  /// Board fixtures: start [f] from [from] and hold it at [at] s.
  void debugHold(PlayFx f, PlayKey from, double at, {String to = 'train'}) {
    _init = true;
    shown = from;
    fx = f;
    retreatTo = to;
    _t = 0;
    _swapped = false;
    freezeAt = at;
  }
}

/// The boss entrance on Battle (see the top of this file).
class BossIntro {
  // the beats (s): dim + drums from 0, the ink band rolls in .15-.75, the silhouette rises .6-1.8 and
  // resolves into colour 1.7-2.3, the name plate slides in 1.9, the 首領 seal stamps at 2.3 (the gong),
  // hold, the fight starts at 3.0 while everything fades out to 3.4
  static const fight = 3.0, total = 3.4, skippable = 1.0, quickOut = .3;
  static const stamp = 2.3;

  final String boss; // monster id
  final String place; // map or dungeon name
  final bool dungeon;
  /// The sim waits under the intro (a boss that spawned on its own: Auto-Advance, Boss Farm, a dungeon's
  /// last wave). The boss button instead starts the fight when the intro ends ([then]).
  final bool hold;
  final void Function()? then;
  double _t = 0;
  double? freezeAt;
  /// Skipped: the fade-out started at this time.
  double? skippedAt;
  /// The fight started (the boss button's [then] ran, or the held sim was let go).
  bool fired = false;
  BossIntro(this.boss, this.place, {this.dungeon = false, this.hold = false, this.then});

  double get t => freezeAt ?? _t;
  void advance(double dt) {
    if (freezeAt == null) _t += dt;
  }

  /// When the fight starts (the normal end, or a skip's quick fade-out).
  double get fightAt => skippedAt == null ? fight : skippedAt! + quickOut;

  /// 1 while the intro is up, easing to 0 over its fade-out.
  double get presence {
    final s = skippedAt;
    if (s != null) return (1 - (t - s) / quickOut).clamp(0.0, 1.0);
    if (t < fight) return 1;
    return (1 - (t - fight) / (total - fight)).clamp(0.0, 1.0);
  }

  bool get done => freezeAt == null && (skippedAt != null ? t >= skippedAt! + quickOut : t >= total);

  bool get canSkip => t >= skippable && skippedAt == null && t < fight;
}
