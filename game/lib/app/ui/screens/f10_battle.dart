// F10 Battle · a 1:1 port of the ★ Battle · live sim board (design/screens/F10_Battle.dc.html; final
// look as drawn under F11): no top bar, the map pill and the combat-settings button, the zone progress
// rail with its hanging medallions, nameplates with HP / Qi bars (retreat tick), the combat-art cooldown
// medallions with Qi-cost chips and the boss button, the loot panel (3 rows of item and currency slots,
// kills and the retreat ETA as icon + number in its header), Auto, and the activity tiles with the Hub's
// geometry. The stage itself is Flame (flame/battle_game.dart). User 2026-11-29: the 2 x 2 readout pills
// are gone (rates live on the stage map, F15) and the loot panel fills the space down to the tiles.

import 'dart:async';
import 'dart:math' as math;
import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../flame/battle_game.dart';
import '../kit/kit.dart';
import '../modals/f11_combat_settings.dart';
import '../modals/f71_toasts.dart' show ToastPlaces;
import '../vm/battle_vm.dart';
import '../vm/hero_look.dart' show heroLook;
import '../vm/m1_fixture.dart';
import 'boss_intro.dart';
import 'play_common.dart' show toastLane;

class F10Battle extends StatefulWidget {
  final GameController g;
  const F10Battle(this.g, {super.key});
  @override
  State<F10Battle> createState() => _F10BattleState();
}

class _F10BattleState extends State<F10Battle> {
  GameController get g => widget.g;
  late final BattleGame game = BattleGame.of(g);
  bool settings = false;
  StreamSubscription<SimEvent>? _sub;
  bool _unlockQueued = false;

