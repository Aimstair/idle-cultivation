// F02 Train · Body: a 1:1 port of design/screens/F02_Train.dc.html (390 x 844), driven by live
// state through PlayVm. Background = the active Training Ground.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../sheets.dart';
import '../modals/breakthrough_flow.dart';
import '../modals/f71_toasts.dart' show ToastPlaces;
import '../vm/cosmetics_vm.dart' show heroAuraColor;
import '../kit/kit.dart';
import '../vm/play_vm.dart';
import 'play_common.dart';
import 'recovery_chip.dart';

class F02Train extends StatelessWidget {
  final GameController g;
  const F02Train(this.g, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final vm = PlayVm(g, t);
    final ground = vm.trainGround;
    // the training pose in the realm robe and worn dye (vm/hero_look.dart), where the board stands the hero
    final (look: hero, box: heroBox) = placeHero(g, 'train', const Rect.fromLTWH(90, 178, 210, 315), refPose: 'stand');
    final cur = vm.stage(vm.bodyStage);
    final heroW = Stack(clipBehavior: Clip.none, children: [
      Positioned.fromRect(rect: heroBox, child: Semantics(
        button: true,
        label: t.trainHeroTapLabel,
        child: HeroTap(
          g,
          ripple: const Color(0xFFD8CCFF),
          dantian: Offset(197 - heroBox.left, 350 - heroBox.top),
          child: heroGlow(hero, heroBox, heroAuraColor(g.sim) ?? const Color(0x99968CDC), 12, filter: saturate(.92)) /* worn aura (vm/cosmetics_vm.dart) */,
        ),
      )),
      // meridian chart over the body: tempered layers glow
      Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) => CustomPaint(painter: _Meridians(vm.layer, tm))))),
    ]);

    return SizedBox(
      width: 390,
      height: 844,
      child: Stack(clipBehavior: Clip.none, children: [
        // ===== painted world: the Training Ground (breathing slowly, its light and particles: kit/ambient.dart)
        // full bleed past the stage on taller / wider phones (kit/bleed.dart)
        Positioned.fill(child: Bleed(child: GroundAmbience(ground.id, child: KitImage(vm.trainArt, fit: BoxFit.cover, alignment: Alignment.topCenter)))),
        const Positioned(left: 0, top: 0, width: 390, height: 150, child: IgnorePointer(child: EdgeBand.top(outer: Color(0x801A0804), child: DecoratedBox(decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x801A0804), Color(0x001A0804)])))))),

        // ===== live VFX behind the cultivator: tempering aura, steam
        Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) {
          final b = Kf.breathe(tm);
          const sx = <double>[40.0, 300, 120], sy = <double>[560.0, 540, 600];
          return Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 65, top: 210, child: Opacity(opacity: b.opacity, child: Transform.scale(scale: b.scale,
                child: const RadialGlow(width: 260, height: 300, colors: [Color(0x8C8C7BD9), Color(0x008C7BD9)])))),
            for (var i = 0; i < 3; i++)
              Builder(builder: (_) {
                final k = Kf.phase(tm, 6, i * 2.0);
                final e = Kf.easeOut(k);
                final op = k < .2 ? .5 * k / .2 : .5 * (1 - (k - .2) / .8);
                return Positioned(left: sx[i], top: sy[i] - 90 * e, child: Opacity(opacity: op.clamp(0.0, 1.0), child: Transform.scale(
                    scale: .8 + .7 * e, child: const RadialGlow(width: 40, height: 26, colors: [Color(0xBFFFECDC), Color(0x00FFECDC)]))));
              }),
          ]);
        }))),

        // ===== the cultivator, standing on the ground's floor (tap = one second of Tempering), breathing:
        // a 1.2 % swell from the feet every 4 s, the meridian chart breathing with the body. A tap squashes
        // softly and sends a violet qi ring from the lower dantian (197, 350; the Train palette is violet)
        Positioned.fill(child: Looping(builder: (c, tm) => Transform.scale(
              scale: 1 + .012 * Kf.wave(tm, 4),
              alignment: Alignment(heroBox.center.dx / 195 - 1, heroBox.bottom / 422 - 1),
              child: heroW,
            ))),
        Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) {
          const mx = <double>[150.0, 236, 176, 214, 126], my = <double>[470.0, 480, 460, 470, 440];
          return Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 5; i++)
              Builder(builder: (_) {
                final r = Kf.rise(tm, 4.8, i * .9);
                return Positioned(left: mx[i], top: my[i] + r.dy, child: Opacity(opacity: r.opacity.clamp(0.0, 1.0), child: Transform.scale(scale: r.scale,
                    child: Container(width: 5, height: 5, decoration: const BoxDecoration(shape: BoxShape.circle, color: K.vio1,
                        boxShadow: [BoxShadow(color: Color(0xF28C7BD9), blurRadius: 8, spreadRadius: 2)])))));
              }),
          ]);
        }))),

        // ===== top bar (the Hub's)
        ...topBar(context, g, vm),
        ...injuryChip(context, g),

        // ===== body header: stage seal, stage + layer, 9 layer pips, Tempering/s chip
        // (6 px under the board's y: the top bar sits 9 px lower on phones, kit/hub_bar.dart)
        Positioned(left: 12, top: 94, child: Seal(cur.hanzi, size: 46, fontSize: 18)),
        Positioned(left: 68, top: 94, child: St(vm.bodyTitle, size: 21)),
        Positioned(left: 69, top: 122, child: Semantics(label: t.layerOfNineLabel('${vm.layer}'), child: LayerPips(vm.layer))),
        // the board puts this label at x 250, over the 9th pip; it sits right after the pips instead
        Positioned(left: 279, top: 124, child: St.thin(t.layerOfNine('${vm.layer}'), size: 10.5, color: K.vioText)),

        // ===== left rail: the stage ladder
        ..._ladder(vm, t),

        // ===== right rail: HP pool (current / max, no cap line, no cost tick)
        Positioned(left: 340, top: 172, child: PoolPillar(current: vm.hp, max: vm.hpMax, qi: false, width: 26, height: 212,
            semantics: t.hpGaugeLabel(fmtNum(vm.hp), fmtNum(vm.hpMax)))),
        Positioned(left: 316, top: 392, width: 68, child: IgnorePointer(child: Column(children: [
          CountUp(vm.hp, format: fmtNum, build: (s) => St(s, size: 15, color: K.hp1, align: TextAlign.center)),
          const SizedBox(height: 3),
          St.thin(t.poolOfMax(fmtNum(vm.hpMax)), size: 11, color: K.hpText, align: TextAlign.center),
        ]))),

        // ===== tap hint + "+N" floats
        if (vm.showTapHint) Positioned(left: 0, right: 0, top: 490, child: Center(child: TapHint(t.tapToTrainFaster, style: TapHintStyle.train))),
        Positioned.fill(child: TapFloatLayer(floats: [for (final f in g.tapFloats) if (f.kind != 'qi') f], origin: const Offset(236, 330),
            color: K.vio1, format: fmtGain)),

        // ===== exercises · bath · beast blood
        ..._medallions(context, vm, t),

        // ===== Training Ground ribbon
        Positioned(left: 77, top: 588, child: LocationRibbon(
          glyph: '炼',
          name: ground.name,
          nameSize: 13,
          nameLeft: 58,
          nameWidth: 128,
          nameTop: 14,
          onTap: () => openGrounds(g, 'train'),
          semantics: t.trainGroundLabel(ground.name, fmtMult(vm.trainMult)),
        )),

        // ===== Temper Through: only the destination, the cost appears after the tap
        Positioned(left: 60, top: 622, child: HeroPlaque(
          kind: PlaqueKind.temper,
          glyph: t.temperGlyph,
          title: t.temperThrough,
          destination: t.toDestination(vm.bodyDestination),
          semantics: t.temperLabel(vm.bodyDestination),
          onTap: () => _temper(context),
        )),

        // ===== after a retreat: recovering, back to battle at the resume point (recovery_chip.dart)
        resumeTick(g),
        recoveryChip(g, context, top: 146),

        // ===== activity tiles (Train active)
        ...tiles(g, vm, TileKind.train),
        toastLane(g, at: ToastPlaces.train),
      ]),
    );
  }

  /// F02: a layer breakthrough spends its cost from current HP (layers chain); short HP warns first
  /// (F04, HP), layer 9 opens the stage gate (F05).
  void _temper(BuildContext context) => openBodyBreakthrough(g);

  /// The stage ladder, 8 px in from the board's x 4 so the labels clear the screen edge on phones.
  List<Widget> _ladder(PlayVm vm, L10n t) {
    final st = vm.bodyStage;
    final prev = st >= 0 ? vm.stage(st - 1) : null;
    final cur = vm.stage(st), next = vm.stage(st + 1);
    return [
      if (prev != null) ...[
        Positioned(left: 12, top: 156, child: _Rung(prev, _palette(st - 1), done: true, label: t.stageTempered(prev.name))),
        Positioned(left: 44, top: 222, child: const _Connector(lit: true)),
      ],
      Positioned(left: 12, top: 246, child: _Rung(cur, _palette(st), current: true, label: t.stageCurrent(cur.name))),
      Positioned(left: 44, top: 322, child: const _Connector(lit: false)),
      Positioned(left: 12, top: 348, child: _Rung(next, const [], locked: true, label: t.stageNextLocked(next.name))),
    ];
  }

  /// Medallion colours per body stage (the board draws Copper Skin copper and Iron Bone steel).
  /// Mortal Body, Silver Marrow and Jade Flesh follow 02-Body's look table (assumption).
  static List<Color> _palette(int stage) => switch (stage) {
        < 0 => const [Color(0xFFC9A27A), Color(0xFF6A4A2A)],
        0 => const [Color(0xFFC07A3E), Color(0xFF6A3414)],
        1 => const [Color(0xFFCFD6E4), Color(0xFF7E8698), Color(0xFF4E5668)],
        2 => const [Color(0xFFFFFFFF), Color(0xFFCFD6E4), Color(0xFF7E8698)],
        3 => const [K.jade1, K.jade2, K.jade3],
        _ => const [Color(0xFFFFF2A0), Color(0xFFE8B23A), Color(0xFF8A5A10)], // Golden Body (02-Body: golden skin glow)
      };

  List<Widget> _medallions(BuildContext context, PlayVm vm, L10n t) {
    final bath = vm.bath, blood = vm.blood;
    return [
      // the board's three exercise medallions: a window over the unlocked exercises (6 in v1.0) and the
      // next locked one as its "unlocks at" hint, paged with ‹ › when there are more
      Positioned(left: 0, top: 516, width: 226, height: 80, child: _ExerciseWindow(g, vm.exerciseRow)),
      Positioned(left: 194, top: 544, child: IgnorePointer(child: Transform.rotate(angle: math.pi / 2,
          child: KitImage(Art.ui('kit/controls/divider_small'), width: 60, height: 12, opacity: .9)))),
      Positioned(left: 231, top: 524, child: _Medallion(
        icon: bath.icon,
        chip: bath.active ? t.bathActiveChip(fmtNum(bath.mult), '${bath.minutesLeft}') : t.ownedChip('${bath.owned}'),
        chipColor: bath.active ? K.vio1 : K.white,
        glow: bath.active,
        dim: !bath.active && bath.owned == 0,
        label: bath.active ? t.bathActiveLabel(bath.name, fmtNum(bath.mult), '${bath.minutesLeft}') : t.ownedLabel(bath.name, '${bath.owned}'),
        onTap: () {
          if (bath.active || bath.owned == 0) return g.audio.sfx('ui_error');
          g.act((sm) => sm.useBath(bath.id), sfx: 'ui_tap');
        },
      )),
      Positioned(left: 293, top: 524, child: _Medallion(
        icon: blood.icon,
        chip: t.ownedChip('${blood.owned}'),
        dim: blood.owned == 0,
        label: t.ownedLabel(blood.name, '${blood.owned}'),
        onTap: () {
          if (blood.owned == 0) return g.audio.sfx('ui_error');
          if (g.sim.bloodNeededForGate(blood.id)) {
            g.audio.sfx('ui_error');
            showSoon(context, g, blood.name, t.bloodGateWarning(blood.name));
            return;
          }
          g.act((sm) => sm.consumeBlood(blood.id), sfx: 'ui_tap');
        },
      )),
    ];
  }
}


