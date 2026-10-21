// The battle stage (Flame): 3-layer parallax, the hero and the enemy with code animation
// (idle breathing, lunge, hurt flash, knockback, enter, death fade), damage numbers, and the
// combat-art VFX from art/vfx. Stage coordinates match the Battle board: 390 x 560, ground y = 406,
// hero in the left third, enemy centred on x = 302.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../core/data.dart';
import '../core/model.dart';
import '../core/sim.dart';
import 'controller.dart';

const ground = 406.0;
const enemyCx = 302.0;

class BattleStage extends FlameGame {
  final GameController g;
  BattleStage(this.g);

  final List<_Parallax> _layers = [];
  final _chars = Images(prefix: 'assets/m1/chars/');
  final _bgs = Images(prefix: 'assets/m1/bg/battle/');
  late _Hero hero;
  _Enemy? enemy;
  StreamSubscription<SimEvent>? _sub;
  double scroll = 0, scrollTarget = 0;

  @override
  Color backgroundColor() => const Color(0xFF0E1626);

  @override
  Future<void> onLoad() async {
    images.prefix = 'assets/img/';
    for (final (name, speed) in [('far', 0.2), ('mid', 0.5), ('near', 1.0)]) {
      final l = _Parallax(Sprite(await _bgs.load('${g.sim.curMap.bg}_$name.webp')), speed, this);
      _layers.add(l);
      add(l);
    }
    add(_Shadow(Vector2(34, ground - 6), 104));
    hero = _Hero(Sprite(await images.load(g.state.female ? 'hero_f_battle.png' : 'hero_m_battle.png')));
    add(hero);
    for (final n in ['vfx_vine_bind_ground', 'vfx_vine_bind_impact', 'vfx_flying_sword_proj', 'vfx_flying_sword_impact', 'fx_slash']) {
      await images.load('$n.png');
    }
    for (final id in {for (final z in g.sim.curMap.zones) ...z.roster, g.sim.curMap.boss}) {
      await _chars.load('${monsters[id]!.sprite}.webp');
    }
    _sub = g.battleEvents.stream.listen(_on);
    final e = g.sim.enemy;
    if (e != null) _spawn(e, instant: true);
  }

  @override
  void onRemove() {
    _sub?.cancel();
    super.onRemove();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (scroll < scrollTarget) scroll = math.min(scrollTarget, scroll + 150 * dt);
    hero.walking = scroll < scrollTarget - 0.5;
  }

  void _spawn(Enemy e, {bool instant = false}) {
    final key = '${e.def.sprite}.webp';
    if (!_chars.containsKey(key)) {
      // M1 sprites (assets/m1/chars/<manifest id>.webp) of other maps load on first sight
      _chars.load(key).then((_) {
        if (g.sim.enemy == e) _spawn(e, instant: instant);
      });
      return;
    }
    enemy?.removeFromParent();
    final img = _chars.fromCache(key);
    final h = e.def.height;
    final w = h * img.width / img.height;
    final x = math.min(388 - w, enemyCx - w / 2);
    final c = _Enemy(Sprite(img), Vector2(x, ground - h), Vector2(w, h), e, instant: instant);
    if (e.def.standIn && e.def.id == 'venom_viper') {
      c.paint.colorFilter = const ColorFilter.mode(Color(0xFFB08AE8), BlendMode.modulate);
    }
    enemy = c;
    add(c);
  }

  void _float(String text, Vector2 at, Color color, {double size = 22, bool pop = false}) =>
      add(_FloatText(text, at.clone(), color, size, pop));