  @override
  void initState() {
    super.initState();
    settings = M1Fixture.of(g)?.openSettings ?? false;
    game.onBossDefeated = (d) {
      if (_unlockQueued) return;
      _unlockQueued = true;
      final m = maps[mapIndexById(d['map'] as String)];
      Future.delayed(const Duration(milliseconds: 1700), () {
        _unlockQueued = false;
        if (mounted) context.push('/map/unlock/${m.n}');
      });
    };
    // a retreat lands on Train (the Hub for a Mortal Body) under the ink wipe: have its ground and hero
    // pose decoded before then, so the ink never leaves on a half-drawn screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final train = g.sim.bodyUnlocked;
      final ground = g.sim.activeGround(train ? 'train' : 'meditate');
      for (final p in [Art.bg(ground.art.replaceFirst('bg/', '')), heroLook(g.sim, train ? 'train' : 'meditate').path]) {
        precacheImage(kitProvider(p), context).catchError((Object _) {});
      }
    });
    _sub = g.battleEvents.stream.listen((e) {
      if (e.type == 'dungeonEnd' && e.d['why'] != 'sweep' && mounted) {
        Future.delayed(const Duration(milliseconds: 900), () {
          if (mounted) context.push('/dungeons/clear');
        });
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    game.onBossDefeated = null;
    super.dispose();
  }

  void _stageText(L10n t) {
    final x = game.text;
    x.miss = t.bvMiss;
    x.dodge = t.bvDodge;
    x.rooted = t.bvStRooted;
    x.frozen = t.bvStFrozen;
    x.stunned = t.bvStStunned;
    x.burning = t.bvStBurn;
    x.poison = t.bvStPoison;
    x.submerges = t.bvSubmerges;
    x.emerges = t.bvEmerges;
    x.phase2 = t.bvPhase2;
    x.shieldBroken = t.bvShieldBroken;
    x.interrupted = t.bvInterrupted;
    x.enraged = t.bvEnraged;
    x.bossSkill = (s, st) => st == null || st.isEmpty ? s : t.bvBossSkill(s, st);
    x.channel = t.bvChannel;
    x.wave = (w) => t.bvWave('$w');
    x.elite = t.bvElite;
    x.miniBoss = t.bvMiniBoss;
    x.dungeonBoss = t.bvDungeonBoss;
    x.statusName = (s) => switch (s) {
          'slow' => t.bvStSlow,
          'stun' => t.bvStStun,
          'freeze' => t.bvStFreeze,
          'burn' => t.bvStBurn,
          'bleed' => t.bvStBleed,
          'armorBreak' => t.bvStArmorBreak,
          'poison' => t.bvStPoison,
          _ => s,
        };
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    _stageText(t);
    final vm = BattleVm(g, t, liveKills: game.sessionKills);
    final e = vm.enemy;
    // the retreat's warning beat (play_view.dart): the HP bar pulses red twice, a soft red vignette
    final still = reduceMotion(context);
    final wt = g.view.warnT;
    final warn = wt == null ? 0.0 : still ? .8 : Kf.easeOut((wt / .15).clamp(0.0, 1.0)) * (.45 + .55 * (.5 - .5 * math.cos(2 * math.pi * wt / .45)));
    final intro = g.bossIntro;
    // the arts row steps out while the boss entrance plays (its name plate sits over it)
    final hud = intro == null ? 1.0 : 1 - math.min(intro.presence, (intro.t / .35).clamp(0.0, 1.0)).toDouble();
    // full bleed (kit/bleed.dart): the Flame view reaches past the stage's sides and top and shifts its
    // render by the same amount, so the fighters stay put while the backdrop fills the phone
    final bleed = StageBleed.of(context);
    game
      ..bleedX = bleed.left
      ..bleedY = bleed.top;
    return SizedBox(
      width: 390,
      height: 844,
      child: Stack(clipBehavior: Clip.none, children: [
          const Positioned.fill(child: EdgeBand.both(above: Color(0xFF0E1626), below: K.rose, child: DecoratedBox(
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Color(0xFF0E1626), Color(0xFF0E1626), K.rose], stops: [0, 560 / 844, 1]))))),
          // ===== stage (Flame), darkened under the HUD
          Positioned(left: -bleed.left, top: -bleed.top, width: 390 + bleed.horizontal, height: 560 + bleed.top, child: GameWidget(game: game)),
          const Positioned(left: 0, right: 0, top: 0, height: 140, child: IgnorePointer(child: EdgeBand.top(outer: Color(0x8C0E0814), child: DecoratedBox(decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x8C0E0814), Color(0x000E0814)])))))),

          // ===== low HP: a soft red vignette over the stage while the retreat's warning beat runs
          if (warn > 0) Positioned(left: 0, top: 0, width: 390, height: 844, child: IgnorePointer(
              child: Bleed(child: CustomPaint(painter: _Vignette(warn))))),

          // ===== nameplates
          Positioned(left: 36, top: 186, width: 98, child: _HeroHud(vm, warn: warn)),
          if (e != null && !e.boss && game.enemyBox != null) _enemyHud(vm, e),

          // ===== map pill + settings (in from the board's corners: rounded display corners on phones)
          Positioned(left: 16, top: 16, child: _MapPill(vm, onTap: () {
            g.audio.sfx('ui_tap');
            context.push('/map/stage/${vm.map.n}');
          })),
          Positioned(right: 16, top: 13, child: _SettingsButton(on: settings, label: t.bvSettingsLabel, onTap: () {
            g.audio.sfx(settings ? 'ui_close' : 'ui_open');
            setState(() => settings = !settings);
          })),

          // ===== zone progress rail
          Positioned(left: 36, top: 60, width: 318, height: 68, child: _Rail(vm)),
          if (e != null && e.boss) Positioned(left: 62, right: 62, top: 136, child: _BossBar(vm, e)),

          // ===== D5 Void Labyrinth: the path fork, when the Combat settings ask to choose (04-Dungeons D5)
          if (vm.run?.fork != null && g.state.labyrinthManual) Positioned(left: 20, right: 20, top: 244, child: _ForkPanel(g, vm.run!)),

          // ===== combat arts + boss (under the fighters' feet; the boss shield rises 8 px over the row)
          Positioned(left: 0, right: 0, top: BattleLayout.artsTop, height: BattleLayout.artsHeight, child: Opacity(opacity: hud, child: _ArtsRow(vm, onBoss: () {
            if (g.bossIntro != null) return;
            if (vm.bossBtn == BossBtn.ready) {
              // the boss entrance first (war drums, ink band, name plate and seal), then the fight
              g.audio.sfx('ui_tap');
              g.startBossIntro(vm.map.boss, vm.map.name, then: () => g.act((s) => s.challengeBoss()));
            } else {
              g.audio.sfx('ui_error');
            }
          }))),

          // ===== loot panel: down to the tiles' ledge
          Positioned(left: 0, right: 0, top: BattleLayout.lootTop, height: BattleLayout.lootHeight, child: Bleed.horizontal(child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.rose1, K.rose]),
              border: Border(top: BorderSide(color: Color(0xFFD6A443), width: 2)),
            ),
            foregroundDecoration: const BoxDecoration(border: Border(top: BorderSide(color: K.rose, width: 2))),
          ))),
          Positioned(left: 16, right: 16, top: BattleLayout.lootTop + 10, height: 20, child: _LootHeader(vm)),
          Positioned(left: BattleLayout.lootLeft, top: BattleLayout.lootGridTop, width: BattleLayout.lootGridWidth, child: Wrap(
            spacing: BattleLayout.slotGap, runSpacing: BattleLayout.slotRunGap,
            children: [
              for (final l in vm.loot.take(BattleLayout.lootSlots))
                _LootSlot(l, key: ValueKey('${l.icon}${l.rarity.name}${l.count}')),
            ],
          )),

          // ===== Auto (Routine)
          Positioned(right: 4, top: 660, child: AutoButton(
            label: g.sim.autoOn ? t.auto : t.autoOff,
            on: g.sim.autoOn,
            semantics: t.autoLabel(g.sim.autoOn ? t.routineOn : t.routineOff),
            onTap: () => g.sim.routinesUnlocked ? g.router?.push('/routine') : g.act((sm) => sm.toggleAuto(), sfx: 'ui_tap'),
          )),

          // ===== activity tiles (Hub geometry, Battle active)
          ..._tiles(t, vm),

          // ===== F71A toasts: the seal strip under the zone rail (lower while the boss bar shows); gains
          // with no counter here rise in place over the stage
          toastLane(g, at: ToastPlaces(stripTop: e != null && e.boss ? 184 : 136, origin: const Offset(195, 300))),

          // ===== F11 Combat settings
          if (settings) Positioned.fill(child: F11CombatSettings(g, onClose: () => setState(() => settings = false))),

          // ===== the boss entrance (play_view.dart BossIntro): over everything, tap to skip after 1 s
          if (intro != null) Positioned.fill(child: BossIntroLayer(g, intro)),
        ]),
    );
  }

  List<Widget> _tiles(L10n t, BattleVm vm) {
    final sim = g.sim;
    void go(Activity a, bool locked) => locked ? g.audio.sfx('ui_error') : g.setActivity(a);
    final med = sim.activeGround('meditate'), tr = sim.activeGround('train');
    final trainLocked = !sim.bodyUnlocked;
    final where = g.state.zone >= 3 ? vm.map.name : t.zoneChip(vm.map.name, '${g.state.zone + 1}');
    return ActivityTilesBar(
      active: TileKind.battle,
      battle: TileData(label: t.tileBattle, chip: vm.battleChip, onTap: () => g.audio.sfx('ui_tap'), semantics: t.tileBattleLabel(where)),
      cultivate: TileData(label: t.tileCultivate, chip: '', onTap: () => go(Activity.meditate, false),
          semantics: t.tileCultivateLabel(med.name, fmtMult(sim.groundEffMult(med)))),
      train: TileData(label: t.tileTrain, chip: trainLocked ? t.realmShort('QC', '1') : '', locked: trainLocked,
          onTap: () => go(Activity.train, trainLocked),
          semantics: trainLocked ? t.lockedUntil(t.tileTrain, t.realmShort('QC', '1')) : t.tileTrainLabel(tr.name, fmtMult(sim.groundEffMult(tr)))),
    ).positioned();
  }

  Widget _enemyHud(BattleVm vm, Enemy e) {
    final b = game.enemyBox!;
    final left = (b.center.dx - 52).clamp(214.0, 274.0); // ends by x 378: clear of the rounded phone corners
    final top = BattleGame.enemyPlateTop(b); // the damage numbers stop short of it (battle_game.dart)
    return Positioned(left: left, top: top, width: 104, child: IgnorePointer(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        _GlyphDisc(elemHanzi[e.def.element] ?? '', color: elemDisc[e.def.element]!, glyphColor: K.rose),
        const SizedBox(width: 4),
        Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(e.def.name, size: 12))),
      ]),
      const SizedBox(height: 3),
      PoolBar(value: e.hp / e.hpMax, height: 9, tone: BarTone.hp),
      if (vm.enemyStatus(e).isNotEmpty) ...[
        const SizedBox(height: 3),
        _StatusRow(vm.enemyStatus(e)),
      ],
    ])));
  }
}

