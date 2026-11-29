// F01 Hub · Cultivate: a 1:1 port of design/screens/F01_Hub.dc.html (390 x 844), driven by live
// state through PlayVm. Background = the active Meditation Site (the grounds are the hub
// backgrounds); everything else sits at the board's coordinates.

import 'package:flutter/widgets.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../modals/breakthrough_flow.dart';
import '../vm/cosmetics_vm.dart' show heroAuraColor;
import '../kit/kit.dart';
import '../vm/play_vm.dart';
import 'play_common.dart';
import 'recovery_chip.dart';
import 'hub_status.dart';
import '../../play_view.dart' show PlayView;

class F01Hub extends StatelessWidget {
  final GameController g;
  const F01Hub(this.g, {super.key});

  /// The side rails (both sides): 12 px from the screen edge, the first icon at y 90, one 76 px step.
  static const railEdge = 12.0, railTop = 90.0, railStep = 76.0;
  /// The room above an icon with a ribbon tag on top (Shop's FREE, Event's timer chip) and above the
  /// Starter box's tilted "Best Value!" tag.
  static const _tag = 8.0, _tagTilted = 14.0;

  /// The Qi gauge: x 286-310 (its well 289-307), from y 240 (the drop on top from y 218) to y 346; the
  /// reading right-aligned to x 310 from y 180.
  static const _qiLeft = 286.0, _qiRight = 310.0, _qiTop = 240.0, _qiBottom = 346.0, _qiReadTop = 180.0;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final vm = PlayVm(g, t);
    final ground = vm.meditateGround;
    // the realm robe in the worn dye (vm/hero_look.dart), on the board's feet line, its body (the lotus)
    // on the screen's centre line x 195 whatever the robe (user, 2026-11-29: the sprites' boxes are
    // uneven, kit/hero_image.dart heroAxis)
    final (look: hero, box: heroBox) = placeHero(g, 'meditate', const Rect.fromLTWH(70, 208, 250, 344), centreX: 195);
    // the cultivator, built once so the bob below only moves it: tap = one second of the Qi rate; a tap
    // squashes softly and sends a gold qi ring from the dantian (the core glow at 195, 402)
    final heroW = Semantics(
      button: true,
      label: t.heroTapLabel,
      child: HeroTap(
        g,
        ripple: const Color(0xFFFFE7A0),
        dantian: Offset(195 - heroBox.left, 402 - heroBox.top),
        child: heroGlow(hero, heroBox, heroAuraColor(g.sim) ?? const Color(0x8CFFECBE), 14) /* worn aura (vm/cosmetics_vm.dart) */,
      ),
    );

