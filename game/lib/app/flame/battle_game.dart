// The Battle stage (F10, Flame): the map's 3-layer parallax (780 px tiles at 0.2 / 0.5 / 1x), the hero
// in the left third and the enemy centred on x 302 on the ground line y 406, code animation (idle
// breathing, lunge, cast, hurt, knockback, enter, death fade, run between fights, training bob during a
// retreat), hit / crit / miss numbers, the art VFX from the recipes (vfx/recipe_player.dart), banners
// (art names, boss skills, zone cleared, retreat, death), the 击败 seal and flashes, and boss feedback
// (submerge, shield tint, phase 2, channel, freeze / root holds, stun sparks). Geometry and timings
// follow the ★ Battle · live sim board (design/screens/F10_Battle.dc.html).
//
// Calm by design (an idle game): the far and mid layers drift slowly while you watch, with mist, a
// breathing sky light and a particle preset per map (flame/ambient.dart); screen shake and the stage
// flash are soft. Reduce Motion (F67, AppPrefs) stops the drift, the ambient clock and the idle
// breathing, and drops the shake and the flash; it is read every frame, so toggling applies live.
//
// One game per controller, kept alive across visits (`BattleGame.of(g)`): it subscribes to the sim's
// battle events while mounted and resyncs with the sim when it is shown again.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/animation.dart' show Curves;
import 'package:flutter/painting.dart';
import '../../core/data.dart';
import '../../core/model.dart';
import '../../core/sim.dart';
import '../controller.dart';
import '../services/prefs.dart';
import '../ui/kit/hero_image.dart';
import '../ui/vm/hero_look.dart';
import 'ambient.dart';
import 'vfx/recipe_player.dart';

const stageGround = 406.0, enemyCx = 302.0;

/// The idle drift of the parallax (px/s at 1x): far 0.2x = 1.4 px/s, mid 0.5x = 3.5 px/s, near (the
/// ground the fighters stand on) none.
const _driftRate = 7.0;

/// Reduce Motion (F67).
bool get _still => AppPrefs.i.reduceMotion;

/// Text the stage shows, filled in by the Battle screen from the ARB strings (the game has no context).
class StageText {
  String Function(String zone) zoneCleared = (z) => '$z cleared!';
  String Function(String boss) bossAwakens = (b) => '$b awakens!';
  String Function(String boss) bossRises = (b) => '$b rises!';
  String retreat = 'Retreat · Train to full';
  String retreatRest = 'Retreat · Rest to full'; // before QC 1 the hero recovers by meditating
  String Function(String zone, int wins) defeated = (z, w) => 'Defeated · $z back to 0/$w';
  String defeatedBoss = 'Defeated';
  String miss = 'Miss', dodge = 'Dodge', rooted = 'Rooted', frozen = 'Frozen', stunned = 'Stunned', burning = 'Burn', poison = 'Poison';
  String submerges = 'Submerges…', emerges = 'Emerges · Freeze!', phase2 = 'Phase 2', shieldBroken = 'Shield broken!', interrupted = 'Interrupted!';
  String enraged = 'Enraged!';
  String Function(String skill, String? status) bossSkill = (s, st) => st == null ? s : '$s · $st';
  String Function(String skill) channel = (s) => '$s…';
  String Function(String stones) stones = (s) => '+$s stones';
  String Function(int wave) wave = (w) => 'Wave $w';
  String elite = 'Elite!', miniBoss = 'Mini-boss!', dungeonBoss = 'Boss!';
  String Function(String status) statusName = (s) => s;
}

class BattleGame extends FlameGame implements AmbientHost {
  final GameController g;
  BattleGame._(this.g) {
    // session counters live as long as the controller (cheap: they only count)
    g.battleEvents.stream.listen((e) {
      if (e.type == 'kill') sessionKills++;
    });
  }
  static final _games = Expando<BattleGame>();
  static BattleGame of(GameController g) => _games[g] ??= BattleGame._(g);

  /// The worn aura's glow around the hero, null for the realm aura; the worn sword trail's slash
  /// colour (05-Monetization cosmetics; sim/cosmetics.dart).
  Color? get auraColor {
    final a = g.sim.wornAura;
    final c = a == defaultAura ? null : cosmeticById(a)?.colors;
    return c == null || c.length < 2 ? null : Color(c[1]);
  }

  Color get trailColor {
    final c = cosmeticById(g.sim.wornTrail)?.colors;
    return c == null || c.isEmpty ? const Color(0xFFFFE7A0) : Color(c.last);
  }

  final text = StageText();
  int sessionKills = 0;
  /// The current enemy's on-stage box (for the enemy nameplate), null between fights.
  Rect? enemyBox;
  /// Set by the screen: called when a first boss clear should open the F16 storyboard.
  void Function(Map<String, dynamic> d)? onBossDefeated;