// ------------------------------------------------------------------ parts

/// `.bar` of the Battle board: a 9-10 px well with a 1.5 px gold rim, the fill easing over .35 s and a
/// pale ghost trailing it (.9 s after .25 s); optional white tick (retreat point). [boost]: the pool
/// refills at the x4 refill boost (below Max): the kit's brighter, faster sheen over the fill, easing back
/// at full and still under Reduce Motion (kit/ambient.dart BarSheen). [warn] 0..1 turns the rim red with a
/// red glow (the retreat's warning beat).
class PoolBar extends StatelessWidget {
  final double value;
  final double height;
  final BarTone tone;
  final double? tick;
  final bool boost;
  final double warn;
  const PoolBar({super.key, required this.value, this.height = 9, this.tone = BarTone.hp, this.tick, this.boost = false, this.warn = 0});
  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    final grad = tone == BarTone.qi
        ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.qi1, K.qi2, K.qi3], stops: [0, .45, 1])
        : const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.hp1, K.hp2, K.hp3], stops: [0, .45, 1]);
    final w = warn.clamp(0.0, 1.0);
    final sheen = BarSheen(full: v >= .95, boost: boost, period: 7);
    return SizedBox(
      height: height,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: Container(
          decoration: BoxDecoration(color: K.rose3, borderRadius: BorderRadius.circular(5),
              border: Border.all(color: Color.lerp(K.goldRim, const Color(0xFFFF4A32), w)!, width: 1.5 + w),
              boxShadow: [const BoxShadow(color: K.rose, spreadRadius: 1.2),
                if (w > 0) BoxShadow(color: Color.fromRGBO(255, 60, 40, .75 * w), blurRadius: 4 + 8 * w, spreadRadius: 1 + 2 * w)]),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3.5),
            child: LayoutBuilder(builder: (c, box) => Stack(children: [
              TweenAnimationBuilder<double>(
                tween: Tween(end: v),
                duration: const Duration(milliseconds: 900),
                curve: const Interval(.28, 1, curve: Curves.easeIn),
                builder: (c, g, _) => Positioned(left: 0, top: 0, bottom: 0, width: box.maxWidth * math.max(g, v),
                    child: const ColoredBox(color: Color(0x8CFFECBE))),
              ),
              TweenAnimationBuilder<double>(
                tween: Tween(end: v),
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOut,
                child: sheen,
                builder: (c, f, sheen) => Positioned(left: 0, top: 0, bottom: 0, width: box.maxWidth * f,
                    child: DecoratedBox(decoration: BoxDecoration(gradient: grad), child: f > 0 ? sheen : null)),
              ),
            ])),
          ),
        )),
        if (tick != null)
          Positioned.fill(child: LayoutBuilder(builder: (c, box) => Stack(clipBehavior: Clip.none, children: [
            Positioned(left: box.maxWidth * tick! - 1, top: -2, bottom: -2, width: 2,
                child: const DecoratedBox(decoration: BoxDecoration(color: K.white, boxShadow: [BoxShadow(color: K.rose, spreadRadius: 1)]))),
          ]))),
      ]),
    );
  }
}

