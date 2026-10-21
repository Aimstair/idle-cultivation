// F01 Hub · Cultivate: a 1:1 port of design/screens/F01_Hub.dc.html (390 x 844), driven by live
// state through PlayVm. Background = the active Meditation Site (the grounds are the hub
// backgrounds); everything else sits at the board's coordinates.

import 'package:flutter/widgets.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../sheets.dart';
import '../kit/kit.dart';
import '../vm/play_vm.dart';
import 'play_common.dart';

class F01Hub extends StatelessWidget {
  final GameController g;
  const F01Hub(this.g, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final vm = PlayVm(g, t);
    final s = g.state;
    final ground = vm.meditateGround;
    final hero = s.female ? 'hero_f_meditate' : 'hero_m_meditate';
    final heroBox = heroRect(hero, const Rect.fromLTWH(70, 208, 250, 344));

    return SizedBox(
      width: 390,
      height: 844,
      child: Stack(clipBehavior: Clip.none, children: [
        // ===== painted world: the Meditation Site, darkened under the top bar and the tiles
        Positioned.fill(child: KitImage(vm.meditateArt, fit: BoxFit.cover, alignment: Alignment.topCenter, legacy: ground.image)),
        const Positioned(left: 0, top: 0, width: 390, height: 130, child: IgnorePointer(child: ColoredBox(color: Color(0x381E1428)))),
        const Positioned(left: 0, top: 610, width: 390, height: 234, child: IgnorePointer(child: ColoredBox(color: Color(0x521E1428)))),
        // realm aura (circle 195,400 r150)
        const Positioned(left: 45, top: 250, child: IgnorePointer(child: RadialGlow(width: 300, height: 300,
            colors: [Color(0xE6FFE7A0), Color(0x59F5C35A), Color(0x00F5C35A)], stops: [0, .5, 1]))),

        // ===== live VFX behind the cultivator: breath glow and the two halos
        Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) {
          final b = Kf.breathe(tm);
          return Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 55, top: 226, child: Opacity(opacity: b.opacity, child: Transform.scale(scale: b.scale,
                child: const RadialGlow(width: 280, height: 280, colors: [Color(0x80FFE7A0), Color(0x00FFE7A0)])))),
            Positioned(left: 105, top: 200, child: Transform.rotate(angle: Kf.spin(tm, 18),
                child: const DashedCircle(size: 180, width: 2, color: Color(0xD9FFE7A0)))),
            Positioned(left: 121, top: 216, child: Transform.rotate(angle: -Kf.spin(tm, 26),
                child: const DashedCircle(size: 148, width: 1.5, color: Color(0xE6FFF6D6), dotted: true))),
          ]);
        }))),

        // ===== the cultivator: tap = one second of the Qi rate (max 10 taps/s)
        Positioned.fromRect(rect: heroBox, child: Looping(builder: (c, tm) => Transform.translate(
              offset: Offset(0, Kf.bob(tm, 4)),
              child: Semantics(
                button: true,
                label: t.heroTapLabel,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (_) => g.act((sm) => sm.tap()),
                  child: glowImage(Art.char(hero), heroBox, const Color(0x8CFFECBE), 14, legacy: hero),
                ),
              ),
            ))),
        // the golden core pulsing at the dantian
        Positioned(left: 171, top: 378, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm, 3),
            child: const RadialGlow(width: 48, height: 48, colors: [Color(0xD9FFF0B4), Color(0x00FFD678)]))))),

        // ===== live VFX in front: rising motes, drifting petals
        Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) {
          const mx = <double>[150.0, 236, 176, 214, 126, 262], my = <double>[500.0, 510, 490, 500, 470, 480];
          return Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 6; i++)
              Builder(builder: (_) {
                final r = Kf.rise(tm, 4.5, i * .7);
                final cyan = i.isOdd;
                return Positioned(left: mx[i], top: my[i] + r.dy, child: Opacity(opacity: r.opacity.clamp(0.0, 1.0), child: Transform.scale(scale: r.scale,
                    child: Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle,
                        color: cyan ? const Color(0xFFB8E8FF) : const Color(0xFFFFF0B8),
                        boxShadow: [BoxShadow(color: cyan ? const Color(0xE66EB4FF) : const Color(0xE6FFE08A), blurRadius: 8, spreadRadius: 2)])))));
              }),
            for (var i = 0; i < 3; i++)
              Builder(builder: (_) {
                const px = <double>[320.0, 350, 300], py = <double>[150.0, 110, 180];
                final d = Kf.drift(tm, 9, i * 3.0);
                return Positioned(left: px[i] + d.d.dx, top: py[i] + d.d.dy, child: Opacity(opacity: d.opacity.clamp(0.0, 1.0),
                    child: Transform.rotate(angle: d.angle, child: Container(width: 9, height: 6, decoration: const BoxDecoration(color: Color(0xFFF7B6C8),
                        borderRadius: BorderRadius.only(topLeft: Radius.elliptical(5.4, 3.6), bottomRight: Radius.elliptical(5.4, 3.6)))))));
              }),
          ]);
        }))),

        // ===== UI kit: top bar
        ...topBar(context, g, vm),
        ...injuryChip(context, g),

        // next goal bubble
        Positioned(left: 98, top: 84, child: _GoalBubble(vm.goal, t)),

        // left rail
        Positioned(left: 6, top: 90, child: RailIcon(icon: Art.ui('hub/map'), label: t.railMap, onTap: () => _grounds(context))),
        Positioned(left: 6, top: 166, child: RailIcon(icon: Art.ui('hub/alchemy'), label: t.railAlchemy, badge: vm.alchemyBadge,
            onTap: () => soon(context, g, t.railAlchemy))),
        Positioned(left: 6, top: 242, child: RailIcon(icon: Art.ui('hub/gear'), label: t.railGear, badge: vm.gearBadge ? '!' : null,
            onTap: () => g.openOverlay('character'))),
        Positioned(left: 6, top: 318, child: vm.petsUnlocked
            ? RailIcon(icon: Art.ui('hub/pets'), label: t.railPets, onTap: () => soon(context, g, t.railPets))
            : RailIcon(icon: Art.ui('hub/pets'), label: vm.petsAt, locked: true, semantics: t.lockedUntil(t.railPets, vm.petsAt),
                onTap: () => g.audio.sfx('ui_error'))),
        Positioned(left: 6, top: 394, child: RailIcon(icon: Art.ui('hub/mail'), label: t.railMail, badge: vm.mailBadge,
            onTap: () => soon(context, g, t.railMail))),
        if (vm.starterOffer)
          Positioned(left: 6, top: 484, child: RailIcon(icon: Art.ui('hub/starter'), label: t.railStarter, bestValueTag: t.tagBestValue,
              motion: RailMotion.wobble, onTap: () => soon(context, g, t.railStarter))),

        // right rail (84 px pitch so a status tag never touches the label above)
        Positioned(left: 320, top: 90, child: RailIcon(icon: Art.ui('hub/quests'), label: t.railQuests, badge: vm.questsBadge,
            onTap: () => soon(context, g, t.railQuests))),
        Positioned(left: 320, top: 174, child: RailIcon(icon: Art.ui('hub/shop'), label: t.railShop, freeTag: vm.shopFree ? t.tagFree : null,
            onTap: () => soon(context, g, t.railShop))),
        Positioned(left: 320, top: 258, child: RailIcon(icon: Art.ui('hub/event'), label: t.railEvent, chip: vm.eventChip, motion: RailMotion.sway,
            onTap: () => soon(context, g, t.railEvent))),
        Positioned(left: 320, top: 342, child: RailIcon(icon: Art.ui('hub/rebirth'), label: t.railRebirth, onTap: () => soon(context, g, t.railRebirth))),
        Positioned(left: 320, top: 426, child: RailIcon(icon: Art.ui('hub/ranks'), label: t.railRanks, onTap: () => soon(context, g, t.railRanks))),

        // Qi gauge: current / max, no HP pillar on the Hub, no cap, no cost hint
        Positioned(left: 290, top: 296, child: PoolPillar(current: vm.qi, max: vm.qiMax, qi: true, width: 24, height: 206, glow: true,
            semantics: t.qiGaugeLabel(fmtNum(vm.qi), fmtNum(vm.qiMax)))),
        Positioned(left: 262, top: 506, width: 80, child: IgnorePointer(child: Column(children: [
          St(fmtNum(vm.qi), size: 14, color: K.qiText, align: TextAlign.center),
          const SizedBox(height: 3),
          St.thin(t.poolOfMax(fmtNum(vm.qiMax)), size: 11, color: K.qi1, align: TextAlign.center),
        ]))),

        // tap hint (first use) and the "+N" floats
        if (vm.showTapHint) Positioned(left: 0, right: 0, top: 180, child: Center(child: TapHint(t.tapToGatherQi))),
        Positioned.fill(child: TapFloatLayer(floats: [for (final f in g.tapFloats) if (f.kind == 'qi') f], origin: const Offset(228, 372),
            color: K.qi1, format: fmtNum)),

        // location ribbon
        Positioned(left: 77, top: 560, child: LocationRibbon(
          glyph: vm.meditateGlyph,
          name: vm.meditateRibbonName,
          below: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
            St(t.qiPerSecond(fmtNum(vm.qiRate)), size: 15, color: K.qiText),
            const SizedBox(width: 7),
            St(fmtMult(vm.meditateMult), size: 12.5, color: K.goldEdge),
          ]),
          onTap: () => _grounds(context),
          semantics: t.meditateGroundLabel(ground.name, fmtNum(vm.qiRate), fmtMult(vm.meditateMult)),
        )),

        // Breakthrough: only the destination, always the same look
        Positioned(left: 60, top: 620, child: HeroPlaque(
          kind: PlaqueKind.breakthrough,
          glyph: t.breakthroughGlyph,
          title: t.breakthrough,
          destination: t.toDestination(vm.qiDestination),
          semantics: t.breakthroughLabel(vm.qiDestination),
          onTap: () => _breakthrough(context),
        )),

        // Auto (Routine)
        Positioned(left: 330, top: 660, child: AutoButton(
          label: s.autoRoutine ? t.auto : t.autoOff,
          on: s.autoRoutine,
          semantics: t.autoLabel(s.autoRoutine ? t.routineOn : t.routineOff),
          onTap: () => g.act((sm) => sm.s.autoRoutine = !sm.s.autoRoutine, sfx: 'ui_tap'),
        )),

        // activities
        ...tiles(g, vm, TileKind.cultivate),
        toastLane(g),
      ]),
    );
  }

  void _grounds(BuildContext context) {
    g.audio.sfx('ui_tap');
    showGrounds(context, g);
  }

  /// F01: a level breakthrough spends the cost when current Qi covers it (tap again to chain);
  /// otherwise (short, gate, pill, tribulation) the breakthrough sheet reveals the cost.
  void _breakthrough(BuildContext context) {
    final st = g.sim.qiStatus;
    if (st == BtStatus.ready && g.state.level < 9) {
      g.act((sm) => sm.attemptQi());
    } else {
      g.audio.sfx('ui_tap');
      showBreakthrough(context, g);
    }
  }
}