  final _chars = Images(prefix: 'assets/m1/chars/');
  final _ui = Images(prefix: 'assets/m1/ui/');
  final _bgs = Images(prefix: 'assets/m1/bg/battle/');
  final vfx = VfxLibrary();
  late final VfxPlayer player;
  final List<_Parallax> _layers = [];
  String _bg = '';
  late final HeroSprite hero;
  HeroLook? _heroLook;
  EnemySprite? enemy;
  StreamSubscription<SimEvent>? _sub;
  @override
  double scroll = 0;
  double scrollTarget = 0;
  /// The idle parallax drift and the ambient clock; both stop under Reduce Motion (no jump on resume).
  double drift = 0;
  @override
  double ambientT = 0;
  @override
  String get bgKey => _bg;
  double _shake = 0, _shakeAmp = 0;
  final _rng = math.Random();
  double _lastDeath = -10;
  double _clock = 0;
  late final _Flash _flash;

  Sim get sim => g.sim;

  @override
  Color backgroundColor() => const Color(0xFF0E1626);

  String get _wantBg {
    final run = sim.dungeonRun;
    if (run != null) return dungeonById(run.id).bg;
    return sim.curMap.bg;
  }

  Future<void> _loadBg() async {
    final bg = _wantBg;
    if (bg == _bg) return;
    _bg = bg;
    for (final l in _layers) {
      l.removeFromParent();
    }
    _layers.clear();
    // fixed slots, so the ambient layers sit between them (onLoad) even when a layer is missing
    for (final (name, speed, pri) in [('far', 0.2, -40), ('mid', 0.5, -30), ('near', 1.0, -20)]) {
      try {
        final img = await _bgs.load('${bg}_$name.webp');
        final l = _Parallax(img, speed, this, priority: pri);
        _layers.add(l);
        add(l);
      } catch (_) {
        // dun03 has no far/near layer: the stage shows the layers that exist
      }
    }
  }

  @override
  Future<void> onLoad() async {
    await _loadBg();
    // ambient: horizon mist + sky light (far | mid), ground haze (mid | near), particles behind the
    // fighters (over the ground, under their shadows) and a faint few in front (under the VFX)
    add(AmbientMist(this, low: false, priority: -35));
    add(AmbientMist(this, low: true, priority: -25));
    add(AmbientParticles(this, front: false, priority: -15));
    add(AmbientParticles(this, front: true, priority: 30));
    add(_Shadow(const Offset(34, stageGround - 6), 104, -10));
    final look = heroLook(sim, 'battle');
    hero = HeroSprite(await HeroDye.image(look.plain, look.dye), _heroBox(look));
    _heroLook = look;
    await _loadSword();
    add(hero);
    await vfx.load([for (final a in arts.values) if (!a.m2) a.id]);
    player = VfxPlayer(vfx, anchor, (px) {
      _shake = .12;
      _shakeAmp = px * .5; // calm pass: half the recipe's shake
    });
    add(player);
    _flash = _Flash();
    add(_flash);
  }

  @override
  void onMount() {
    super.onMount();
    _sub?.cancel();
    _sub = g.battleEvents.stream.listen(_on);
    _resync();
  }

  @override
  void onRemove() {
    _sub?.cancel();
    _sub = null;
    super.onRemove();
  }

  /// Back on screen: match the sim (map, current enemy) without replaying what happened meanwhile.
  void _resync() {
    if (!isLoaded) return;
    _loadBg();
    _loadHero().then((_) => _loadSword());
    player.clear();
    children.whereType<_Float>().toList().forEach((c) => c.removeFromParent());
    final e = sim.enemy;
    if (e == null) {
      enemy?.removeFromParent();
      enemy = null;
      enemyBox = null;
    } else if (enemy?.e != e) {
      _spawn(e, instant: true);
    }
  }

  /// The board's 118 x 170 cutout box of the official battle sprite (trimmed to alpha); another robe's
  /// battle sprite stands on the same feet line (vm/hero_look.dart heroFit).
  Rect _heroBox(HeroLook look) {
    final female = g.state.female;
    final ref = boardSprite(female, 'battle');
    final box = female ? const Rect.fromLTWH(26.8, 242.2, 117.2, 163.4) : const Rect.fromLTWH(26, 240.1, 118, 163.9);
    return heroFit(look.sprite, ref, box);
  }

  /// The realm robe and dye change between visits (breakthrough, F35, F63): reload the hero sprite.
  Future<void> _loadHero() async {
    final look = heroLook(sim, 'battle');
    if (look == _heroLook) return;
    _heroLook = look;
    final img = await HeroDye.image(look.plain, look.dye);
    if (_heroLook != look) return;
    hero
      ..img = img
      ..box = _heroBox(look);
    await _loadSword();
  }

  String? _swordIcon;

  /// An empty-grip battle sprite (every robe but the official one) holds the equipped sword's item art.
  Future<void> _loadSword() async {
    final look = _heroLook;
    if (look == null || !holdsCodeSword(look.sprite)) {
      hero.sword = null;
      _swordIcon = null;
      return;
    }
    final uid = g.state.equipped[ItemKind.sword.name];
    final it = uid == null ? null : sim.itemByUid(uid);
    final icon = it?.def.icon ?? 'items/swords/jian_t1_iron';
    hero.grip = swordGrip(g.state.female);
    if (icon == _swordIcon && hero.sword != null) return;
    _swordIcon = icon;
    final i = icon.lastIndexOf('/');
    try {
      hero.sword = await _ui.load('${icon.substring(0, i)}/2.0x/${icon.substring(i + 1)}.webp');
    } catch (_) {
      hero.sword = null;
    }
  }