/// The exercise medallions (F02 shows three): the unlocked exercises plus the next locked one, three at
/// a time. The window opens on the active exercise; ‹ › page it when there are more than three.
class _ExerciseWindow extends StatefulWidget {
  final GameController g;
  final List<ExerciseVm> all;
  const _ExerciseWindow(this.g, this.all);
  @override
  State<_ExerciseWindow> createState() => _ExerciseWindowState();
}

class _ExerciseWindowState extends State<_ExerciseWindow> {
  int? _start;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final g = widget.g;
    final unlocked = [for (final e in widget.all) if (e.unlocked) e];
    final next = widget.all.where((e) => !e.unlocked).firstOrNull;
    final list = [...unlocked, ?next];
    final maxStart = math.max(0, list.length - 3);
    final active = list.indexWhere((e) => e.active);
    final start = (_start ?? (active < 0 ? 0 : active - 1)).clamp(0, maxStart);
    const xs = <double>[25.0, 87, 149];
    void page(int d) {
      g.audio.sfx('ui_page');
      setState(() => _start = (start + d).clamp(0, maxStart));
    }

    return Stack(clipBehavior: Clip.none, children: [
      for (var i = 0; i < 3 && start + i < list.length; i++)
        Builder(builder: (_) {
          final e = list[start + i];
          return Positioned(left: xs[i], top: 8, child: _Medallion(
            icon: e.icon,
            chip: e.unlocked ? t.masteryChip('${e.mastery}') : t.exerciseAtChip(e.unlockStage),
            on: e.active,
            star: e.focus,
            dim: !e.unlocked,
            label: !e.unlocked
                ? t.exerciseLocked(e.name, e.unlockStage)
                : [e.active ? t.exerciseActiveLabel(e.name, '${e.mastery}') : t.exerciseLabel(e.name, '${e.mastery}'),
                    if (e.focus) t.exerciseFocusSuffix].join(', '),
            onTap: () => e.unlocked ? g.act((sm) => sm.setExercise(e.id), sfx: 'ui_tap') : g.audio.sfx('ui_error'),
          ));
        }),
      if (start > 0) Positioned(left: 3, top: 22, child: _Pager(left: true, semantics: t.exercisePrev, onTap: () => page(-1))),
      if (start < maxStart) Positioned(left: 200, top: 22, child: _Pager(left: false, semantics: t.exerciseNext, onTap: () => page(1))),
    ]);
  }
}