  void _on(SimEvent ev) {
    final d = ev.d;
    switch (ev.type) {
      case 'spawn':
        _spawn(d['enemy'] as Enemy);
      case 'hit':
        final e = enemy;
        if (d['byPlayer'] == true) {
          hero.lunge();
          final art = d['art'] as String?;
          if (e != null) {
            e.hit();
            final top = Vector2(e.position.x + e.size.x / 2 - 18 + math.Random().nextDouble() * 24, e.position.y + e.size.y * 0.22);
            final crit = d['crit'] == true;
            _float(_num(d['amount'] as double) + (crit ? '!' : ''), top, crit ? const Color(0xFFFFD45A) : Colors.white, size: crit ? 30 : 22, pop: crit);
            final centre = e.position + e.size / 2;
            if (art == 'vine_bind') {
              add(_Fx(Sprite(images.fromCache('vfx_vine_bind_ground.png')), Vector2(centre.x, ground - 30), Vector2(160, 80), 0.9));
              add(_Fx(Sprite(images.fromCache('vfx_vine_bind_impact.png')), Vector2(centre.x, ground - e.size.y * 0.35), Vector2(e.size.y * 0.9, e.size.y * 0.9), 0.8, delay: 0.12));
              if (d['root'] == true) _float('Rooted', Vector2(centre.x - 22, centre.y), const Color(0xFF9BE07C), size: 15);
            } else if (art == 'flying_sword') {
              add(_Proj(Sprite(images.fromCache('vfx_flying_sword_proj.png')), Vector2(140, 300), centre, Vector2(130, 65)));
              add(_Fx(Sprite(images.fromCache('vfx_flying_sword_impact.png')), centre, Vector2(120, 120), 0.45, delay: 0.22));
            } else if (crit) {
              add(_Fx(Sprite(images.fromCache('fx_slash.png')), centre, Vector2(150, 75), 0.35, tint: const Color(0xFFFFE7A0)));
            }
          }
        } else {
          e?.attack();
          if (d['dodged'] == true) {
            _float('Dodge', Vector2(62, 262), const Color(0xFFC9D2E4), size: 16);
          } else {
            hero.hurt();
            _float('−${_num(d['amount'] as double)}', Vector2(52 + math.Random().nextDouble() * 20, 262), const Color(0xFFFF6A52), size: 20);
            if (d['poison'] == true) _float('Poison', Vector2(40, 292), const Color(0xFF9BE07C), size: 14);
          }
        }
      case 'kill':
        final e = enemy;
        if (e != null) {
          e.die();
          final st = d['stones'] as double;
          if (st > 0) _float('+${st >= 10 ? st.toStringAsFixed(0) : st.toStringAsFixed(1)} stones', e.position + Vector2(e.size.x / 2 - 34, e.size.y * 0.4), const Color(0xFFFFE7A0), size: 15);
        }
        enemy = null;
        scrollTarget += 150;
      case 'phase2':
        enemy?.shieldOn();
        _float('Sheds its skin!', Vector2(220, 180), const Color(0xFF9BE07C), size: 16);
      case 'retreat':
        enemy?.die();
        enemy = null;
      case 'zoneReset':
        // a death restarts the zone from its first fight (03-Combat-Maps A8)
        _float('Defeated · ${d['name']} back to 0/$winsToClear', Vector2(24, 200), const Color(0xFFFF6A52), size: 16);
    }
  }

  String _num(double v) => v >= 1000 ? '${(v / 1000).toStringAsFixed(1)}K' : v.toStringAsFixed(0);
}

class _Parallax extends PositionComponent {
  final Sprite sprite;
  final double speed;
  final BattleStage stage;
  _Parallax(this.sprite, this.speed, this.stage) : super(size: Vector2(390, 560));
  @override
  void render(Canvas c) {
    final off = -(stage.scroll * speed) % 780;
    sprite.render(c, position: Vector2(off, 0), size: Vector2(780, 560));
    sprite.render(c, position: Vector2(off + 780, 0), size: Vector2(780, 560));
    if (off > 0) sprite.render(c, position: Vector2(off - 780, 0), size: Vector2(780, 560));
  }
}

class _Shadow extends PositionComponent {
  final double w;
  _Shadow(Vector2 at, this.w) : super(position: at);
  @override
  void render(Canvas c) {
    final p = Paint()
      ..shader = ui.Gradient.radial(Offset(w / 2, 6), w / 2, [const Color(0x8C140820), const Color(0x00140820)]);
    c.drawOval(Rect.fromLTWH(0, 0, w, 12), p);
  }
}

class _Hero extends SpriteComponent {
  static final base = Vector2(26, 236);
  double t = 0, lungeT = 1, hurtT = 1;
  bool walking = false;
  _Hero(Sprite s) : super(sprite: s, position: base.clone(), size: Vector2(117.5, 170));
  void lunge() => lungeT = 0;
  void hurt() => hurtT = 0;
  @override
  void update(double dt) {
    super.update(dt);
    t += dt;
    lungeT = math.min(1, lungeT + dt / 0.42);
    hurtT = math.min(1, hurtT + dt / 0.3);
    double dx = 0, rot = 0;
    if (lungeT < 1) {
      final k = lungeT;
      dx = k < 0.22 ? -10 * (k / 0.22) : k < 0.5 ? -10 + 66 * ((k - 0.22) / 0.28) : 56 * (1 - (k - 0.5) / 0.5);
      rot = k < 0.5 ? 0.08 * math.sin(k * math.pi * 2) : 0;
    }
    if (hurtT < 1) dx -= 8 * (1 - hurtT);
    final bob = walking ? -3 * (math.sin(t * 24).abs()) : 0.0;
    position = base + Vector2(dx, bob);
    angle = rot;
    final breathe = 1 + 0.025 * math.sin(t * math.pi * 2 / 2.2);
    scale = Vector2(1, walking ? 1 : breathe);
    position.y += size.y * (1 - scale.y);
    paint.colorFilter = hurtT < 0.35 ? const ColorFilter.mode(Color(0xD0FFFFFF), BlendMode.srcATop) : null;
  }
}