  /// Recipe anchors (VFX-BRIEF: hero box x 26-144, sword hand (128, 300), centre (85, 320)).
  Offset anchor(String name) {
    final b = enemyBox ?? const Rect.fromLTWH(enemyCx - 50, stageGround - 100, 100, 100);
    switch (name) {
      case 'hero.hand':
        return Offset(128 + hero.dx, 300);
      case 'hero.center':
        return Offset(85 + hero.dx, 320);
      case 'hero.feet':
        return Offset(85 + hero.dx, stageGround);
      case 'enemy.center':
        return b.center;
      case 'enemy.feet':
        return Offset(b.center.dx, stageGround);
      case 'enemy.top':
        return Offset(b.center.dx, b.top);
      case 'enemySide.center':
        return const Offset(290, 330);
      default:
        return const Offset(195, 300);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    if (!_still) {
      drift += _driftRate * dt;
      ambientT += dt;
    }
    if (_wantBg != _bg) _loadBg();
    if (scroll < scrollTarget) scroll = math.min(scrollTarget, scroll + 150 * dt / 1.1);
    final s = g.state;
    final retreating = s.activity != Activity.battle;
    hero.mode = retreating ? HeroMode.train : (scroll < scrollTarget - .5 ? HeroMode.run : HeroMode.idle);
    if (retreating && enemy != null && enemy!.dieT < 0) enemy!.die();
    final e = enemy;
    if (e != null && e.e == sim.enemy) {
      final en = e.e;
      e.submerged = (en.v['sub'] ?? 0) > 0;
      e.shield = en.shield > 0;
      e.frozen = (en.st['freeze'] ?? 0) > 0;
      e.stunned = (en.st['stun'] ?? 0) > 0;
      e.enraged = sim.enraged;
    }
    if (_shake > 0) _shake -= dt;
  }

  @override
  void render(Canvas canvas) {
    if (_shake > 0 && !_still) {
      // eases out over its 0.12 s instead of jittering at full strength to the end
      final amp = _shakeAmp * (_shake / .12);
      canvas.save();
      canvas.translate((_rng.nextDouble() - .5) * 2 * amp, (_rng.nextDouble() - .5) * 2 * amp);
      super.render(canvas);
      canvas.restore();
    } else {
      super.render(canvas);
    }
  }

  void _spawn(Enemy e, {bool instant = false}) {
    final key = '${e.def.sprite}.webp';
    if (!_chars.containsKey(key)) {
      _chars.load(key).then((_) {
        if (sim.enemy == e) _spawn(e, instant: instant);
      }).catchError((Object _) {});
      return;
    }
    enemy?.removeFromParent();
    final img = _chars.fromCache(key);
    final h = e.def.height;
    final w = h * img.width / img.height;
    final x = math.min(388 - w, enemyCx - w / 2);
    final box = Rect.fromLTWH(x, stageGround - h, w, h);
    final c = EnemySprite(img, box, e, instant: instant);
    enemy = c;
    enemyBox = box;
    add(c);
  }

  void _float(String text, Offset at, _FloatKind kind, {double delay = 0}) => add(_Float(text, at, kind, delay: delay));

  /// A banner centred on [x] (kept on screen).
  void banner(String text, double x, double y, {bool boss = false, double size = 15}) =>
      add(_Float(text, Offset(x, y), boss ? _FloatKind.bannerBoss : _FloatKind.bannerArt, size: size));

  String _num(double v) {
    if (v >= 1e6) return '${(v / 1e6).toStringAsFixed(1)}M';
    if (v >= 1e4) return '${(v / 1e3).toStringAsFixed(1)}K';
    return v.round().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');
  }

  String _statusLabel(String? st) => switch (st) {
        'slow' => 'Slow',
        'stun' => 'Stun',
        'bleed' => 'Bleed',
        'freeze' => 'Freeze',
        'poison' => 'Poison',
        _ => '',
      };

  void _on(SimEvent ev) {
    if (!isLoaded) return;
    final d = ev.d;
    final e = enemy;
    switch (ev.type) {
      case 'spawn':
        final en = d['enemy'] as Enemy;
        _spawn(en);
        if (en.boss) banner(text.bossRises(en.def.name), 300, 190, boss: true);
        if (en.elite) banner(text.elite, 300, 190, boss: true);
      case 'hit':
        if (d['byPlayer'] == true) {
          _playerHit(d, e);
        } else {
          e?.attack();
          if (d['dodged'] == true) {
            _float(text.dodge, const Offset(64, 206), _FloatKind.muted);
          } else {
            hero.hurt();
            _float('−${_num(d['amount'] as double)}', Offset(64 + _rng.nextDouble() * 20 - 10, 206), _FloatKind.taken);
            if (d['poison'] == true) _float(text.poison, const Offset(40, 236), _FloatKind.status);
            final st = d['status'] as String?;
            if (st != null) _float(text.statusName(st), const Offset(52, 236), _FloatKind.status);
          }
        }
      case 'kill':
        final en = d['enemy'] as Enemy;
        if (e != null) {
          e.die();
          final st = d['stones'] as double;
          if (st > 0) {
            final b = e.box;
            _float(text.stones(st >= 10 ? st.toStringAsFixed(0) : st.toStringAsFixed(1)), Offset(b.center.dx - 30, b.top + b.height * .4), _FloatKind.gold);
          }
        }
        enemy = null;
        enemyBox = null;
        scrollTarget += 150;
        if (en.boss && sim.dungeonRun == null) {
          add(_Seal());
          _flash.flash();
        }
      case 'phase2':
        final mech = e?.e.def.mech;
        if (mech != null && mech.p2Submerge) {
          banner(text.submerges, 300, 190, boss: true);
        } else if (mech != null && mech.p2Enrage) {
          banner(text.enraged, 300, 190, boss: true);
        } else {
          banner(text.phase2, 300, 190, boss: true);
        }
      case 'bossSkill':
        final name = d['name'] as String;
        if (name == 'Emerge') {
          banner(text.emerges, 300, 190, boss: true);
        } else if (name == 'Summon' || name == 'Burst') {
          banner(text.bossSkill(name, null), 300, 190, boss: true);
        } else {
          final st = d['status'] as String?;
          banner(text.bossSkill(name, st == null ? null : _statusLabel(st)), 300, 190, boss: true);
          _flash.flash(.18);
          hero.hurt();
        }
      case 'bossChannel':
        banner(text.channel(d['name'] as String), 300, 190, boss: true);
      case 'interrupt':
        banner(text.interrupted, 300, 190);
      case 'shieldBroken':
        banner(text.shieldBroken, 300, 190);
      case 'enrage':
        if (e?.e.boss == true) banner(text.enraged, 300, 190, boss: true);
      case 'zoneCleared':
        final m = maps[mapIndexById(d['map'] as String)];
        final z = d['zone'] as int;
        if (z < 2) {
          banner(text.zoneCleared(m.zones[z].name), 195, 150);
        } else {
          banner(text.bossAwakens(monsters[m.boss]!.name), 195, 150, boss: true);
        }
      case 'zoneReset':
        _lastDeath = _clock;
        hero.hurt();
        _flash.flash(.25, true);
        banner(text.defeated(d['name'] as String, winsToClear), 195, 176, boss: true, size: 16);
      case 'bossLost':
        _lastDeath = _clock;
        banner(text.defeatedBoss, 195, 176, boss: true, size: 16);
      case 'retreat':
        e?.die();
        enemy = null;
        enemyBox = null;
        if (_clock - _lastDeath > .5) banner(d['to'] == 'meditate' ? text.retreatRest : text.retreat, 85, 176, boss: true);
      case 'dungeonWave':
        final k = d['kind'] as String;
        banner(k == 'boss' ? text.dungeonBoss : k == 'miniboss' ? text.miniBoss : k == 'elite' ? text.elite : text.wave(d['wave'] as int), 195, 150,
            boss: k != 'wave');
      case 'travel':
        _resync();
      case 'bossDefeated':
        if (d['first'] == true && sim.dungeonRun == null) onBossDefeated?.call(d);
    }
  }

  void _playerHit(Map<String, dynamic> d, EnemySprite? e) {
    final art = d['art'] as String?;
    final support = d['support'] as String?;
    if (art != null) {
      hero.cast();
      banner(arts[art]?.name ?? art, 85, 176);
      final en = e?.e;
      bool Function()? alive;
      if (support == 'shield') alive = () => sim.cr.shield > 0;
      if (support == 'defBuff') alive = () => (sim.cr.pst['defBuff'] ?? 0) > 0;
      if (d['status'] == 'poison' && en != null) alive = () => sim.enemy == en && (en.st['pmist'] ?? 0) > 0;
      final status = d['status'] as String?;
      player.play(art, status: status, loopAlive: alive, holdAlive: en == null ? null : () => sim.enemy == en && (en.st['root'] ?? 0) > 0);
    } else {
      hero.lunge();
    }
    if (support != null || e == null) return;
    final delay = art != null && player.has(art) ? player.hitAt(art) / 1000 : 0.12;
    final b = e.box;
    final top = Offset(b.center.dx - 24 + _rng.nextDouble() * 20 - 10, b.top - 8 + _rng.nextDouble() * 12 - 6);
    if (d['miss'] == true) {
      _float(text.miss, Offset(b.center.dx - 20, b.top + 10), _FloatKind.muted, delay: delay);
      return;
    }
    if (d['dodged'] == true) {
      _float(text.dodge, Offset(b.center.dx - 22, b.top + 10), _FloatKind.muted, delay: delay);
      return;
    }
    final amt = d['amount'] as double;
    if (amt <= 0) return;
    final crit = d['crit'] == true;
    _float(crit ? '${_num(amt)}!' : _num(amt), top, crit ? _FloatKind.crit : _FloatKind.normal, delay: delay);
    Future.delayed(Duration(milliseconds: (delay * 1000).round()), () => e.hit());
    if (art == null && crit) add(_Slash(b.center));
    final st = d['status'] as String?;
    if (st != null) {
      final label = switch (st) { 'root' => text.rooted, 'freeze' => text.frozen, 'stun' => text.stunned, 'burn' => text.burning, _ => text.statusName(st) };
      _float(label, Offset(b.center.dx - 22, b.top + b.height * .6), _FloatKind.status, delay: delay + .1);
    }
  }
}

// ------------------------------------------------------------------ components

class _Parallax extends PositionComponent {
  final ui.Image img;
  final double speed;
  final BattleGame stage;
  late final Rect _src = Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
  final _paint = Paint()..filterQuality = FilterQuality.medium;
  _Parallax(this.img, this.speed, this.stage, {super.priority}) : super(size: Vector2(390, 560));
  @override
  void render(Canvas canvas) {
    final c = canvas;
    // the near layer is the ground under the fighters: it only moves with the walk between fights
    final idle = speed < 1 ? stage.drift : 0.0;
    final off = -((stage.scroll + idle) * speed) % 780;
    for (var x = off - 780; x <= off + 780; x += 780) {
      if (x > 390 || x + 780 < 0) continue;
      c.drawImageRect(img, _src, Rect.fromLTWH(x, 0, 780, 560), _paint);
    }
  }
}

class _Shadow extends PositionComponent {
  final double w;
  _Shadow(Offset at, this.w, int pri) : super(position: Vector2(at.dx, at.dy), priority: pri);
  @override
  void render(Canvas canvas) {
    final c = canvas;
    final p = Paint()..shader = ui.Gradient.radial(Offset(w / 2, 6), w / 2, [const Color(0x8C140820), const Color(0x00140820)]);
    c.save();
    c.translate(w / 2, 6);
    c.scale(1, 12 / w);
    c.translate(-w / 2, -6);
    c.drawCircle(Offset(w / 2, 6), w / 2, p);
    c.restore();
  }
}

enum HeroMode { idle, run, train }

void _drawSprite(Canvas c, ui.Image img, Rect dst, {ColorFilter? filter, double opacity = 1}) {
  final p = Paint()
    ..filterQuality = FilterQuality.medium
    ..color = Color.fromRGBO(255, 255, 255, opacity.clamp(0.0, 1.0));
  if (filter != null) p.colorFilter = filter;
  c.drawImageRect(img, Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()), dst, p);
}