/// The 17 px disc with a brush glyph (realm on the hero, element on monsters).
class _GlyphDisc extends StatelessWidget {
  final String glyph;
  final Color? color;
  final Gradient? gradient;
  final Color glyphColor;
  const _GlyphDisc(this.glyph, {this.color, this.gradient, this.glyphColor = K.goldEdge});
  @override
  Widget build(BuildContext context) => Container(
        width: 17,
        height: 17,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color, gradient: gradient, border: Border.all(color: K.rose, width: 1.5)),
        child: Text(glyph, style: brush(12, color: glyphColor)),
      );
}

class _StatusRow extends StatelessWidget {
  final List<StatusVm> list;
  final bool vertical;
  const _StatusRow(this.list, {this.vertical = false});
  @override
  Widget build(BuildContext context) {
    final kids = [
      for (final s in list)
        Semantics(label: s.label, child: SizedBox(width: 22, height: 22, child: Stack(clipBehavior: Clip.none, children: [
          KitImage(s.icon, width: 22, height: 22),
          if (s.stacks > 1) Positioned(right: -4, bottom: -3, child: St.thin('×${s.stacks}', size: 9.5)),
        ]))),
    ];
    return vertical
        ? Column(mainAxisSize: MainAxisSize.min, children: [for (final k in kids) Padding(padding: const EdgeInsets.only(bottom: 2), child: k)])
        : Wrap(spacing: 2, runSpacing: 2, children: kids);
  }
}

class _HeroHud extends StatelessWidget {
  final BattleVm vm;
  /// The retreat's warning beat (0..1): the HP bar's rim and glow turn red.
  final double warn;
  const _HeroHud(this.vm, {this.warn = 0});
  @override
  Widget build(BuildContext context) => IgnorePointer(child: Stack(clipBehavior: Clip.none, children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            _GlyphDisc(vm.realmGlyph, gradient: realmDisc(vm.s.realm)),
            const SizedBox(width: 4),
            Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(vm.heroName, size: 12))), // a 16-letter name fits the plate
          ]),
          const SizedBox(height: 3),
          // both pools refill at the x4 refill boost while below Max (03-Economy): the boost sheen
          PoolBar(value: vm.hpFrac, height: 10, tick: vm.retreatPct, boost: vm.hpFrac < 1, warn: warn),
          const SizedBox(height: 3),
          PoolBar(value: vm.qiFrac, height: 6, tone: BarTone.qi, boost: vm.qiFrac < 1),
        ]),
        if (vm.heroStatus.isNotEmpty) Positioned(right: -26, top: 16, child: _StatusRow(vm.heroStatus, vertical: true)),
      ]));
}

class _MapPill extends StatelessWidget {
  final BattleVm vm;
  final VoidCallback onTap;
  const _MapPill(this.vm, {required this.onTap});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        semantics: L10n.of(context).bvMapPillLabel(vm.placeName),
        child: Container(
          height: 34,
          padding: const EdgeInsets.fromLTRB(3, 0, 12, 0),
          decoration: BoxDecoration(
            gradient: KGrad.roseV,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: K.goldRim, width: 2),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5), BoxShadow(color: K.shadow50, offset: Offset(0, 3), spreadRadius: 1.5)],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            KitImage(vm.elemIcon, width: 28, height: 28),
            const SizedBox(width: 6),
            St(vm.placeName, size: 15),
            if (vm.zoneGlyph.isNotEmpty) ...[const SizedBox(width: 6), Text('· ${vm.zoneGlyph}', style: brush(17))],
            const SizedBox(width: 6),
            const PictIcon(Pict.chevronDown, size: 12, color: K.goldEdge),
          ]),
        ),
      );
}

class _SettingsButton extends StatelessWidget {
  final bool on;
  final String label;
  final VoidCallback onTap;
  const _SettingsButton({required this.on, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        semantics: label,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(center: Alignment(-.24, -.44), radius: .95, colors: [Color(0xFF8A4A26), K.rose1, K.rose], stops: [0, .55, 1]),
            border: Border.all(color: K.rose, width: 2.5),
            boxShadow: [const BoxShadow(color: Color(0x8C140804), offset: Offset(0, 3)), if (on) const BoxShadow(color: Color(0xE6FFD45A), blurRadius: 12)],
          ),
          foregroundDecoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: on ? K.goldEdge : const Color(0xFFD6A443), width: 2)),
          child: const PictIcon(Pict.sliders, size: 22, color: K.goldEdge),
        ),
      );
}

/// The zone progress rail: flaming pearl, carved rail with a gold channel, the plaque riding the tip and
/// four hanging medallions (一 二 三 and the boss).
class _Rail extends StatelessWidget {
  final BattleVm vm;
  const _Rail(this.vm);

  static const _discGrad = {
    StationState.done: RadialGradient(center: Alignment(-.24, -.4), radius: .95, colors: [K.jadeBar1, K.jadeBar2, K.jade3], stops: [0, .55, 1]),
    StationState.now: RadialGradient(center: Alignment(-.24, -.4), radius: .95, colors: [K.gold1, K.goldRim, K.roseRim], stops: [0, .55, 1]),
    StationState.todo: RadialGradient(center: Alignment(-.24, -.4), radius: .95, colors: [Color(0xFF8A6A50), Color(0xFF4A2A16)]),
  };
  static const _discInk = {StationState.done: Color(0xFF0E3A2C), StationState.now: K.lacInk, StationState.todo: K.tanDim2};