class _Enemy extends SpriteComponent {
  final Vector2 home;
  final Enemy e;
  double t = 0, enterT, hitT = 1, atkT = 1, dieT = -1;
  bool shield = false;
  _Enemy(Sprite s, this.home, Vector2 size, this.e, {bool instant = false})
      : enterT = instant ? 1 : 0,
        super(sprite: s, position: home.clone(), size: size);
  void hit() => hitT = 0;
  void attack() => atkT = 0;
  void die() => dieT = 0;
  void shieldOn() => shield = true;
  @override
  void update(double dt) {
    super.update(dt);
    t += dt;
    enterT = math.min(1, enterT + dt / 0.5);
    hitT = math.min(1, hitT + dt / 0.28);
    atkT = math.min(1, atkT + dt / 0.42);
    double dx = 150 * math.pow(1 - enterT, 2).toDouble();
    if (hitT < 1) dx += 10 * (1 - hitT);
    if (atkT < 1) {
      final k = atkT;
      dx += k < 0.22 ? 8 * (k / 0.22) : k < 0.5 ? 8 - 56 * ((k - 0.22) / 0.28) : -48 * (1 - (k - 0.5) / 0.5);
    }
    final breathe = 1 + 0.03 * math.sin(t * math.pi * 2 / 1.8);
    scale = Vector2(1, breathe);
    position = home + Vector2(dx, size.y * (1 - breathe));
    var op = enterT;
    if (dieT >= 0) {
      dieT += dt / 0.55;
      op = math.max(0, 1 - dieT);
      position.y += 12 * dieT;
      if (dieT >= 1) removeFromParent();
    }
    opacity = op.clamp(0.0, 1.0);
    if (hitT < 0.3) {
      paint.colorFilter = const ColorFilter.mode(Color(0xE0FFFFFF), BlendMode.srcATop);
    } else if (e.def.standIn && e.def.id == 'venom_viper') {
      paint.colorFilter = const ColorFilter.mode(Color(0xFFB08AE8), BlendMode.modulate);
    } else {
      paint.colorFilter = shield ? const ColorFilter.mode(Color(0x5560E0A0), BlendMode.srcATop) : null;
    }
  }
}

class _FloatText extends PositionComponent {
  final String text;
  final Color color;
  final double fontSize;
  final bool pop;
  double life = 0;
  late final TextPainter _stroke, _fill;
  _FloatText(this.text, Vector2 at, this.color, this.fontSize, this.pop) : super(position: at, priority: 50) {
    final style = TextStyle(fontFamily: 'Baloo2', fontSize: fontSize, fontWeight: FontWeight.w800);
    _stroke = TextPainter(
        text: TextSpan(text: text, style: style.copyWith(foreground: Paint()..style = PaintingStyle.stroke..strokeWidth = 3.4..color = const Color(0xFF2A1008))),
        textDirection: TextDirection.ltr)
      ..layout();
    _fill = TextPainter(text: TextSpan(text: text, style: style.copyWith(color: color)), textDirection: TextDirection.ltr)..layout();
  }
  @override
  void update(double dt) {
    life += dt / (pop ? 1.1 : 0.95);
    if (life >= 1) removeFromParent();
  }

  @override
  void render(Canvas c) {
    final k = life;
    final a = k < 0.14 ? k / 0.14 : k > 0.75 ? (1 - k) / 0.25 : 1.0;
    final s = pop ? (k < 0.12 ? 0.4 + 1.05 * k / 0.12 : k < 0.26 ? 1.45 - 0.45 * (k - 0.12) / 0.14 : 1.0) : (k < 0.14 ? 0.5 + 0.68 * k / 0.14 : k < 0.28 ? 1.18 - 0.18 * (k - 0.14) / 0.14 : 1.0);
    final dy = k > 0.28 ? -44 * (k - 0.28) / 0.72 : 0.0;
    c.save();
    c.translate(0, dy);
    c.scale(s);
    c.saveLayer(null, Paint()..color = Color.fromRGBO(255, 255, 255, a.clamp(0.0, 1.0)));
    _stroke.paint(c, Offset.zero);
    _fill.paint(c, Offset.zero);
    c.restore();
    c.restore();
  }
}

class _Fx extends SpriteComponent {
  final double dur, delay;
  double t = 0;
  _Fx(Sprite s, Vector2 centre, Vector2 size, this.dur, {this.delay = 0, Color? tint})
      : super(sprite: s, position: centre, size: size, anchor: Anchor.center, priority: 40) {
    if (tint != null) paint.colorFilter = ColorFilter.mode(tint, BlendMode.modulate);
    opacity = 0;
  }
  @override
  void update(double dt) {
    super.update(dt);
    t += dt;
    final k = ((t - delay) / dur);
    if (k < 0) return;
    if (k >= 1) {
      removeFromParent();
      return;
    }
    opacity = k < 0.2 ? k / 0.2 : (1 - (k - 0.2) / 0.8).clamp(0.0, 1.0);
    final sc = 0.6 + 0.55 * math.min(1.0, k / 0.25);
    scale = Vector2.all(sc);
  }
}

class _Proj extends SpriteComponent {
  final Vector2 from, to;
  double t = 0;
  _Proj(Sprite s, this.from, this.to, Vector2 size) : super(sprite: s, position: from.clone(), size: size, anchor: Anchor.centerRight, priority: 45);
  @override
  void update(double dt) {
    super.update(dt);
    t += dt / 0.22;
    if (t >= 1) {
      removeFromParent();
      return;
    }
    position = from + (to - from) * (t * t);
  }
}