/// CSS `filter: brightness(2.6) saturate(0)` flash for hits.
const _hitFlash = ColorFilter.matrix(<double>[
  .55, 1.85, .2, 0, 0, .55, 1.85, .2, 0, 0, .55, 1.85, .2, 0, 0, 0, 0, 0, 1, 0,
]);

ColorFilter _saturate(double s) => ColorFilter.matrix(<double>[
      .213 + .787 * s, .715 - .715 * s, .072 - .072 * s, 0, 0,
      .213 - .213 * s, .715 + .285 * s, .072 - .072 * s, 0, 0,
      .213 - .213 * s, .715 - .715 * s, .072 + .928 * s, 0, 0,
      0, 0, 0, 1, 0,
    ]);

class HeroSprite extends PositionComponent {
  ui.Image img;
  /// Where the sprite stands: its feet on the box's bottom, centred, the box's height (any width).
  Rect box;
  /// The equipped sword's item art held in an empty-grip sprite (vm/hero_look.dart holdsCodeSword).
  ui.Image? sword;
  ({double x, double y, double angle}) grip = (x: .223, y: .402, angle: 12.0);
  double t = 0, lungeT = 1, hurtT = 1, castT = 1;
  double dx = 0;
  HeroMode mode = HeroMode.idle;
  // the M1 sprite is trimmed to alpha: the board's 118 x 170 cutout box becomes [box] (BattleGame._heroBox)
  HeroSprite(this.img, this.box) : super(priority: 4);
  void lunge() => lungeT = 0;
  void hurt() => hurtT = 0;
  void cast() => castT = 0;