  @override
  Widget build(BuildContext context) {
    final f = vm.railFill;
    final st = vm.stations;
    final zones = vm.inDungeon ? const ['一', '二', '三'] : [for (final z in vm.map.zones) z.glyph];
    return Semantics(
      label: vm.railLabel,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: f),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOut,
        builder: (context, fill, _) {
          const inner = BattleVm.railWidth - 4;
          final head = BattleVm.railLeft + 2 + fill * inner;
          return Stack(clipBehavior: Clip.none, children: [
            // the carved rail
            Positioned(left: BattleVm.railLeft, top: 22, width: BattleVm.railWidth, height: 14, child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.rose1, K.rose]),
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: K.rose, width: 2),
                boxShadow: const [BoxShadow(color: Color(0x8C140804), offset: Offset(0, 3))],
              ),
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: const Color(0xFFD6A443), width: 1.5)))),
                const Positioned(left: 1, right: 1, top: 1, bottom: 1, child: CustomPaint(painter: _RailNotches())),
                Positioned(left: 0, top: 0, bottom: 0, width: math.max(0, fill * inner), child: DecoratedBox(decoration: BoxDecoration(
                  gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.gold1, K.gold2, K.goldDeep], stops: [0, .4, 1]),
                  borderRadius: BorderRadius.circular(5),
                  boxShadow: const [BoxShadow(color: Color(0xE6FFD45A), blurRadius: 8)],
                ))),
              ]),
            )),
            // flickering head
            Positioned(left: head - 9, top: 20, child: IgnorePointer(child: Looping(builder: (c, tm) {
              final w = Kf.wave(tm, 1.4);
              return Opacity(opacity: .8 + .2 * w, child: Transform.scale(scale: .85 + .3 * w,
                  child: const RadialGlow(width: 18, height: 18, colors: [K.white, Color(0xE6FFE28C), Color(0x00FFB43C)], stops: [0, .45, 1])));
            }))),
            // medallions
            for (var z = 0; z < 3; z++)
              Positioned(left: BattleVm.stationX[z], top: 30, child: _station(_disc(st[z], zones[z]))),
            Positioned(left: BattleVm.stationX[3], top: 30, child: _station(_bossDisc())),
            // the flaming pearl
            Positioned(left: -6, top: 3, child: Looping(builder: (c, tm) {
              final w = Kf.wave(tm, 2.2);
              return Transform(
                alignment: const Alignment(0, 3 / 23),
                transform: Matrix4.identity()
                  ..rotateZ((-3 + 6 * w) * math.pi / 180)
                  ..scaleByDouble(1 + .06 * w, 1 + .06 * w, 1, 1),
                child: const CustomPaint(size: Size(46, 46), painter: _Pearl()),
              );
            })),
            // the plaque riding the tip
            Positioned(left: head.clamp(52.0, 318 - 52.0) - 52, top: 0, width: 104, child: _plaque(vm.plaque)),
          ]);
        },
      ),
    );
  }

  Widget _station(Widget disc) => SizedBox(width: 28, height: 36, child: Stack(clipBehavior: Clip.none, children: [
        const Positioned(left: 13, top: 0, width: 2, height: 8, child: DecoratedBox(decoration: BoxDecoration(color: K.goldRim, boxShadow: [BoxShadow(color: K.rose, spreadRadius: 1)]))),
        disc,
      ]));

  Widget _disc(StationState s, String glyph) {
    Widget d = Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: _discGrad[s], border: Border.all(color: K.rose, width: 2),
          boxShadow: const [BoxShadow(color: K.shadow50, offset: Offset(0, 2))]),
      foregroundDecoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: s == StationState.now ? K.gold1 : const Color(0xFFD6A443), width: 1.5)),
      child: Text(glyph, style: brush(16, color: _discInk[s]!)),
    );
    if (s == StationState.now) {
      final child = d;
      d = Looping(builder: (c, tm) => DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: const Color(0xFFFFD45A).withValues(alpha: .6 + .4 * Kf.wave(tm, 1.6)), blurRadius: 4 + 10 * Kf.wave(tm, 1.6))]),
            child: child,
          ));
    }
    return Positioned(left: 0, top: 7, child: d);
  }

  Widget _bossDisc() {
    final b = vm.bossDisc;
    Widget d = SizedBox(width: 32, height: 32, child: Stack(alignment: Alignment.center, children: [
      CropCircle(img: vm.bossSprite, size: 32, imgRect: vm.bossCrop(32), ring: const Color(0xFFE0533D), ringWidth: 2,
          background: const RadialGradient(colors: [Color(0xFF1A2448), Color(0xFF1A2448)]),
          filter: b == BossDisc.lock ? grayBright(.85, .6) : null),
      if (b == BossDisc.beat)
        Text('击', style: brush(22, color: const Color(0xFFFF5A3C)).copyWith(shadows: const [Shadow(color: K.goldEdge, blurRadius: 3), Shadow(color: K.rose, offset: Offset(0, 2))])),
    ]));
    if (b == BossDisc.ready) {
      final child = d;
      d = Looping(builder: (c, tm) => DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: const Color(0xFFF04A30).withValues(alpha: .6 + .4 * Kf.wave(tm, 1.2)), blurRadius: 4 + 12 * Kf.wave(tm, 1.2))]),
            child: child,
          ));
    }
    return Positioned(left: -2, top: 6, child: DecoratedBox(
        decoration: const BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: K.shadow50, offset: Offset(0, 2))]), child: d));
  }

  Widget _plaque(String text) => Stack(clipBehavior: Clip.none, children: [
        Container(
          height: 18,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.goldEdge, Color(0xFFD6A443), K.roseRim], stops: [0, .55, 1]),
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: K.rose, width: 1.5),
            boxShadow: const [BoxShadow(color: K.shadow50, offset: Offset(0, 2))],
          ),
          child: FittedBox(fit: BoxFit.scaleDown, child: St(text, size: 11.5)),
        ),
        const Positioned(left: 47, bottom: -6, child: CustomPaint(size: Size(10, 5), painter: _Tri())),
      ]);
}