/// A small ‹ / › tab beside the exercise medallions (rosewood, gold rim).
class _Pager extends StatelessWidget {
  final bool left;
  final String semantics;
  final VoidCallback onTap;
  const _Pager({required this.left, required this.semantics, required this.onTap});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        semantics: semantics,
        child: Container(
          width: 18,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: KGrad.roseV,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: K.goldRim, width: 1.5),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1), BoxShadow(color: K.shadow50, offset: Offset(0, 2))],
          ),
          child: St(left ? '‹' : '›', size: 17, color: K.goldEdge, align: TextAlign.center),
        ),
      );
}

/// One rung of the stage ladder (`.stg`, 76 x 84): tempered (46 px, jade tick), current (56 px, gold
/// ring, violet pulse), next (46 px, dashed, locked).
class _Rung extends StatelessWidget {
  final StageVm stage;
  final List<Color> palette;
  final bool done, current, locked;
  final String label;
  const _Rung(this.stage, this.palette, {this.done = false, this.current = false, this.locked = false, required this.label});

  @override
  Widget build(BuildContext context) {
    final d = current ? 56.0 : 46.0;
    final glyph = Text(stack2(stage.hanzi), textAlign: TextAlign.center,
        style: brush(current ? 18 : 16, color: locked ? K.dim : K.cream, height: .92).copyWith(shadows: KOutline.drop15));
    final disc = Container(
      width: d,
      height: d,
      alignment: Alignment.center,
      decoration: locked
          ? const BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Color(0xFF2A1F33), Color(0xFF140C1A)]),
              boxShadow: [BoxShadow(color: K.shadow, offset: Offset(0, 3))])
          : BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: palette, stops: palette.length == 3 ? const [0, .7, 1] : null),
              border: Border.all(color: K.rose, width: 2.5),
              boxShadow: current
                  ? const [BoxShadow(color: K.shadow, offset: Offset(0, 3), spreadRadius: 5), BoxShadow(color: K.goldRim, spreadRadius: 5),
                      BoxShadow(color: K.rose, spreadRadius: 3)]
                  : const [BoxShadow(color: K.shadow, offset: Offset(0, 3))],
            ),
      child: Stack(alignment: Alignment.center, children: [
        if (!locked) ...[
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, gradient: KGrad.hilite(current ? .6 : .55)))),
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle,
              border: Border.all(color: current ? const Color(0xE6FFE7A0) : const Color(0xCCFFE7A0), width: 2)))),
        ],
        if (locked) const Positioned.fill(child: DashedCircle(size: 46, width: 2.5, color: K.roseRim)),
        glyph,
      ]),
    );
    return Semantics(
      label: label,
      child: SizedBox(
        width: 76,
        height: 84,
        child: Stack(clipBehavior: Clip.none, children: [
          if (current)
            Positioned(left: 4, top: -8, child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
                child: const RadialGlow(width: 68, height: 68, colors: [Color(0xCCE6DCFF), Color(0x008C7BD9)])))),
          Positioned(left: (76 - d) / 2, top: current ? -2 : 4, child: disc),
          if (done)
            Positioned(left: 46, top: 34, child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: KGrad.medJade, border: Border.all(color: K.rose, width: 2)),
              child: const CustomPaint(painter: _Tick()),
            )),
          if (locked) Positioned(left: 44, top: 30, child: KitImage(Art.ui('kit/map/lock_badge'), width: 22, height: 22)),
          Positioned(left: -6, right: -6, top: current ? 60 : 56, child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: St(stage.name,
              size: current ? 12 : 11, color: current ? K.white : locked ? K.tanDim : K.tan, align: TextAlign.center)))),
        ]),
      ),
    );
  }
}