  @override
  void update(double dt) {
    t += dt;
    lungeT = math.min(1, lungeT + dt / .42);
    hurtT = math.min(1, hurtT + dt / .3);
    castT = math.min(1, castT + dt / .5);
  }

  @override
  void render(Canvas canvas) {
    final c = canvas;
    double x = 0, y = 0, rot = 0, sy = 1;
    if (lungeT < 1) {
      // lungeA: 0 -> -10 (22%) -> +56 (50%) -> 0, with a small tilt
      final k = lungeT, e = Curves.easeOut.transform;
      x = k < .22 ? -10 * e(k / .22) : k < .5 ? -10 + 66 * e((k - .22) / .28) : 56 * (1 - e((k - .5) / .5));
      rot = (k < .22 ? -4 * (k / .22) : k < .5 ? -4 + 9 * ((k - .22) / .28) : 5 * (1 - (k - .5) / .5)) * math.pi / 180;
    }
    if (castT < 1) y -= 10 * math.sin(castT * math.pi);
    if (hurtT < 1) x -= 8 * (1 - hurtT) * (hurtT < .15 ? hurtT / .15 : 1);
    final still = _still;
    switch (mode) {
      case HeroMode.idle:
        if (!still) sy = 1 + .025 * (1 - math.cos(t * math.pi * 2 / 2.2)) / 2;
      case HeroMode.run:
        y -= 4 * (1 - math.cos(t * math.pi * 2 / .26)) / 2;
        rot += (2 - 3 * (1 - math.cos(t * math.pi * 2 / .26)) / 2) * math.pi / 180;
      case HeroMode.train:
        final w = still ? 0.0 : (1 - math.cos(t * math.pi * 2 / .9)) / 2;
        y -= 3 * w;
        sy = 1 + .03 * w;
    }
    dx = x;
    c.save();
    c.translate(box.center.dx + x, box.bottom + y);
    c.rotate(rot);
    c.scale(1, sy);
    final w = box.height * img.width / img.height; // the sprite's own aspect (the box may be wider)
    final dst = Rect.fromLTWH(-w / 2, -box.height, w, box.height);
    if (castT < .7) {
      // castA: drop-shadow(0 0 14px #FFE7A0) brightness(1.3)
      final a = math.sin(castT / .7 * math.pi);
      c.saveLayer(dst.inflate(20), Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: 7, sigmaY: 7));
      _drawSprite(c, img, dst, filter: const ColorFilter.mode(Color(0xFFFFE7A0), BlendMode.srcIn), opacity: a);
      c.restore();
    }
    final aura = (findGame() as BattleGame?)?.auraColor;
    if (aura != null) {
      // the worn aura: a soft glow in its colour, breathing (4 s)
      c.saveLayer(dst.inflate(24), Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8));
      _drawSprite(c, img, dst, filter: ColorFilter.mode(aura, BlendMode.srcIn), opacity: still ? .7 : .55 + .3 * (1 - math.cos(t * math.pi * 2 / 4)) / 2);
      c.restore();
    }
    final filter = hurtT < .3 ? _hitFlash : mode == HeroMode.train ? _saturate(.8) : null;
    _drawSprite(c, img, dst, filter: filter);
    final sw = sword;
    if (sw != null) {
      // the item icon is drawn diagonally (hilt bottom-left, ~(.24, .74)): turn its blade to the grip's
      // angle and put the hilt in the fist; about 0.7 of the sprite's width from fist to tip
      final s = dst.width * .8;
      c.save();
      c.translate(dst.left + grip.x * dst.width, dst.top + grip.y * dst.height);
      c.rotate((grip.angle + 45) * math.pi / 180);
      _drawSprite(c, sw, Rect.fromLTWH(-.24 * s, -.74 * s, s, s), filter: filter);
      c.restore();
    }
    c.restore();
  }
}