/// The Next Goal bubble (`hub/bubble_goal`, 216 x 80).
class _GoalBubble extends StatelessWidget {
  final GoalVm goal;
  final L10n t;
  const _GoalBubble(this.goal, this.t);
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: t.goalLabel(goal.text.replaceAll('\n', ' '), goal.count),
        child: SizedBox(
          width: 216,
          height: 80,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: KitImage(Art.ui('hub/bubble_goal'))),
            Positioned(left: 14, width: 82, top: 7, child: St(t.nextGoal, size: 11.5, align: TextAlign.center)),
            Positioned(left: 14, top: 26, width: 140, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 140, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                  child: Text(goal.text, maxLines: 2, softWrap: false, style: nunito(11.5, weight: FontWeight.w800, height: 1.1)))),
              const SizedBox(height: 5),
              Row(children: [
                Expanded(child: GoalBar(goal.progress)),
                const SizedBox(width: 6),
                St(goal.count, size: 11, color: K.goldEdge),
              ]),
            ])),
            if (goal.rewardJade != null)
              Positioned(left: 170, top: 13, width: 30, height: 30, child: Stack(clipBehavior: Clip.none, children: [
                KitImage(Art.ui('hub/cur_jade'), width: 30, height: 30),
                Positioned(right: -6, bottom: -3, child: St(t.goalReward('${goal.rewardJade}'), size: 10.5)),
              ])),
            Positioned(left: 162, top: 47, child: Pressable(
              onTap: goal.go,
              semantics: t.goalGo,
              child: SizedBox(width: 44, height: 24, child: Stack(children: [
                Positioned.fill(child: KitImage(Art.ui('hub/btn_go'))),
                Positioned.fill(child: Padding(padding: const EdgeInsets.only(bottom: 2), child: Center(child: St(t.goalGo, size: 12)))),
              ])),
            )),
          ]),
        ),
      );
}

