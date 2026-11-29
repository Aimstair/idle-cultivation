// F19 Trial Tower, following design/screens/F19_TrialTower.dc.html (390 x 844): the lantern hall
// (tower battle layers), header (试炼 seal, the weekly reset pill), the FLOOR plaque with the week's
// best, the checkpoint and the floor power; the next floor as a live preview on the hall floor (the
// hero and the floor's foes with nameplates, VS); recommended power vs yours with the risk tag and the
// next boss floor; the weekly chest track; the leaderboard row (your cached Trial Tower rank, services/leaderboard.dart); the pools panel;
// Challenge (one floor) and Climb (until a loss); the footer rules. Rules in content/04-Dungeons; the
// core is sim/tower.dart. Route /tower, from the region 3 map's tower island.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../services/leaderboard.dart';
import '../kit/kit.dart';
import '../vm/modal_vm.dart' show fmtInt, modalHero;
import '../vm/battle_vm.dart' show elemDisc;
import 'life_common.dart';
import 'play_common.dart';

class F19TrialTower extends StatefulWidget {
  final GameController g;
  const F19TrialTower(this.g, {super.key});
  @override
  State<F19TrialTower> createState() => _F19TrialTowerState();
}

class _F19TrialTowerState extends State<F19TrialTower> {
  GameController get g => widget.g;
  Sim get sim => g.sim;