class EnemySprite extends PositionComponent {
  final ui.Image img;
  final Rect box;
  final Enemy e;
  double t = 0, enterT, hitT = 1, atkT = 1, dieT = -1, sub = 0;
  bool submerged = false, shield = false, frozen = false, stunned = false, enraged = false;
  EnemySprite(this.img, this.box, this.e, {bool instant = false})
      : enterT = instant ? 1 : 0,
        super(priority: 3);
  void hit() => hitT = 0;
  void attack() => atkT = 0;
  void die() {
    if (dieT < 0) dieT = 0;
  }

  @override
  void update(double dt) {
    t += dt;
    enterT = math.min(1, enterT + dt / .5);
    hitT = math.min(1, hitT + dt / .28);
    atkT = math.min(1, atkT + dt / .42);
    sub = (sub + (submerged ? dt : -dt) / .3).clamp(0.0, 1.0);
    if (dieT >= 0) {
      dieT += dt / .55;
      if (dieT >= 1) removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final c = canvas;
    final ke = 1 - math.pow(1 - enterT, 2).toDouble();
    var x = 150 * (1 - ke);
    if (hitT < 1) x += 10 * (1 - hitT) * (hitT < .15 ? hitT / .15 : 1);
    if (atkT < 1) {
      final k = atkT;
      x += k < .22 ? 8 * (k / .22) : k < .5 ? 8 - 56 * ((k - .22) / .28) : -48 * (1 - (k - .5) / .5);
    }
    var op = ke;
    var y = 0.0, sc = 1.0;
    if (dieT >= 0) {
      op *= 1 - dieT;
      y += 12 * dieT;
      sc = 1 - .1 * dieT;
    }
    op *= 1 - .78 * sub;
    y += 18 * sub;
    final still = _still;
    final sy = still ? 1.0 : 1 + .025 * (1 - math.cos(t * math.pi * 2 / 1.8)) / 2;
    // ground shadow (`.shadow`: 76% of the sprite width at y 400)
    final sw = box.width * .76;
    c.save();
    c.translate(box.left + box.width * .12 + x, stageGround - 6);
    c.scale(1, 12 / sw);
    c.drawCircle(Offset(sw / 2, sw / 2), sw / 2, Paint()
      ..shader = ui.Gradient.radial(Offset(sw / 2, sw / 2), sw / 2, [Color.fromRGBO(20, 8, 30, .55 * op), const Color(0x00140820)]));
    c.restore();
    c.save();
    c.translate(box.center.dx + x, box.bottom + y);
    c.scale(sc, sc * sy);
    final dst = Rect.fromLTWH(-box.width / 2, -box.height, box.width, box.height);
    ColorFilter? f;
    if (hitT < .3 || (dieT >= 0 && dieT < .3)) {
      f = _hitFlash;
    } else if (frozen) {
      f = const ColorFilter.mode(Color(0x66C8F4FF), BlendMode.srcATop);
    } else if (shield) {
      f = const ColorFilter.mode(Color(0x4D9AF6FF), BlendMode.srcATop);
    } else if (enraged) {
      f = ColorFilter.mode(Color.fromRGBO(240, 60, 40, still ? .24 : .18 + .12 * math.sin(t * 6)), BlendMode.srcATop);
    }
    _drawSprite(c, img, dst, filter: f, opacity: op);
    c.restore();
    if (stunned && dieT < 0) {
      // a small ring of sparks orbiting the head (Lightning Spear / Mountain Fist Stun)
      final p = Paint()..color = const Color(0xFFFFF2A0);
      for (var i = 0; i < 5; i++) {
        final a = (still ? 0 : t * 5) + i * math.pi * 2 / 5;
        c.drawCircle(Offset(box.center.dx + x + 22 * math.cos(a), box.top + 6 + 7 * math.sin(a)), 2.6, p);
      }
    }
  }
}

enum _FloatKind { normal, crit, taken, gold, muted, status, bannerArt, bannerBoss }

/// Damage numbers (`.dmg` n/c/t/g/m with popA / critA) and banners (`.banner.art` / `.boss`, bannerA).
class _Float extends PositionComponent {
  final String text;
  final Offset at;
  final _FloatKind kind;
  final double delay;
  double life = 0;
  late final TextPainter _stroke, _fill;
  late final double _dur;
  _Float(this.text, this.at, this.kind, {this.delay = 0, double size = 15}) : super(priority: 50) {
    final banner = kind == _FloatKind.bannerArt || kind == _FloatKind.bannerBoss;
    final fs = switch (kind) {
      _FloatKind.normal => 22.0,
      _FloatKind.crit => 32.0,
      _FloatKind.taken => 20.0,
      _FloatKind.gold || _FloatKind.muted || _FloatKind.status => 16.0,
      _ => size,
    };
    final color = switch (kind) {
      _FloatKind.normal => const Color(0xFFFFFFFF),
      _FloatKind.crit => const Color(0xFFFFD45A),
      _FloatKind.taken => const Color(0xFFFF6A52),
      _FloatKind.gold => const Color(0xFFFFE7A0),
      _FloatKind.muted => const Color(0xFFC9D2E4),
      _FloatKind.status => const Color(0xFF9BE07C),
      _FloatKind.bannerArt => const Color(0xFF2A1008),
      _FloatKind.bannerBoss => const Color(0xFFFFFFFF),
    };
    final style = TextStyle(fontFamily: 'Baloo2', fontSize: fs, fontWeight: FontWeight.w800, height: 1);
    _stroke = TextPainter(
        text: TextSpan(text: text, style: style.copyWith(foreground: Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0xFF2A1008))),
        textDirection: TextDirection.ltr)
      ..layout();
    _fill = TextPainter(text: TextSpan(text: text, style: style.copyWith(color: color)), textDirection: TextDirection.ltr)..layout();
    _dur = banner ? 1.2 : kind == _FloatKind.crit ? 1.1 : .95;
  }