    return SizedBox(
      width: 390,
      height: 844,
      child: Stack(clipBehavior: Clip.none, children: [
        // ===== painted world: the Meditation Site (breathing slowly, its light and particles: kit/ambient.dart),
        // darkened under the top bar and the tiles
        // full bleed past the stage on taller / wider phones (kit/bleed.dart)
        Positioned.fill(child: Bleed(child: GroundAmbience(ground.id, child: KitImage(vm.meditateArt, fit: BoxFit.cover, alignment: Alignment.topCenter)))),
        // the darker bands under the top bar and the tiles reach the phone's edges too
        const Positioned(left: 0, top: 0, width: 390, height: 130, child: IgnorePointer(child: Bleed(bottom: false, child: ColoredBox(color: Color(0x381E1428))))),
        const Positioned(left: 0, top: 610, width: 390, height: 234, child: IgnorePointer(child: Bleed(top: false, child: ColoredBox(color: Color(0x521E1428))))),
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
        Positioned.fromRect(rect: heroBox, child: Looping(builder: (c, tm) => Transform.translate(offset: Offset(0, Kf.bob(tm, 4)), child: heroW))),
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

        // the launch event's lanterns hanging from the Next Goal sign (decoration, only while the event runs;
        // not while the first-use tap hint or the wider way-back chip sits under the sign)
        if (vm.eventLanterns && !vm.showTapHint && !PlayView.recovering(g.state)) const Positioned.fill(child: HubLanterns()),

        // ===== UI kit: top bar
        ...topBar(context, g, vm, menu: false), // the Menu fan is the right rail's first icon
        // status row: active buffs (the sheet lists them all) and injuries
        ...statusRow(context, g),

        // next goal bubble, centred between the rails (11 px clear of each)
        Positioned(left: 87, top: 92, child: GestureDetector(onTap: () => _open('/quests?tab=path'), child: _GoalBubble(vm.goal, t))), // the bubble opens the Path tab, Go! jumps

        // side rails (14-UI-Tutorial §1.3): icons appear as their systems unlock (00-Registry §1); Pets shows
        // locked until NS 1; the M2 systems (Mail, Event, Ranks) stand as on the board. During the first
        // tutorial steps (F64 board) only the Menu fan shows (it was in the top bar, always reachable).
        ..._rails(context, vm, t),

        // Qi gauge: current / max, no HP pillar on the Hub, no cap, no cost hint. With the cultivator centred
        // and the right rail mirroring the left (user, 2026-11-29) the gauge stands where the body is narrow,
        // beside the head and shoulders (the robe and the lotus reach x 320 lower down): its well (x 289-307)
        // stays 4 px clear of every robe's outline down to y 346 and the rail starts at x 314. The reading
        // sits on top, right-aligned to the gauge, under the Next Goal sign.
        Positioned(left: _qiLeft, top: _qiTop, child: PoolPillar(current: vm.qi, max: vm.qiMax, qi: true, width: 24, height: _qiBottom - _qiTop,
            glow: true, semantics: t.qiGaugeLabel(fmtNum(vm.qi), fmtNum(vm.qiMax)))),
        Positioned(right: 390 - _qiRight, top: _qiReadTop, child: IgnorePointer(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          CountUp(vm.qi, format: fmtNum, build: (s) => St(s, size: 14, color: K.qiText, align: TextAlign.right)),
          const SizedBox(height: 3),
          St.thin(t.poolOfMax(fmtNum(vm.qiMax)), size: 11, color: K.qi1, align: TextAlign.right),
        ]))),

        // tap hint (first use) and the "+N" floats
        // centred over the head; a long one (Indonesian) moves left to keep clear of the Qi reading
        if (vm.showTapHint && !PlayView.recovering(g.state))
          Positioned(left: 0, right: 0, top: 180, height: 26, child: CustomSingleChildLayout(delegate: const _HintLayout(), child: FittedBox(fit: BoxFit.scaleDown, child: TapHint(t.tapToGatherQi)))),
        // a Mortal Body's retreat rests here: back to battle at the resume point (recovery_chip.dart)
        recoveryChip(g, context, top: 174),
        Positioned.fill(child: TapFloatLayer(floats: [for (final f in g.tapFloats) if (f.kind == 'qi') f], origin: const Offset(228, 372),
            color: K.qi1, format: fmtGain)),

        // location ribbon
        Positioned(left: 77, top: 560, child: LocationRibbon(
          glyph: vm.meditateGlyph,
          name: vm.meditateRibbonName,
          onTap: () => openGrounds(g, 'meditate'),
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
          label: g.sim.autoOn ? t.auto : t.autoOff,
          on: g.sim.autoOn,
          semantics: t.autoLabel(g.sim.autoOn ? t.routineOn : t.routineOff),
          onTap: () => g.sim.routinesUnlocked ? g.router?.push('/routine') : g.act((sm) => sm.toggleAuto(), sfx: 'ui_tap'),
        )),

        // activities
        ...tiles(g, vm, TileKind.cultivate),
        toastLane(g),
      ]),
    );
  }

  /// The two side rails mirror each other (user, 2026-11-29; supersedes the board's 84 px right pitch
  /// and x 312): 12 px from each screen edge (left 12, right 314), one 76 px step, and an icon carrying a
  /// ribbon tag on top (Shop's FREE, Event's timer, Starter's Best Value) gets the tag's room above it so
  /// the tag never touches the label over it.
  List<Widget> _rails(BuildContext context, PlayVm vm, L10n t) {
    final left = <(Widget, double)>[
      if (vm.mapRail) (RailIcon(icon: Art.ui('hub/map'), label: t.railMap, onTap: () {
        g.audio.sfx('ui_tap');
        g.router?.push('/map');
      }), 0),
      if (vm.alchemyRail) (RailIcon(icon: Art.ui('hub/alchemy'), label: t.railAlchemy, badge: vm.alchemyBadge,
          onTap: () => g.router?.push('/life/workers')), 0),
      if (vm.gearRail) (RailIcon(icon: Art.ui('hub/gear'), label: t.railGear, badge: vm.gearBadge ? '!' : null,
          onTap: () => g.openOverlay('character')), 0),
      (vm.petsUnlocked
          ? RailIcon(icon: Art.ui('hub/pets'), label: t.railPets, onTap: () => g.router?.push('/pets')) // F37
          : RailIcon(icon: Art.ui('hub/pets'), label: vm.petsAt, locked: true, semantics: t.lockedUntil(t.railPets, vm.petsAt),
              onTap: () => g.audio.sfx('ui_error')), 0),
      (RailIcon(icon: Art.ui('hub/mail'), label: t.railMail, badge: vm.mailBadge, onTap: () => _open('/mail')), 0),
      // the Starter gift box's tilted "Best Value!" tag
      if (vm.starterOffer) (RailIcon(icon: Art.ui('hub/starter'), label: t.railStarter, bestValueTag: t.tagBestValue,
          motion: RailMotion.wobble, onTap: () => openStarterOffer(g)), _tagTilted),
    ];
    // Menu first: the top-right corner, where the fan stood in the top bar and where a menu is looked for,
    // and it never moves as the other icons unlock below it
    final right = <(Widget, double)>[
      (RailIcon(icon: Art.ui('hub/menu'), label: t.menu, onTap: () => openMenu(g)), 0),
      if (vm.questsRail) (RailIcon(icon: Art.ui('hub/quests'), label: t.railQuests, badge: vm.questsBadge, onTap: () => _open('/quests')), 0),
      (RailIcon(icon: Art.ui('hub/shop'), label: t.railShop, freeTag: vm.shopFree ? t.tagFree : null, onTap: () => openShop(g)),
          vm.shopFree ? _tag : 0),
      (RailIcon(icon: Art.ui('hub/event'), label: t.railEvent, chip: vm.eventChip, motion: RailMotion.sway, onTap: () {
        g.audio.sfx('ui_tap');
        g.router?.push('/event');
      }), vm.eventChip != null ? _tag : 0),
      if (vm.rebirthRail) (RailIcon(icon: Art.ui('hub/rebirth'), label: t.railRebirth, onTap: () => g.router?.push('/rebirth')), 0),
      (RailIcon(icon: Art.ui('hub/ranks'), label: t.railRanks, onTap: () => _open('/ranks')), 0),
    ];
    // during the first tutorial steps (F64 board) only the Menu fan shows
    final shown = vm.railsShown ? [(railEdge, left), (390 - railEdge - 64, right)] : [(390 - railEdge - 64, right.sublist(0, 1))];
    final out = <Widget>[];
    for (final (x, rail) in shown) {
      var y = railTop;
      for (final (w, extra) in rail) {
        y += extra;
        out.add(Positioned(left: x, top: y, child: w));
        y += railStep;
      }
    }
    return out;
  }

  /// Opens a rail's screen (Quests F54, Mail F68, Ranks F56).
  void _open(String route) {
    g.audio.sfx('ui_tap');
    g.router?.push(route);
  }

  /// F01: a level breakthrough spends the cost when current Qi covers it (tap again to chain); a short
  /// attempt warns first (F04), level 9 opens the gate (F03), a pending tribulation F21.
  void _breakthrough(BuildContext context) => openQiBreakthrough(g);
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
              // A · carved tablet (every button; no pills, user 2026-11-29)
              child: TabletBox(tone: ShapeTone.red, width: 44, height: 26, depth: 2.5, padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FittedBox(fit: BoxFit.scaleDown, child: St(t.goalGo, size: 12))),
            )),
          ]),
        ),
      );
}


/// Places the first-use tap hint centred on the cultivator (x 195), or further left when it is long, so
/// it ends 10 px before the Qi reading (a six-character reading starts at x 263), never past the left
/// rail (x 88 at least); a hint longer than that room shrinks to fit.
class _HintLayout extends SingleChildLayoutDelegate {
  const _HintLayout();
  static const _maxRight = 253.0, _minLeft = 88.0;
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints c) => c.loosen().copyWith(maxWidth: _maxRight - _minLeft);
  @override
  Offset getPositionForChild(Size size, Size child) {
    final centred = size.width / 2 - child.width / 2;
    final x = centred + child.width <= _maxRight ? centred : (_maxRight - child.width).clamp(_minLeft, centred);
    return Offset(x, 0);
  }

  @override
  bool shouldRelayout(_HintLayout old) => false;
}