class _Tick extends CustomPainter {
  const _Tick();
  @override
  void paint(Canvas c, Size s) {
    // svg 10 x 10 (24 viewBox) centred in the 14 px inner disc
    c.translate((s.width - 10) / 2, (s.height - 10) / 2);
    c.scale(10 / 24);
    c.drawPath(Path()..moveTo(5, 12)..lineTo(10, 17)..lineTo(19, 7), Paint()
      ..color = K.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(_Tick o) => false;
}

/// The ladder's connector (12 x 24): gold when tempered, dashed dim gold towards the next stage.
class _Connector extends StatelessWidget {
  final bool lit;
  const _Connector({required this.lit});
  @override
  Widget build(BuildContext context) => CustomPaint(size: const Size(12, 24), painter: _ConnPainter(lit));
}

class _ConnPainter extends CustomPainter {
  final bool lit;
  _ConnPainter(this.lit);
  @override
  void paint(Canvas c, Size s) {
    c.drawLine(const Offset(6, 2), const Offset(6, 22), Paint()
      ..color = K.rose
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round);
    final p = Paint()
      ..color = lit ? K.goldRim : K.roseRim
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    if (lit) {
      c.drawLine(const Offset(6, 2), const Offset(6, 22), p);
    } else {
      for (var y = 2.0; y < 22; y += 6) {
        c.drawLine(Offset(6, y), Offset(6, math.min(22, y + 3)), p);
      }
    }
  }

  @override
  bool shouldRepaint(_ConnPainter o) => o.lit != lit;
}

/// `.ex` medallion (52 x 66): round rosewood disc with a 40 px icon, the level chip at y 44; `.on`
/// turns violet with a glow, ★ marks the ground's focus exercise.
class _Medallion extends StatelessWidget {
  final String icon, chip, label;
  final bool on, star, glow, dim;
  final Color chipColor;
  final VoidCallback onTap;
  const _Medallion({required this.icon, required this.chip, required this.label, required this.onTap, this.on = false, this.star = false,
      this.glow = false, this.dim = false, this.chipColor = K.white});

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        semantics: label,
        child: SizedBox(
          width: 52,
          height: 66,
          child: Stack(clipBehavior: Clip.none, children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: on ? const [K.vio2, K.vio3, Color(0xFF3A2A80)] : const [K.rose1, K.rose],
                    stops: on ? const [0, .7, 1] : null),
                border: Border.all(color: K.rose, width: 2.5),
                boxShadow: [
                  const BoxShadow(color: K.shadow, offset: Offset(0, 3)),
                  if (glow) const BoxShadow(color: Color(0xB38C7BD9), blurRadius: 10),
                  if (on) const BoxShadow(color: Color(0xBF8C7BD9), blurRadius: 14, spreadRadius: 4),
                  if (on) const BoxShadow(color: K.rose, spreadRadius: 3),
                ],
              ),
              child: Stack(children: [
                Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, gradient: KGrad.hilite(on ? .5 : .45)))),
                Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle,
                    border: Border.all(color: on ? const Color(0xE6FFE7A0) : const Color(0xCCFFE7A0), width: 2)))),
                Positioned(left: 3.5, top: 2.5, child: KitImage(icon, width: 40, height: 40, opacity: dim ? .5 : 1)),
              ]),
            ),
            if (star) Positioned(right: -5, top: -6, child: KitImage(Art.ui('kit/map/star_full'), width: 20, height: 20, dropShadow: const Offset(0, 1),
                dropColor: K.shadow50)),
            Positioned(left: -14, right: -14, top: 44, child: Center(child: Container(
              padding: const EdgeInsets.fromLTRB(6, 0.5, 6, 0.5),
              decoration: BoxDecoration(
                gradient: on ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.vio2, K.vio3]) : KGrad.roseV,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: K.goldRim, width: 1.5),
                boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)],
              ),
              child: St.thin(chip, size: 10.5, color: on ? K.white : chipColor),
            ))),
          ]),
        ),
      );
}