  bool get _banner => kind == _FloatKind.bannerArt || kind == _FloatKind.bannerBoss;

  @override
  void update(double dt) {
    life += dt;
    if (life - delay >= _dur) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final c = canvas;
    final k = (life - delay) / _dur;
    if (k < 0) return;
    double a, s, dy = 0, rot = 0;
    if (_banner) {
      // bannerA: scale .6 -> 1.08 (15%) -> 1 (25%), hold to 80%, rise 16 px and fade
      a = k < .15 ? k / .15 : k > .8 ? (1 - k) / .2 : 1;
      s = k < .15 ? .6 + .48 * k / .15 : k < .25 ? 1.08 - .08 * (k - .15) / .1 : 1;
      dy = k < .15 ? 10 * (1 - k / .15) : k > .8 ? -16 * (k - .8) / .2 : 0;
      final w = _fill.width + 20, h = _fill.height + 5;
      final cx = at.dx.clamp(w / 2 + 6, 384 - w / 2);
      c.save();
      c.translate(cx, at.dy + dy);
      c.scale(s);
      c.saveLayer(null, Paint()..color = Color.fromRGBO(255, 255, 255, a.clamp(0.0, 1.0)));
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(-w / 2, -h / 2, w, h), const Radius.circular(10));
      final grad = kind == _FloatKind.bannerArt ? [const Color(0xFFFFF6C8), const Color(0xFFE8B657)] : [const Color(0xFFFF9A7A), const Color(0xFFC21E10)];
      c.drawRRect(r, Paint()..shader = ui.Gradient.linear(Offset(0, -h / 2), Offset(0, h / 2), grad));
      c.drawRRect(r, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = const Color(0xFF2A1008));
      if (kind == _FloatKind.bannerBoss) _stroke.paint(c, Offset(-_fill.width / 2, -_fill.height / 2 + 1));
      _fill.paint(c, Offset(-_fill.width / 2, -_fill.height / 2 + 1));
      c.restore();
      c.restore();
      return;
    }
    if (kind == _FloatKind.crit) {
      // critA: scale .4 -> 1.45 (12%) -> 1 (26%), rotate -8 -> 3 -> 0, rise 40 px after 78%
      a = k < .12 ? k / .12 : k > .78 ? (1 - k) / .22 : 1;
      s = k < .12 ? .4 + 1.05 * k / .12 : k < .26 ? 1.45 - .45 * (k - .12) / .14 : 1;
      rot = (k < .12 ? -8 + 11 * k / .12 : k < .26 ? 3 * (1 - (k - .12) / .14) : 0) * math.pi / 180;
      dy = k > .26 ? -40 * (k - .26) / .74 : 0;
    } else {
      // popA: from 8 px below at .5, pop to 1.18 (14%), settle (28%), rise 44 px
      a = k < .14 ? k / .14 : k > .75 ? (1 - k) / .25 : 1;
      s = k < .14 ? .5 + .68 * k / .14 : k < .28 ? 1.18 - .18 * (k - .14) / .14 : 1;
      dy = k < .14 ? 8 * (1 - k / .14) : -44 * (k - .14) / .86;
    }
    c.save();
    c.translate(at.dx, at.dy + dy);
    c.rotate(rot);
    c.scale(s);
    c.saveLayer(null, Paint()..color = Color.fromRGBO(255, 255, 255, a.clamp(0.0, 1.0)));
    _stroke.paint(c, Offset.zero);
    _fill.paint(c, Offset.zero);
    c.restore();
    c.restore();
  }
}