  @override
  void initState() {
    super.initState();
    // the weekly reset pays last week's chest when the tower is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || g.demoMode) return;
      g.act((sm) => sm.towerSync());
    });
  }

  void _go(L10n t, bool climb) {
    final why = sim.towerBlocked;
    if (why != null) return lifeToast(g, why);
    TowerResult? r;
    g.act((sm) => r = climb ? sm.climbTower() : sm.challengeTower());
    final res = r;
    if (res == null) return;
    g.saveSoon();
    final parts = <String>[
      if (res.cleared == 1) t.twCleared('${res.reached}'),
      if (res.cleared > 1) t.twClimbed('${res.from + 1}', '${res.reached}'),
      if (res.stones > 0) t.twStones(fmtNum(res.stones)),
      if (res.lostOn != null) t.twLost('${res.lostOn}'),
    ];
    lifeToast(g, parts.join(' · '), sfx: res.lostOn == null ? 'ui_claim' : 'ui_error');
  }

  /// Your Trial Tower rank this week as last fetched by F56 ("#—" before that or offline).
  String get _towerRank {
    final r = Leaderboards.i.view('tower').data?.me?.rank;
    return r == null ? '#—' : '#${fmtInt(r.toDouble())}';
  }

  String _span(L10n t, double s) {
    final m = (s / 60).floor();
    final d = m ~/ 1440, h = (m % 1440) ~/ 60, mm = m % 60;
    if (d > 0) return t.tuDH('$d', '$h');
    if (h > 0) return t.tuHM('$h', '$mm');
    return t.tuM('$mm');
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const ColoredBox(color: K.page);
          final t = L10n.of(context);
          final s = g.state;
          final floor = sim.towerFloorNow, next = floor + 1;
          final foes = towerFoes(next);
          final m0 = monsters[foes.first]!;
          final rec = sim.towerRecommended(next), mine = sim.combatPower;
          final safe = mine >= rec;
          final nextBoss = ((next + towerBossEvery - 1) ~/ towerBossEvery) * towerBossEvery;
          final bossName = monsters[towerFoes(nextBoss).first]!.name;
          final firstTenth = ((s.tw.bestEver ~/ towerBossEvery) + 1) * towerBossEvery;
          final hpMax = sim.hpMaxEff;
          final hpPct = hpMax <= 0 ? 0.0 : (s.hp / hpMax).clamp(0.0, 1.0);
          final qiPct = s.qiMax <= 0 ? 0.0 : (s.qi / s.qiMax).clamp(0.0, 1.0);
          final realm = realms[s.realm.clamp(0, realms.length - 1)].name;
          return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
            // full bleed (kit/bleed.dart); the 1176 x 844 layers centred on the stage (cover)
            const Positioned.fill(child: Bleed(child: ColoredBox(color: K.page))),
            // the tower hall: lanterns, red pillars, the spiral stair
            for (final l in const ['far', 'mid', 'near'])
              Positioned.fill(child: Bleed(child: KitImage(Art.bg('battle/tower_$l'), fit: BoxFit.cover))),
            const Positioned.fill(child: MoteLayer([Mote(60, 380, 0), Mote(330, 370, 1.7), Mote(200, 390, 3.2)], period: 5, size: 6)),
            const Positioned.fill(child: IgnorePointer(child: Bleed(child: ColoredBox(color: Color(0x6B1E1016))))),
            const Positioned(left: 0, right: 0, top: 380, height: 464, child: IgnorePointer(child: EdgeBand.bottom(outer: Color(0xB31A0804), child: DecoratedBox(decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Color(0x001A0804), Color(0x8C1A0804), Color(0xB31A0804)], stops: [0, .2, 1])))))),
            const Positioned(left: 0, right: 0, top: 0, height: 96, child: IgnorePointer(child: EdgeBand.top(outer: Color(0xE6100608), child: DecoratedBox(decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xE6100608), Color(0x00100608)])))))),
            // header
            // the title and the reset pill share the row: the title shrinks before it reaches the pill
            ...lifeHeader(context, g, seal: '试炼', title: '', backLabel: t.lfBack),
            Positioned(left: 112, right: 14, top: 18, height: 32, child: Row(children: [
              Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(t.twTitle, size: 21))),
              const SizedBox(width: 8),
              Semantics(label: t.twResetLabel(_span(t, sim.towerResetIn)), child: pill([
              Glyph(Glyphs.timer, size: 14, color: K.goldEdge, width: 2.4),
              Text.rich(TextSpan(children: [
                TextSpan(text: '${t.twReset} '),
                TextSpan(text: _span(t, sim.towerResetIn), style: const TextStyle(color: K.goldEdge)),
              ]), style: baloo(12, color: K.cream, height: 1.2)),
            ])),
            ])),
            // floor plaque
            Positioned(left: 85, top: 72, width: 220, height: 46, child: FrameBox(Frame.banner, height: 46, child: Center(child: Row(
                mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
              St(t.twFloor, size: 12, color: K.hpText, spacing: 1),
              const SizedBox(width: 8),
              St('$floor', size: 26, color: K.goldEdge),
            ])))),
            Positioned(left: 51, top: 66, child: KitImage(Art.ui('kit/map/node_tower'), width: 54, height: 54, dropShadow: const Offset(0, 3),
                dropColor: K.shadow50)),
            Positioned(left: 0, right: 0, top: 124, child: FitRow(alignment: Alignment.center, children: [
              mini('${t.twBestWeek} ${s.tw.weekBest}', kind: MiniKind.gold),
              const SizedBox(width: 6),
              mini('${t.twCheckpoint} ${s.tw.checkpoint}'),
              const SizedBox(width: 6),
              mini(t.twFloorPower('×$towerFloorMult'), kind: MiniKind.violet),
            ])),
            // the next floor on the hall floor
            Positioned(left: 0, right: 0, top: 150, height: 200, child: Semantics(
                label: t.twPreviewLabel('$next', m0.name, '${foes.length}'), child: _stage(t, next, foes, hpPct, qiPct))),
            // recommended power vs yours
            Positioned(left: 14, right: 14, top: 352, height: 40, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: _panel,
              child: Row(children: [
                KitImage(Art.ui('kit/rarity/stat_atk'), width: 20, height: 20),
                const SizedBox(width: 8),
                // the board's flex row wraps both readouts onto two lines ("Recommended / 41,200 power")
                // ("Của ngươi" needs 52 px of its own line in Vietnamese)
                SizedBox(width: 86, child: RichLineLite(t.twRecommended(fmtNum(rec)), maxLines: 2, style: nunito(11, color: K.muted, height: 1.2))),
                const SizedBox(width: 4),
                SizedBox(width: 56, child: RichLineLite(safe ? t.twYoursOk(fmtNum(mine)) : t.twYoursLow(fmtNum(mine)), maxLines: 2,
                    style: nunito(11, color: K.muted, height: 1.2))),
                const SizedBox(width: 8),
                mini(safe ? t.twSafe : t.twRisky, kind: safe ? MiniKind.jade : MiniKind.red),
                const SizedBox(width: 8),
                // a long boss name shrinks its chip instead of pushing the row past the panel
                // when the name would shrink below 80% the chip keeps only the boss icon and its floor (es drew it at 6 px)
                Expanded(child: LayoutBuilder(builder: (context, box) {
                  final full = t.twBossChip('$nextBoss', bossName);
                  final w = (TextPainter(text: TextSpan(text: full, style: baloo(10)), textDirection: TextDirection.ltr, maxLines: 1)..layout()).width + 36;
                  return Align(alignment: Alignment.centerRight, child: FittedBox(fit: BoxFit.scaleDown,
                      child: Semantics(label: full, excludeSemantics: true, child: mini(w * .8 <= box.maxWidth ? full : '$nextBoss', gap: 4,
                          icon: KitImage(Art.ui('kit/map/node_boss'), width: 14, height: 14)))));
                })),
              ]),
            )),
            // weekly chest track
            Positioned(left: 10, top: 408, width: 370, height: 140, child: Semantics(label: t.twChestLabel, child: KitCard(child: _chests(t)))),
            // leaderboard (your last fetched Trial Tower rank; F56 at the tower tab)
            Positioned(left: 10, top: 556, width: 370, height: 66, child: Pressable(
              sink: 2,
              semantics: t.twBoardLabel(realm),
              onTap: () {
                g.audio.sfx('ui_tap');
                g.router?.push('/ranks?tab=tower'); // F56 at the Trial Tower tab
              },
              child: KitCard(padding: const EdgeInsets.symmetric(horizontal: 4), child: Row(children: [
                Container(width: 44, height: 44, alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, gradient: KGrad.medGold, border: Border.all(color: K.rose, width: 2.5),
                        boxShadow: const [BoxShadow(color: K.shadow, offset: Offset(0, 3))]),
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: FittedBox(fit: BoxFit.scaleDown, child: St(_towerRank, size: 13))),
                const SizedBox(width: 8),
                Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  St.thin(t.twBoard(realm), size: 12.5, color: K.goldEdge),
                  const SizedBox(height: 2),
                  Text(t.twBoardSub, maxLines: 2, overflow: TextOverflow.ellipsis, style: nunito(10, color: K.muted, height: 1.2)),
                ])),
                const SizedBox(width: 8),
                Container(width: 38, height: 38, alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, gradient: KGrad.medDark, border: Border.all(color: K.rose, width: 2.5),
                        boxShadow: const [BoxShadow(color: K.shadow, offset: Offset(0, 3))]),
                    child: const Glyph(GlyphDef(strokes: ['M9 5l7 7-7 7'], width: 3), size: 16, color: K.goldEdge)),
              ])),
            )),
            // pools
            Positioned(left: 10, top: 632, width: 370, height: 62, child: Semantics(label: t.twPoolsLabel, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: _panel,
              child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                _pool(t.dnHp, K.hp1, hpPct, fmtNum(s.hp), fmtNum(hpMax), BarTone.hp, t.twTrainFirst),
                _pool(t.dnQi, K.qiText, qiPct, fmtNum(s.qi), fmtNum(s.qiMax), BarTone.qi, t.twMeditateFirst),
              ]),
            ))),
            // actions
            Positioned(left: 14, width: 362, top: 706, height: 58, child: Row(children: [
              Expanded(child: BtnBox(tone: BtnTone.red, height: 58, semantics: '${t.twChallenge} ${t.twChallengeSub('$next')}',
                  onTap: () => _go(t, false), child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Glyph(GlyphDef(strokes: ['M14 3h7v7L8 23l-7-7z', 'M5 16l3 3'], width: 2.6), size: 20, color: K.white),
                    const SizedBox(width: 6),
                    Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      St(t.twChallenge, size: 18),
                      const SizedBox(height: 2),
                      St.thin(t.twChallengeSub('$next'), size: 10.5, color: K.hpText),
                    ]),
                  ]))),
              const SizedBox(width: 10),
              BtnBox(tone: BtnTone.dark, width: 128, height: 58, semantics: t.twClimbLabel, onTap: () => _go(t, true),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Glyph(GlyphDef(strokes: ['M4 20h5v-5h5v-5h5V5', 'M15 5h4v4'], width: 2.6), size: 18, color: K.goldEdge),
                    const SizedBox(width: 6),
                    Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      St(t.twClimb, size: 15, color: K.goldEdge),
                      const SizedBox(height: 2),
                      St.thin(t.twClimbSub, size: 9.5, color: K.muted),
                    ]),
                  ])),
            ])),
            Positioned(left: 14, width: 362, top: 774, child: Text(t.twFooter('$towerBossEvery', '${(towerRestore * 100).round()}', '${(injuryStackSeconds / 60).round()}', '$firstTenth', '$towerTenthJade', '$towerTenthRefining'), textAlign: TextAlign.center,
                style: nunito(10, color: K.tanDim2, height: 1.3))),
            toastLane(g, top: 120),
          ]));
        },
      );

  static const _panel = BoxDecoration(
    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xEB3A190C), Color(0xEB1A0804)]),
    borderRadius: BorderRadius.all(Radius.circular(11)),
    border: Border.fromBorderSide(BorderSide(color: K.roseRim, width: 1.5)),
    boxShadow: [BoxShadow(color: K.rose, spreadRadius: 1), BoxShadow(color: K.shadow50, offset: Offset(0, 2), spreadRadius: 1)],
  );

  Widget _pool(String k, Color kc, double v, String cur, String max, BarTone tone, String warn) => Row(children: [
        SizedBox(width: labelColumnWidth(context, [L10n.of(context).dnHp, L10n.of(context).dnQi]), child: St.thin(k, size: 11, color: kc)),
        const SizedBox(width: 6),
        Expanded(child: KitBar(v, tone: tone, height: 10)),
        const SizedBox(width: 6),
        SizedBox(width: 88, child: St.thin('$cur / $max', size: 11, align: TextAlign.right)),
        const SizedBox(width: 6),
        v < dungeonWarnPools ? mini(warn, kind: MiniKind.red) : mini('${(v * 100).round()}%', kind: MiniKind.jade),
      ]);

  // ------------------------------------------------------------------ the next floor
  Widget _stage(L10n t, int next, List<String> foes, double hpPct, double qiPct) {
    final m = monsters[foes.first]!;
    final boss = m.isBoss;
    final (look: hero, box: hb) = modalHero(g.sim, 'battle', const Rect.fromLTWH(34, 42, 106, 159)); // realm robe + dye
    // the board's two foes (104 x 94 and 94 x 85, mirrored to face the hero); a third stands behind
    final boxes = boss
        ? const [Rect.fromLTWH(196, 40, 170, 156)]
        : foes.length == 1
            ? const [Rect.fromLTWH(222, 100, 114, 103)]
            : foes.length == 2
                ? const [Rect.fromLTWH(206, 108, 104, 94), Rect.fromLTWH(282, 120, 94, 85)]
                : const [Rect.fromLTWH(250, 82, 84, 76), Rect.fromLTWH(206, 108, 104, 94), Rect.fromLTWH(282, 120, 94, 85)];
    // two plates sit side by side (82 wide, 8 px apart, 12 px from the edge) so the front foe's name never runs under the back foe's bar
    final plates = boss || foes.length == 1 ? const [Offset(208, 70)] : const [Offset(206, 78), Offset(296, 56)];
    final plateW = plates.length == 1 ? 96.0 : 82.0;
    final type = boss ? null : m.archetype;
    final elem = elemNames[m.element]!;
    return Stack(clipBehavior: Clip.none, children: [
      Positioned(left: 132, top: 2, child: pill([
        KitImage(Art.ui('kit/map/node_stage_current'), width: 20, height: 20),
        Text.rich(TextSpan(children: [
          TextSpan(text: t.twNext),
          TextSpan(text: t.twFloorN('$next'), style: const TextStyle(color: K.goldEdge)),
        ]), style: baloo(13, color: K.cream, height: 1.2)),
      ], height: 28, padding: const EdgeInsets.fromLTRB(8, 0, 12, 0))),
      Positioned(right: 14, top: 34, child: mini(
          type == null ? t.twBossFoe(elem) : foes.length == 1 ? t.twFoe1(type, elem) : t.twFoes(type, elem, '${foes.length}'),
          kind: MiniKind.red, icon: KitImage(Art.ui('kit/rarity/el_${m.element.name}'), width: 12, height: 12))),
      // shadows on the hall floor
      for (final r in const [Rect.fromLTWH(36, 190, 104, 16), Rect.fromLTWH(214, 192, 88, 16), Rect.fromLTWH(286, 196, 84, 16)])
        Positioned.fromRect(rect: r, child: const RadialGlow(width: 1, height: 1, colors: [Color(0x99140820), Color(0x00140820)])),
      Positioned.fromRect(rect: hb, child: IgnorePointer(child: heroGlow(hero, Rect.fromLTWH(0, 0, hb.width, hb.height),
          const Color(0x59FFECBE), 10))),
      for (final (i, r) in boxes.indexed)
        Positioned.fromRect(rect: r, child: IgnorePointer(child: Looping(builder: (c, tm) => Transform.translate(
            offset: Offset(0, Kf.bob(tm, 2.8 + i * .5)),
            child: Transform.flip(flipX: true, child: KitImage(MonsterArt.path(m), width: r.width, height: r.height, fit: BoxFit.contain,
                filter: i == boxes.length - 1 && boxes.length > 1 ? grayBright(0, .92) : null)))))),
      const Positioned(left: 172, top: 104, child: St('VS', size: 22, color: K.goldEdge)),
      // hero plate
      // ends 6 px before the "Next · Floor" pill (x 132), starting further left so a long name keeps its size
      Positioned(left: 20, top: 14, width: 106, child: _plate(g.state.name, '金', true, hpPct, qiPct)),
      for (final o in plates) Positioned(left: o.dx, top: o.dy, width: plateW, child: _plate(m.name, elemHanzi[m.element] ?? '', false, 1, null, e: m.element)),
    ]);
  }

  Widget _plate(String name, String glyph, bool hero, double hp, double? qi, {Elem e = Elem.metal}) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 17,
              height: 17,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: hero
                    ? const RadialGradient(center: Alignment(-.3, -.4), radius: .9, colors: [K.goldEdge, Color(0xFFD69A2A), K.roseRim], stops: [0, .6, 1])
                    : RadialGradient(center: const Alignment(-.3, -.4), radius: .9, colors: [K.white, elemDisc[e]!, const Color(0xFF7E8698)], stops: const [0, .6, 1]),
                border: Border.all(color: K.rose, width: 1.5),
              ),
              child: Text(glyph, style: brush(11, color: K.rose)),
            ),
            const SizedBox(width: 4),
            // a foe's long name wraps onto a second line before it shrinks (es "Fuego Fatuo Estático" drew at 6 px)
            Flexible(child: hero || name.length <= 14
                ? FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(name, size: 12))
                : LayoutBuilder(builder: (context, box) => FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                    child: ConstrainedBox(constraints: BoxConstraints(maxWidth: box.maxWidth * 1.25), // two lines, at 80% or more
                        child: Text(name, maxLines: 2, style: baloo(11, height: 1.05).copyWith(shadows: KOutline.thin)))))),
          ]),
          const SizedBox(height: 3),
          KitBar(hp, tone: BarTone.hp, height: 8),
          if (qi != null) ...[const SizedBox(height: 3), KitBar(qi, tone: BarTone.qi, height: 5)],
        ],
      );

  // ------------------------------------------------------------------ weekly chest
  Widget _chests(L10n t) {
    final best = g.state.tw.weekBest;
    final xs = const [32.0, 88.0, 145.0, 201.0, 258.0, 314.0];
    final nextIdx = towerChests.indexWhere((c) => best < c.floor);
    // the marker sits along the rail between the chests (proportional between the tier floors)
    double markerFrac() {
      if (nextIdx == 0) return (best / towerChests.first.floor) * (xs[0] - 32) / 282;
      if (nextIdx < 0) return 1;
      final a = towerChests[nextIdx - 1], b = towerChests[nextIdx];
      final x = xs[nextIdx - 1] + (xs[nextIdx] - xs[nextIdx - 1]) * ((best - a.floor) / (b.floor - a.floor));
      return ((x - 32) / 282).clamp(0.0, 1.0);
    }

    final f = markerFrac();
    return Stack(clipBehavior: Clip.none, children: [
      Positioned(left: 2, top: -2, child: St(t.twChest, size: 13, color: K.goldEdge)),
      Positioned(right: 2, top: 0, child: Text(t.twChestSub, style: nunito(10, color: K.muted, height: 1.2))),
      // the rail
      Positioned(left: 32, right: 32, top: 58, height: 12, child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.rose1, K.rose]),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: K.rose, width: 2),
          boxShadow: const [BoxShadow(color: K.shadow50, offset: Offset(0, 2))],
        ),
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFFD6A443), width: 1.5)))),
          Positioned(left: 0, top: 0, bottom: 0, child: SizedBox(width: 282 * f, child: Container(
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(4),
                  gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.gold1, K.gold2, K.goldDeep], stops: [0, .4, 1]),
                  boxShadow: const [BoxShadow(color: Color(0xE6FFD45A), blurRadius: 8)])))),
        ]),
      )),
      for (final (i, c) in towerChests.indexed) Positioned(left: xs[i] - 30, top: 32, width: 60, child: _chest(t, c, i, nextIdx)),
      Positioned(left: 32 + 282 * f - 13, top: 42, child: Semantics(label: t.twYouFloor('$best'),
          child: KitImage(Art.ui('kit/map/marker_player'), width: 26, height: 26))),
    ]);
  }

  Widget _chest(L10n t, TowerChest c, int i, int nextIdx) {
    final reached = g.state.tw.weekBest >= c.floor;
    final isNext = i == nextIdx;
    final art = c.floor >= 100 ? 'chest_gold' : c.floor >= 50 ? 'chest_jade' : 'chest_wood';
    final reward = [t.twJade('${c.jade}'), if (c.fragments > 0) t.twFrag('${c.fragments}'), if (c.egg) t.twEgg].join(', ');
    return Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
      if (isNext)
        Positioned(left: 7, top: -3, child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
            child: const RadialGlow(width: 46, height: 46, colors: [Color(0xBFA0FFD6), Color(0x003FC79A)])))),
      Column(mainAxisSize: MainAxisSize.min, children: [
        Looping(builder: (c, tm) => Transform.translate(offset: Offset(0, isNext ? Kf.bob(tm) : 0),
            child: KitImage(Art.ui('kit/rewards/${reached ? '${art}_open' : art}'), width: 46, height: 46, dropShadow: const Offset(0, 2),
                dropColor: K.shadow50, filter: !reached && !isNext ? grayBright(.6, .6) : null))),
        const SizedBox(height: 1),
        St('${c.floor}', size: 11, color: isNext ? K.jadeBar1 : K.white),
        const SizedBox(height: 2),
        // icons over words: the Jade / fragment / egg icon + the count, one reward a line (52 of the 56 px between chests)
        Semantics(label: reward, excludeSemantics: true, child: SizedBox(width: 52, child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final (icon, n) in [('hub/cur_jade', '×${c.jade}'), if (c.fragments > 0) ('items/materials/manual_fragment', '×${c.fragments}'),
              if (c.egg) ('items/materials/beast_egg', '')])
            SizedBox(height: 12, child: FitRow(alignment: Alignment.center, children: [
              KitImage(Art.ui(icon), width: 12, height: 12),
              if (n.isNotEmpty) ...[const SizedBox(width: 2), Text(n, style: baloo(9.5, color: K.cream, height: 1.2))],
            ])),
        ]))),
      ]),
      if (reached) Positioned(left: 30, top: -6, child: KitImage(Art.ui('kit/rewards/stamp_claimed'), width: 30, height: 24,
          semanticLabel: t.twClaimed)),
    ]);
  }
}