class _Tri extends CustomPainter {
  const _Tri();
  @override
  void paint(Canvas c, Size s) => c.drawPath(Path()..moveTo(0, 0)..lineTo(s.width, 0)..lineTo(s.width / 2, s.height)..close(), Paint()..color = K.rose);
  @override
  bool shouldRepaint(_Tri o) => false;
}

/// `.rail::before`: dark notches every 13 px inside the rail.
class _RailNotches extends CustomPainter {
  const _RailNotches();
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = const Color(0x8C140804);
    for (var x = 11.0; x < s.width; x += 13) {
      c.drawRect(Rect.fromLTWH(x, 0, 2, s.height), p);
    }
  }

  @override
  bool shouldRepaint(_RailNotches o) => false;
}

/// The flaming Qi pearl at the start of the rail (the board's inline SVG, 46 x 46).
class _Pearl extends CustomPainter {
  const _Pearl();
  static final _outer = parsePictPath('M23 2 C27 8 31 6 33 11 C38 12 41 18 40 24 C40 35 32 42 23 42 C14 42 6 35 6 24 C5 18 9 12 13 11 C15 6 19 8 23 2Z');
  static final _inner = parsePictPath('M23 8 C26 12 30 11 31 16 C35 18 36 22 35 26 C34 33 29 37 23 37 C17 37 12 33 11 26 C10 22 11 18 15 16 C16 11 20 12 23 8Z');
  @override
  void paint(Canvas c, Size s) {
    c.drawPath(_outer, Paint()..color = const Color(0x8CFF8A3A));
    c.drawPath(_inner, Paint()..color = const Color(0xBFFFB84A));
    const core = Rect.fromLTWH(13, 16, 20, 20);
    c.drawCircle(const Offset(23, 26), 10, Paint()..shader = const RadialGradient(center: Alignment(-.2, -.3), radius: 1.2,
        colors: [Color(0xFFFFFDF0), Color(0xFFFFD45A), Color(0xFFC8781A)], stops: [0, .45, 1]).createShader(core));
    c.drawCircle(const Offset(23, 26), 10, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = K.rose);
    c.drawCircle(const Offset(19.5, 22.5), 3, Paint()..color = const Color(0xD9FFFFFF));
  }

  @override
  bool shouldRepaint(_Pearl o) => false;
}

/// D5 Void Labyrinth's fork (after waves 3 and 6): three paths to tap; the run takes its own pick when the
/// countdown runs out.
class _ForkPanel extends StatelessWidget {
  final GameController g;
  final DungeonRun run;
  const _ForkPanel(this.g, this.run);
  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final left = math.max(0, labyrinthChoiceSeconds - run.forkWait).ceil();
    final auto = g.sim.labyrinthAutoPath(run);
    Widget path(String id) {
      final (name, sub, color) = switch (id) {
        'treasure' => (t.dnPathTreasure, t.dnPathTreasureSub('${((pathTreasureLoot - 1) * 100).round()}'), K.goldEdge),
        'rest' => (t.dnPathRest, t.dnPathRestSub('${(pathRestShare * 100).round()}'), K.jade1),
        _ => (t.dnPathShortcut, t.dnPathShortcutSub('${((1 - pathShortcutLoot) * 100).round()}'), K.qiText),
      };
      return Expanded(child: Pressable(
        onTap: () => g.act((s) => s.chooseLabyrinthPath(id), sfx: 'ui_tap'),
        semantics: '$name. $sub',
        child: Container(
          height: 74,
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xF2402010), Color(0xF21A0804)]),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: id == auto ? K.goldEdge : K.roseRim, width: id == auto ? 2 : 1.5),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)],
          ),
          child: ShrinkBox(alignment: Alignment.topCenter, child: Column(mainAxisSize: MainAxisSize.min, children: [
            St(name, size: 13.5, color: color, align: TextAlign.center),
            const SizedBox(height: 3),
            Text(sub, textAlign: TextAlign.center, maxLines: 2, style: nunito(10, color: K.muted, height: 1.2)),
          ])),
        ),
      ));
    }

    return DarkBox(
      gradient: DarkBox.panel,
      shadow: DarkBox.panelShadow,
      radius: 12,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          const Seal('岔', size: 30, fontSize: 13),
          const SizedBox(width: 8),
          Shrink(St(t.dnForkTitle, size: 14, color: K.goldEdge)),
          const SizedBox(width: 8),
          const Spacer(),
          Text(t.dnForkAuto('$left'), maxLines: 1, style: nunito(10.5, color: K.muted, height: 1.2)),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          for (final (i, id) in labyrinthPaths.indexed) ...[if (i > 0) const SizedBox(width: 6), path(id)],
        ]),
      ]),
    );
  }
}