/// The kit slash on a normal crit (`.slash`, 170 x 85, slashA).
class _Slash extends PositionComponent {
  final Offset at;
  double t = 0;
  _Slash(this.at) : super(priority: 45);
  @override
  void update(double dt) {
    t += dt / .45;
    if (t >= 1) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final c = canvas;
    final g = findGame() as BattleGame?;
    final img = g?.vfx.image(kitAsset('fx_slash'));
    if (img == null) return;
    final double s = t < .25 ? .5 + .6 * t / .25 : 1.1 + .15 * (t - .25) / .75;
    final double a = t < .25 ? t / .25 : 1 - (t - .25) / .75;
    final double rot = (t < .25 ? -20 * (1 - t / .25) : 6 * (t - .25) / .75) * math.pi / 180;
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(rot);
    c.scale(s);
    _drawSprite(c, img, const Rect.fromLTWH(-85, -42, 170, 85), filter: ColorFilter.mode(g?.trailColor ?? const Color(0xFFFFE7A0), BlendMode.modulate), opacity: a); // the worn sword trail
    c.restore();
  }
}

/// The 击败 seal over the stage when a boss falls (`.seal` 150 px, sealA: scale 2.6 -> .94 -> 1, -14 -> -8 deg).
class _Seal extends PositionComponent {
  double t = 0;
  late final TextPainter _glyph = TextPainter(
      text: const TextSpan(text: '击\n败', style: TextStyle(fontFamily: 'MaShanZheng', fontSize: 62, height: .9, color: Color(0xFFFFE7A0))),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr)
    ..layout();
  _Seal() : super(priority: 60);
  @override
  void update(double dt) {
    t += dt / 1.9;
    if (t >= 1) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final c = canvas;
    final double s = t < .16 ? 2.6 - 1.66 * t / .16 : t < .24 ? .94 + .06 * (t - .16) / .08 : 1;
    final double rot = (t < .16 ? -14 + 6 * t / .16 : -8) * math.pi / 180;
    final double a = t < .16 ? t / .16 : t > .8 ? (1 - t) / .2 : 1;
    c.save();
    c.translate(195, 250);
    c.rotate(rot);
    c.scale(s);
    c.saveLayer(null, Paint()..color = Color.fromRGBO(255, 255, 255, a.clamp(0.0, 1.0)));
    const r = Rect.fromLTWH(-75, -75, 150, 150);
    final rr = RRect.fromRectAndRadius(r, const Radius.circular(18));
    c.drawRRect(rr.inflate(3), Paint()..color = const Color(0xFF2A1008));
    c.drawRRect(rr.inflate(12), Paint()..color = const Color(0x66F04A30)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15));
    c.drawRRect(rr, Paint()..shader = ui.Gradient.radial(const Offset(-15, -22), 110, [const Color(0xFFF04A30), const Color(0xFF9E1208)]));
    c.drawRRect(rr.deflate(2.5), Paint()..style = PaintingStyle.stroke..strokeWidth = 5..color = const Color(0xFFFFE7A0));
    _glyph.paint(c, Offset(-_glyph.width / 2, -_glyph.height / 2));
    c.restore();
    c.restore();
  }
}

/// White (or red) full-stage flash (`.flash`, fading to 0 over 0.5 s). Calm pass: the peak is capped at
/// .25 (the board's .75 was harsh on a phone); none under Reduce Motion.
class _Flash extends PositionComponent {
  double t = 1, peak = .25;
  bool red = false;
  _Flash() : super(priority: 70);
  void flash([double p = .25, bool red = false]) => _set(p, red);
  void _set(double p, bool red) {
    t = 0;
    peak = math.min(p, .25);
    this.red = red;
  }

  @override
  void update(double dt) => t = math.min(1, t + dt / .5);
  @override
  void render(Canvas canvas) {
    final c = canvas;
    if (t >= 1 || _still) return;
    c.drawRect(const Rect.fromLTWH(0, 0, 390, 560), Paint()..color = (red ? const Color(0xFFE0533D) : const Color(0xFFFFFFFF)).withValues(alpha: peak * (1 - t)));
  }
}