/// The meridian chart over the standing hero (board coordinates): dashed channels, one glowing
/// point per tempered layer (layers 1-6 the board's lit points, 7-9 the hollow ones).
class _Meridians extends CustomPainter {
  final int lit;
  final double t;
  _Meridians(this.lit, this.t);

  static const _layers = <List<List<double>>>[
    [[194, 256, 9]], [[194, 276, 8]], [[158, 293, 9]], [[232, 293, 9]], [[197, 328, 12]], [[197, 350, 9]],
    [[176, 420, 9], [213, 420, 9]], [[160, 470, 9]], [[232, 470, 9]],
  ];

  @override
  void paint(Canvas c, Size s) {
    final line = Paint()
      ..color = const Color(0xF27E6ACF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final paths = [
      Path()..moveTo(194, 276)..cubicTo(190, 300, 200, 320, 197, 350),
      Path()..moveTo(158, 293)..cubicTo(150, 310, 144, 325, 142, 338)..cubicTo(140, 352, 138, 366, 138, 379),
      Path()..moveTo(232, 293)..cubicTo(240, 310, 246, 325, 248, 338)..cubicTo(250, 352, 248, 366, 247, 379),
      Path()..moveTo(197, 350)..cubicTo(190, 372, 180, 396, 176, 420),
      Path()..moveTo(197, 350)..cubicTo(204, 372, 212, 396, 213, 420),
    ];
    for (final p in paths) {
      // stroke-dasharray 3 4
      for (final m in p.computeMetrics()) {
        for (var d = 0.0; d < m.length; d += 7) {
          c.drawPath(m.extractPath(d, math.min(m.length, d + 3)), line);
        }
      }
    }
    // the small joint dots (always lit, as drawn)
    final dot = Paint()..color = const Color(0xE6E6DCFF);
    for (final o in const [Offset(142, 338), Offset(248, 338), Offset(138, 379), Offset(247, 379)]) {
      c.drawCircle(o, 3, dot);
    }
    for (var i = 0; i < _layers.length; i++) {
      for (final pt in _layers[i]) {
        final o = Offset(pt[0], pt[1]);
        if (i < lit) {
          final tw = Kf.twinkle(t, 2.4, i * .4);
          final r = pt[2] * tw.scale;
          final g = Paint()
            ..shader = RadialGradient(colors: [K.white, const Color(0xFFC9BEFF), const Color(0xCC8C7BD9), const Color(0x005A48B0)],
                stops: const [0, .3, .6, 1]).createShader(Rect.fromCircle(center: o, radius: r));
          c.saveLayer(Rect.fromCircle(center: o, radius: r + 1), Paint()..color = Color.fromRGBO(255, 255, 255, tw.opacity));
          c.drawCircle(o, r, g);
          c.restore();
        } else {
          c.drawCircle(o, 3.2, Paint()
            ..color = const Color(0xB3C9BEFF)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Meridians o) => o.lit != lit || o.t != t;
}