class _BossBar extends StatelessWidget {
  final BattleVm vm;
  final Enemy e;
  const _BossBar(this.vm, this.e);
  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final chan = e.v['chan'] ?? 0;
    final adds = (e.v['adds'] ?? 0) > 0 || (e.v['sum'] ?? 0) > 0;
    return IgnorePointer(child: Column(children: [
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          padding: const EdgeInsets.fromLTRB(6, 1.5, 6, 1.5),
          decoration: BoxDecoration(color: K.lac2, borderRadius: BorderRadius.circular(6), border: Border.all(color: K.goldEdge, width: 1.5)),
          child: St(t.bvBossTag, size: 10),
        ),
        const SizedBox(width: 6),
        St(e.def.name, size: 14),
      ]),
      const SizedBox(height: 3),
      SizedBox(height: 12, child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: PoolBar(value: e.hp / e.hpMax, height: 12, tick: .5)),
        if (e.shield > 0)
          Positioned.fill(child: LayoutBuilder(builder: (c, box) => Stack(children: [
            Positioned(left: 2, top: 3, height: 6, width: (box.maxWidth - 4) * (e.shield / e.hpMax).clamp(0.0, 1.0),
                child: DecoratedBox(decoration: BoxDecoration(color: const Color(0xD9C8FBFF), borderRadius: BorderRadius.circular(3),
                    boxShadow: const [BoxShadow(color: Color(0xB39AF6FF), blurRadius: 5)]))),
          ]))),
      ])),
      if (chan > 0 || adds || e.phase2) ...[
        const SizedBox(height: 4),
        Wrap(spacing: 4, alignment: WrapAlignment.center, children: [
          if (e.phase2) KitMini(t.bvPhase2, tone: MiniTone.red),
          if (chan > 0) KitMini(t.bvChannelLeft(t.bvAbsoluteZero, chan.toStringAsFixed(1)), tone: MiniTone.violet),
          if (adds) KitMini(t.bvAdds, tone: MiniTone.gold),
        ]),
      ],
    ]));
  }
}

class _ArtsRow extends StatelessWidget {
  final BattleVm vm;
  final VoidCallback onBoss;
  const _ArtsRow(this.vm, {required this.onBoss});
  @override
  Widget build(BuildContext context) {
    final skills = vm.skills;
    return Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final k in skills) ...[_ArtMedallion(k), const SizedBox(width: 6)],
      if (!vm.inDungeon) ...[
        Padding(padding: const EdgeInsets.only(top: 25), child: Container(width: 14, height: 3,
            decoration: BoxDecoration(color: K.goldRim, borderRadius: BorderRadius.circular(2), boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]))),
        const SizedBox(width: 6),
        _BossButton(vm, onTap: onBoss),
      ],
    ]);
  }
}

class _ArtMedallion extends StatelessWidget {
  final SkillVm k;
  const _ArtMedallion(this.k);
  @override
  Widget build(BuildContext context) {
    final pop = k.veil > .9 && k.secs != null ? 1 + 2 * (k.veil - .9) : 1.0;
    Widget face = Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: k.face, border: Border.all(color: K.rose, width: 2.5),
          boxShadow: const [BoxShadow(color: Color(0x8C140804), offset: Offset(0, 3))]),
      foregroundDecoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFD6A443), width: 2)),
      child: ClipOval(child: Stack(alignment: Alignment.center, children: [
        if (k.icon != null) KitImage(k.icon!, width: 40, height: 40) else if (k.locked) const PictIcon(Pict.lock, size: 22, color: K.tanDim2, strokeWidth: 2.8),
        if (k.veil > 0)
          Positioned(left: 0, right: 0, bottom: 0, height: 49 * k.veil, child: const DecoratedBox(decoration: BoxDecoration(
              color: Color(0xB80A0612), border: Border(top: BorderSide(color: Color(0x8CFFE7A0), width: 1.5))))),
        if (k.secs != null) St(k.secs!, size: 16),
      ])),
    );
    if (k.ready) {
      final f = face;
      face = Looping(builder: (c, tm) {
        final w = Kf.wave(tm, 1.6);
        return DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [
            BoxShadow(color: Color.lerp(const Color(0x8CFFE7A0), K.goldEdge, w)!, spreadRadius: 2),
            BoxShadow(color: const Color(0xFFFFD45A).withValues(alpha: .5 + .5 * w), blurRadius: 6 + 8 * w, spreadRadius: 4),
          ]),
          child: f,
        );
      });
    }
    return Semantics(
      label: k.label,
      child: SizedBox(width: 68, height: 76, child: Column(children: [
        Transform.scale(scale: pop, child: SizedBox(width: 54, height: 54, child: Stack(clipBehavior: Clip.none, children: [
          face,
          if (k.cost != null)
            Positioned(right: -6, bottom: -4, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.qi3, Color(0xFF0E5A62)]),
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: K.rose, width: 1.5),
              ),
              child: Text(k.cost!, style: baloo(10, height: 14 / 10)),
            )),
        ]))),
        const SizedBox(height: 2),
        // 60 of the 68 px: neighbouring names keep 14 px apart however long they run (vi, id, es)
        SizedBox(width: 60, child: FittedBox(fit: BoxFit.scaleDown, child: St(k.name, size: 10.5, color: k.color))),
      ])),
    );
  }
}

class _BossButton extends StatelessWidget {
  final BattleVm vm;
  final VoidCallback onTap;
  const _BossButton(this.vm, {required this.onTap});
  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final b = vm.bossBtn;
    final open = b != BossBtn.locked;
    final tag = switch (b) {
      BossBtn.ready => t.bvChallenge,
      BossBtn.fighting => t.bvFighting,
      BossBtn.cooling => vm.bossCountdown,
      BossBtn.locked => '',
    };
    return Pressable(
      onTap: onTap,
      sink: 2,
      semantics: vm.bossLabel,
      child: SizedBox(width: 96, height: 96, child: Column(children: [
        Transform.translate(offset: const Offset(0, -8), child: SizedBox(width: 64, height: 64, child: Stack(clipBehavior: Clip.none, children: [
          if (open)
            Positioned(left: 10, top: 9, child: CropCircle(img: vm.bossSprite, size: 44, imgRect: vm.bossCrop(44), border: 0, ringWidth: 0,
                background: const RadialGradient(center: Alignment(0, -.3), radius: .8, colors: [Color(0xFF3E7FD9), Color(0xFF0E1A3A)]))),
          Positioned.fill(child: KitImage(Art.ui(open ? 'kit/map/node_boss' : 'kit/map/node_boss_locked'))),
        ]))),
        const SizedBox(height: 4), // the tag stands clear of the shield's point
        Transform.translate(offset: const Offset(0, -6), child: open
            ? Container(
                padding: const EdgeInsets.fromLTRB(7, 1.5, 7, 1.5),
                decoration: BoxDecoration(color: b == BossBtn.cooling ? const Color(0xFF4A3E5A) : K.lac2, borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: K.goldEdge, width: 1.5)),
                child: St(tag, size: 11),
              )
            : FittedBox(fit: BoxFit.scaleDown, child: St(vm.bossName, size: 10.5, color: K.dim))),
      ])),
    );
  }
}

/// One loot slot (kit ItemSlot, 46 px): pops in when it lands or its stack grows.
class _LootSlot extends StatelessWidget {
  final LootVm l;
  const _LootSlot(this.l, {super.key});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: .4, end: 1),
        duration: const Duration(milliseconds: 400),
        curve: const Cubic(.3, 1.5, .5, 1),
        builder: (c, k, child) => Opacity(opacity: ((k - .4) / .6).clamp(0.0, 1.0), child: Transform.scale(scale: k, child: child)),
        child: Semantics(label: '${l.name} ${l.count}', child: ItemSlot(icon: l.icon, rarity: l.rarity, size: BattleLayout.slot, count: l.count)),
      );
}

/// Kills: two crossed jian (blade, guard, grip), in the kit's pictogram stroke.
const _crossedSwords = Pict([
  PictShape.path('M5 4l11 11M13 18l5-5M16 16l3 3'),
  PictShape.path('M19 4L8 15M6 13l5 5M8 16l-3 3'),
], stroke: 2.4);

/// The loot panel's header: the title, then this session's kills and the retreat ETA (the dungeon's time
/// left in a run) as icon + number, no words (user 2026-11-29); the words stay in the semantics.
class _LootHeader extends StatelessWidget {
  final BattleVm vm;
  const _LootHeader(this.vm);
  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    Widget stat(Widget icon, String value, String label) => Semantics(label: label, child: Row(mainAxisSize: MainAxisSize.min, children: [
          icon,
          const SizedBox(width: 4),
          Text(value, maxLines: 1, style: baloo(12.5, color: K.cream, height: 1.2)),
        ]));
    return Row(children: [
      St(t.bvLoot, size: 13, color: K.goldEdge),
      const SizedBox(width: 12),
      Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight, child: Row(mainAxisSize: MainAxisSize.min, children: [
        stat(const PictIcon(_crossedSwords, size: 15, color: K.goldEdge), '${vm.sessionKills}', vm.killsText),
        const SizedBox(width: 14),
        vm.inDungeon
            ? stat(const PictIcon(Pict.stopwatch, size: 14, color: K.goldEdge), vm.retreatEta, t.bvTimeLeftLabel(vm.retreatEta))
            : stat(const PictIcon(Pict.retreat, size: 14, color: Color(0xFFFF8A72)), vm.retreatEta, t.bvRetreatLabel(vm.retreatEta)),
      ]))),
    ]);
  }
}

/// The Battle view's lower layout (390 x 844 stage): the arts row under the fighters, then the loot panel
/// down to the activity tiles' fade (y 726) with 3 rows of 5 slots, clear of the Auto button (x 330+).
abstract final class BattleLayout {
  static const artsTop = 424.0, artsHeight = 88.0;
  static const lootTop = 520.0, lootHeight = 206.0;
  static const slot = 46.0, slotGap = 12.0, slotRunGap = 10.0;
  static const cols = 5, rows = 3, lootSlots = cols * rows;
  static const lootLeft = 18.0, lootGridTop = lootTop + 36;
  static const lootGridWidth = cols * slot + (cols - 1) * slotGap; // 278: ends at x 296; Auto starts at x 330
}


/// The retreat's warning: a soft red vignette over the stage (clear centre, red at the edges), its
/// strength the beat's pulse.
class _Vignette extends CustomPainter {
  final double k;
  const _Vignette(this.k);
  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    c.drawRect(r, Paint()
      ..shader = RadialGradient(center: const Alignment(-.3, -.3), radius: 1.1,
          colors: [const Color(0x00C81E14), Color.fromRGBO(200, 30, 20, .16 * k), Color.fromRGBO(170, 16, 10, .62 * k)],
          stops: const [.38, .68, 1]).createShader(r));
  }

  @override
  bool shouldRepaint(_Vignette o) => o.k != k;
}
