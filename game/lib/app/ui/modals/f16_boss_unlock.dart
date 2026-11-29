// F16 Boss defeat · unlock storyboard (design/screens/F16_BossUnlock.dc.html), ~3 s:
//   0.0-0.8 s  1 The seal falls: on the Stage map the boss portrait cracks and greys, a giant 击败 seal
//              slams onto the lair (scale 2.6 -> 1 in 160 ms), 8 px shake, ink splatter, the red banner.
//   0.8-1.8 s  2 The path ignites: golden Qi races from the lair up the trail into the clouds (they glow
//              with the next land's colour); the sealed ground bursts its lock ("Ground unlocked").
//   1.8-3.0 s  3 The clouds part: back on the Region map the path lights, the clouds blow apart, the
//              next island rises with dust and gold shards, the map takes its red 击败 seal.
//   3.0 s +    4 New land revealed: a hanging scroll with the new map, the ground and the first-clear
//              loot; Travel there / Keep farming.
// Skippable (tap) after the first boss; Reduce Motion cross-fades straight to the scroll.

import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../screens/f13_region.dart' show BeatSeal;
import '../screens/f15_stage.dart' show MiniBeatSeal;
import '../vm/map_vm.dart';
import '../vm/portraits.dart';

class F16BossUnlock extends StatefulWidget {
  final GameController g;
  final int map; // index of the map whose boss fell
  const F16BossUnlock(this.g, {super.key, required this.map});
  @override
  State<F16BossUnlock> createState() => _F16State();
}

class _F16State extends State<F16BossUnlock> with SingleTickerProviderStateMixin {
  static const total = 3.6; // 3.0 s of beats + the scroll unrolling
  late final MapVm vm = MapVm(widget.g);
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600));
  double? _fixed;

  MapDef get m => maps[widget.map];
  MapDef? get next => m.n < maps.length && sim.regionOf(m.n) == sim.regionOf(widget.map) ? maps[m.n] : null;
  MapDef? get nextAny => m.n < maps.length ? maps[m.n] : null;
  Sim get sim => widget.g.sim;

  @override
  void initState() {
    super.initState();
    _fixed = vm.fx?.unlockAt;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_fixed != null) return;
    if (reduceMotion(context)) {
      _c.value = 1;
    } else if (!_c.isAnimating && _c.value == 0) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// DERIVED: skippable once a boss unlock has been seen (any earlier first clear).
  bool get _skippable => widget.g.state.firstClears.length > 1;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (_fixed == null && _c.value * total < 3.0 && _skippable) {
          _c.value = 3.0 / total;
          KitSound.play?.call('ui_page'); // the storyboard skips ahead
        }
      },
      child: SizedBox(
        width: 390,
        height: 844,
        // full bleed (kit/bleed.dart): the maps run on past the stage, their edges mirrored past the art
        child: Stack(clipBehavior: Clip.none, children: [
          const Positioned.fill(child: Bleed(child: ColoredBox(color: K.page))),
          Positioned.fill(child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final tt = _fixed ?? _c.value * total;
              if (reduceMotion(context) && _fixed == null) {
                return TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: 1), duration: const Duration(milliseconds: 300),
                    builder: (c, a, _) => Opacity(opacity: a, child: _scrollFrame(t, 9)));
              }
              if (tt < 1.8) return _stage(t, tt);
              if (tt < 3.0) {
                final fade = ((tt - 1.8) / .2).clamp(0.0, 1.0);
                return Stack(clipBehavior: Clip.none, children: [
                  if (fade < 1) Opacity(opacity: 1 - fade, child: _stage(t, 1.8)),
                  Opacity(opacity: fade, child: _region(t, tt)),
                ]);
              }
              return _scrollFrame(t, tt);
            },
          )),
        ]),
      ),
    );
  }

  // ------------------------------------------------------------------ beats 1-2: the Stage map
  Widget _stage(L10n t, double tt) {
    final boss = monsters[m.boss]!;
    final gd = vm.groundOf(widget.map);
    // camera: 266 in beat 1, pulls up to 60 at the start of beat 2
    final k = ((tt - .8) / .3).clamp(0.0, 1.0);
    final off = 266 - 206 * Curves.easeInOut.transform(k);
    final shake = tt > .16 && tt < .56 ? 8 * (1 - (tt - .16) / .4) * math.sin(tt * 90) : 0.0;
    Offset s(Offset p) => Offset(p.dx, p.dy - off);
    final lair = s(stageLair);
    final ground = s(stageGround);
    final slam = ((tt - 0) / .16).clamp(0.0, 1.0);
    final beat1 = tt < .8;
    final qi = ((tt - .9) / .6).clamp(0.0, 1.0);
    final burst = tt >= 1.1;
    return Transform.translate(offset: Offset(shake, shake * .4), child: Stack(clipBehavior: Clip.none, children: [
      Positioned(left: 0, top: -off, width: 390, height: 1688, child: KitImage(Art.bg('maps/stage/${m.stage}'), width: 390, height: 1688)),
      Positioned(left: 0, top: -off, width: 390, height: 1688, child: MapArtEdges(Art.bg('maps/stage/${m.stage}'), height: 1688)),
      if (beat1) const Positioned.fill(child: Bleed(child: ColoredBox(color: Color(0x1FFFFFFF)))),
      // the trail below the lair, travelled
      Positioned(left: 0, top: -off, width: 390, height: 1688, child: CustomPaint(painter: MapTrail([
        for (var z = 0; z < 4; z++) (stageTrail[z], TrailTone.gold),
      ], gap: 16))),
      // golden Qi racing to the clouds
      if (!beat1) Positioned.fill(child: CustomPaint(painter: _QiPath(qi, off))),
      // the lair: portrait cracked and greyed
      Positioned(left: lair.dx - 48, top: lair.dy - 48, child: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: K.lac2, width: 4),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 2.5), BoxShadow(color: K.shadow50, offset: Offset(0, 5), spreadRadius: 2.5)]),
        child: ClipOval(child: Stack(clipBehavior: Clip.hardEdge, children: [
          const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(colors: [Color(0xFF2E4A8A), Color(0xFF0E1A3A)])))),
          Positioned.fromRect(rect: portraitCrop(MonsterArt.sprite(boss), 96).translate(-4, -4), child: KitImage(MonsterArt.path(boss), filter: grayBright(.9, .6))),
        ])),
      )),
      if (beat1) Positioned(left: lair.dx - 55, top: lair.dy - 55, child: const CustomPaint(size: Size(110, 110), painter: _Cracks())),
      if (!beat1) Positioned(left: lair.dx - 16, top: lair.dy - 14, child: const BeatSeal(size: 62)),
      // the ground beside the lair
      if (gd != null) ...[
        if (burst) Positioned(left: ground.dx - 85, top: ground.dy - 85, child: Transform.rotate(angle: tt * .6,
            child: Opacity(opacity: .95, child: KitImage(Art.ui('kit/rewards/burst_levelup'), width: 170, height: 170)))),
        Positioned(left: ground.dx - (burst ? 30 : 26), top: ground.dy - (burst ? 30 : 26), child: KitImage(
            Art.ui(gd.meditate ? 'kit/map/node_ground_meditate' : 'kit/map/node_ground_train'), width: burst ? 60 : 52, height: burst ? 60 : 52,
            filter: burst ? null : grayBright(.6, .72))),
        if (!burst) Positioned(left: ground.dx + 12, top: ground.dy - 30, child: KitImage(Art.ui('kit/map/lock_badge'), width: 22, height: 22)),
        if (burst) ...[
          Positioned(left: (ground.dx - 75).clamp(12.0, 228.0), top: ground.dy + 42, width: 150, child: _plaque(t.mpGroundUnlocked)),
          Positioned(left: (ground.dx - 150).clamp(12.0, 158.0), top: ground.dy + 72, width: 220, child: St.thin(
              '${gd.name} · ${gd.meditate ? t.tileCultivate : t.tileTrain} ${fmtMult(sim.groundEffMult(gd))}', size: 11, color: K.vioText, align: TextAlign.right)),
        ] else
          Positioned(left: (ground.dx - 145).clamp(12.0, 168.0), top: ground.dy + 34, width: 210, child: RegionBanner(width: 210, // 12 px from the edges
              child: FittedBox(fit: BoxFit.scaleDown, child: St(gd.name, size: 11.5, color: K.muted)))),
      ],
      // zone nodes, all cleared
      for (var z = 0; z < 3; z++) ..._clearedNode(s(stageZones[z]), m.zones[z].glyph, m.zones[z].name),
      // beat 1: shockwave, ink, the giant seal, the banner
      if (beat1) ...[
        Positioned.fill(child: CustomPaint(painter: _Shock(lair, ((tt - .1) / .5).clamp(0.0, 1.0)))),
        Positioned(left: lair.dx - 75, top: lair.dy - 75 + 2, child: Transform.rotate(angle: (-2 + 2 * slam) * math.pi / 180,
            child: Transform.scale(scale: 2.6 - 1.6 * Curves.easeIn.transform(slam), child: Opacity(opacity: slam, child: const _GiantSeal())))),
        Positioned(left: 0, right: 0, top: lair.dy + 152, child: Center(child: Transform.translate(
            offset: Offset(0, -30 * (1 - Curves.elasticOut.transform(((tt - .2) / .45).clamp(0.0, 1.0)))),
            child: Opacity(opacity: ((tt - .2) / .1).clamp(0.0, 1.0), child: _bossBanner(t.mpBossDefeatedName(boss.name)))))),
      ],
      // header
      const Positioned(left: 0, right: 0, top: 0, height: 110, child: IgnorePointer(child: EdgeBand.top(outer: Color(0x990E0814), child: DecoratedBox(decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x990E0814), Color(0x000E0814)])))))),
      if (beat1)
        Positioned(left: 0, right: 0, top: 13, child: Center(child: _pill([KitImage(vm.elemIcon(m.element), width: 24, height: 24), St(m.name, size: 16)])))
      else
        Positioned(left: 16, top: 16, child: _pill([const Beads(3, size: 13, glowLast: true), const SizedBox(width: 4), St(t.mpMapComplete(m.name), size: 12.5)])),
    ]));
  }

  List<Widget> _clearedNode(Offset c, String glyph, String name) => [
        Positioned(left: c.dx - 25, top: c.dy - 25, child: SizedBox(width: 50, height: 50, child: Stack(alignment: Alignment.center, children: [
          KitImage(Art.ui('kit/map/node_stage_cleared'), width: 50, height: 50),
          Text(glyph, style: brush(20, color: const Color(0xFF0E3A2C))),
        ]))),
        Positioned(left: c.dx + 10, top: c.dy - 30, child: const MiniBeatSeal()),
        Positioned(left: (c.dx - 85).clamp(12.0, 208.0), top: c.dy + 30, child: RegionBanner(width: 170, child: St(name, size: 12))),
      ];

  Widget _pill(List<Widget> kids) => PlaqueBox(
        height: 34,
        padding: const EdgeInsets.fromLTRB(6, 0, 8, 0),
        child: Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < kids.length; i++) ...[if (i > 0) const SizedBox(width: 6), kids[i]]]),
      );

  Widget _plaque(String text) => Container(
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.goldEdge, Color(0xFFD6A443), K.roseRim], stops: [0, .55, 1]),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: K.rose, width: 1.5),
          boxShadow: const [BoxShadow(color: K.shadow50, offset: Offset(0, 2))],
        ),
        child: St(text, size: 13),
      );

  Widget _bossBanner(String text) => Container(
        padding: const EdgeInsets.fromLTRB(16, 4.5, 16, 4.5),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFF9A7A), K.lac2]),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: K.rose, width: 2.5),
          boxShadow: const [BoxShadow(color: K.shadow50, offset: Offset(0, 4))],
        ),
        child: Text(text, style: baloo(18).copyWith(shadows: const [Shadow(color: K.lacInk, offset: Offset(0, 2))])),
      );

  /// The region map's edges past the art in the bleed (kit/map.dart): sideways, and above / below when
  /// the art (shown from [top]) doesn't reach past the stage there.
  Widget _edges(String art, double top) => Builder(builder: (context) {
        final b = StageBleed.of(context);
        final end = 1688 - top; // the art's foot on the stage
        return MapArtEdges(art, height: 1688, above: math.max(0, b.top - top), below: end >= 844 ? math.max(0, 844 + b.bottom - end) : 0);
      });

  // ------------------------------------------------------------------ beat 3: the Region map
  Widget _region(L10n t, double tt) {
    final rIdx = sim.regionOf(widget.map);
    final places = regionPlaces[rIdx];
    final here = places.firstWhere((p) => p.map == widget.map);
    final nextP = next == null ? null : places.where((p) => p.map == next!.idx).firstOrNull;
    Offset s(Offset p) => Offset(p.dx, p.dy - math.max(0, here.at.dy - 630));
    final rise = Curves.easeOut.transform(((tt - 1.9) / .5).clamp(0.0, 1.0));
    final blow = Curves.easeOut.transform(((tt - 1.9) / .8).clamp(0.0, 1.0));
    final sealPop = ((tt - 2.2) / .2).clamp(0.0, 1.0);
    final hereAt = s(here.at);
    final gd = vm.groundOf(widget.map);
    final r = regions[rIdx];
    final top = math.max(0.0, here.at.dy - 630);
    return Stack(clipBehavior: Clip.none, children: [
      Positioned(left: 0, top: -top, width: 390, height: 1688, child: KitImage(Art.bg('maps/${r.art}'), width: 390, height: 1688)),
      Positioned(left: 0, top: -top, width: 390, height: 1688, child: _edges(Art.bg('maps/${r.art}'), top)),
      // lit path beads
      for (var i = 0; i + 1 < places.length; i++)
        if (places.indexOf(here) <= i && (nextP == null || i < places.indexOf(nextP)))
          for (final b in beadsBetween(places[i].at, places[i + 1].at)) Positioned(left: b.dx, top: b.dy - top, child: KitImage(Art.ui('kit/map/bead_gold'), width: 12, height: 12)),
      // islands
      for (final p in places)
        if (p != nextP && p != here)
          Positioned(left: p.at.dx - 90, top: p.at.dy - top - 81, child: KitImage(p.art, width: 180, height: 162,
              filter: p.kind == PlaceKind.map && !sim.mapUnlocked(p.map) ? grayBright(.55, .62) : null)),
      Positioned(left: hereAt.dx - 90, top: hereAt.dy - 81, child: KitImage(here.art, width: 180, height: 162)),
      Positioned(left: hereAt.dx - 32, top: hereAt.dy - 56, child: Opacity(opacity: sealPop, child: Transform.scale(scale: 1.6 - .6 * sealPop, child: const BeatSeal(size: 64)))),
      Positioned(left: hereAt.dx + 170 - 85, top: hereAt.dy - 44, child: Column(children: [
        NamePlate(m.name, width: 170, fontSize: 12.5, elemIcon: vm.elemIcon(m.element)),
        const SizedBox(height: 3),
        MapSub(padding: const EdgeInsets.fromLTRB(8, 2.5, 8, 2.5), children: [const Beads(3), St.thin(t.mpBossDefeated, size: 10.5, color: K.goldEdge)]),
      ])),
      if (gd != null) ...[
        Positioned(left: hereAt.dx + (groundPinOffset[widget.map]!.dx) - 22, top: hereAt.dy + groundPinOffset[widget.map]!.dy - 22, child: DecoratedBox(
          decoration: const BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: Color(0xE6DCD6F5), blurRadius: 8)]),
          child: KitImage(Art.ui(gd.meditate ? 'kit/map/node_ground_meditate' : 'kit/map/node_ground_train'), width: 44, height: 44),
        )),
        Positioned(left: hereAt.dx + groundPinOffset[widget.map]!.dx - 22, top: hereAt.dy + groundPinOffset[widget.map]!.dy + 22, width: 44,
            child: Center(child: KitChip(fmtMult(sim.groundEffMult(gd)), size: 10.5, thin: true, color: gd.meditate ? K.jade1 : K.vioText))),
      ],
      // the next island rises
      if (nextP != null) ...[
        Positioned(left: nextP.at.dx - 100, top: nextP.at.dy - top - 100 - 14, child: Opacity(opacity: .8 * rise,
            child: Transform.rotate(angle: tt, child: KitImage(Art.ui('kit/rewards/burst_levelup'), width: 200, height: 200)))),
        Positioned(left: nextP.at.dx - 90, top: nextP.at.dy - top - 81 - 14 + 40 * (1 - rise), child: Opacity(opacity: rise, child: KitImage(nextP.art, width: 180, height: 162))),
        Positioned(left: nextP.at.dx - 100, top: nextP.at.dy - top - 114, child: CustomPaint(size: const Size(200, 200), painter: _Shards(rise))),
        Positioned(left: nextP.at.dx - 120, top: nextP.at.dy - top + 52, width: 240, child: Opacity(opacity: rise, child: Column(children: [
          NamePlate(next!.name, width: 150, elemIcon: vm.elemIcon(next!.element)),
          const SizedBox(height: 3),
          MapSub(border: K.jade2, children: [St.thin(t.mpUnlockedBang, size: 10.5, color: K.jade1)]),
        ]))),
      ],
      // clouds blown apart
      Positioned.fill(child: IgnorePointer(child: Stack(clipBehavior: Clip.none, children: [
        for (final (x, y, w, h, o, dir) in const [
          (-30.0, 40.0, 230.0, 134.0, .9, -1.0), (180.0, 60.0, 230.0, 134.0, .9, 1.0), (-20.0, 150.0, 200.0, 116.0, .6, -1.0),
          (200.0, 170.0, 200.0, 116.0, .6, 1.0), (70.0, -40.0, 250.0, 146.0, .9, 0.0),
        ])
          Positioned(left: x + dir * 110 * blow, top: y - (dir == 0 ? 50 * blow : 0), child: KitImage(Art.ui('kit/map/fog_puff'), width: w, height: h, opacity: o)),
      ]))),
      const Positioned(left: 0, right: 0, top: 0, height: 120, child: IgnorePointer(child: EdgeBand.top(outer: Color(0x990E0814), child: DecoratedBox(decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x990E0814), Color(0x000E0814)])))))),
      Positioned(left: 70, top: 10, width: 266, height: 44, child: Stack(clipBehavior: Clip.none, children: [
        RegionBanner(width: 266, height: 44, child: Padding(padding: const EdgeInsets.only(left: 16), child: St(r.name, size: 15))),
        Positioned(left: -14, top: 2, child: Seal(r.seal, size: 40, fontSize: 15)),
      ])),
    ]);
  }

  // ------------------------------------------------------------------ beat 4: the hanging scroll
  Widget _scrollFrame(L10n t, double tt) {
    final rIdx = sim.regionOf(widget.map);
    final r = regions[rIdx];
    final places = regionPlaces[rIdx];
    final here = places.firstWhere((p) => p.map == widget.map);
    final top = math.max(0.0, here.at.dy - 630);
    final unroll = Curves.easeOut.transform(((tt - 3.0) / .5).clamp(0.0, 1.0));
    final nx = nextAny;
    final gd = vm.groundOf(widget.map);
    final boss = monsters[m.boss]!;
    final sig = m.bossSig.entries.firstOrNull;
    final reward = vm.firstClearParts(widget.map);
    return Stack(clipBehavior: Clip.none, children: [
      Positioned(left: 0, top: -top, width: 390, height: 1688, child: KitImage(Art.bg('maps/${r.art}'), width: 390, height: 1688)),
      Positioned(left: 0, top: -top, width: 390, height: 1688, child: _edges(Art.bg('maps/${r.art}'), top)),
      for (final p in places) Positioned(left: p.at.dx - 90, top: p.at.dy - top - 81, child: KitImage(p.art, width: 180, height: 162)),
      const Positioned.fill(child: Bleed(child: ColoredBox(color: Color(0xB8100608)))),
      const Positioned(left: 35, top: 120, child: RadialGlow(width: 320, height: 560, colors: [Color(0x59FFE7A0), Color(0x00FFE7A0)])),
      Positioned(left: 36, top: 104, width: 318, child: Semantics(
        label: t.mpNewLandLabel(nx?.name ?? (gd?.name ?? '')),
        child: Column(children: [
          const _Rod(),
          ClipRect(child: Align(alignment: Alignment.topCenter, heightFactor: unroll, child: Transform.translate(offset: const Offset(0, -6), child: KitParchment(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
            child: Stack(clipBehavior: Clip.none, children: [
              Column(children: [
                const SizedBox(height: 4),
                Text((nx != null ? t.mpNewLand : t.mpGroundUnlocked).toUpperCase(), style: lbl(color: K.ink2)),
                const SizedBox(height: 7),
                // centred in the paper right of the 新地 seal (52 px at left -2): it ran into the seal
                Padding(padding: const EdgeInsets.only(left: 60, right: 16),
                    child: FittedBox(fit: BoxFit.scaleDown, child: Text(nx?.name ?? gd?.name ?? '', maxLines: 1, style: baloo(28, color: K.ink)))),
                const SizedBox(height: 7),
                if (nx != null) ...[
                  // 166 x 150 (180 x 162 dipped its tip into the range / boss line below)
                  Transform.translate(offset: const Offset(0, -10), child: KitImage(Art.bg('maps/islands/${nx.island}'), width: 166, height: 150,
                      dropShadow: const Offset(0, 6), dropColor: const Color(0x403A1A0C))),
                  Transform.translate(offset: const Offset(0, -14), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    KitImage(vm.elemIcon(nx.element), width: 20, height: 20),
                    const SizedBox(width: 5),
                    Flexible(child: Text(t.mpNewLandLine(vm.rangeChip(nx), elemNames[nx.element]!, monsters[nx.boss]!.name),
                        style: nunito(11.5, color: K.ink2, height: 1.2), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ])),
                ],
                Transform.translate(offset: Offset(0, nx != null ? -6 : 0), child: Column(children: [
                  if (gd != null) _prow(KitImage(Art.ui(gd.meditate ? 'kit/map/node_ground_meditate' : 'kit/map/node_ground_train'), width: 28, height: 28),
                      t.mpGroundUnlocked, '${gd.name} · ${gd.meditate ? t.tileCultivate : t.tileTrain} ${fmtMult(sim.groundEffMult(gd))}', valueColor: K.vio3),
                  if (reward.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    _prow(KitImage(Art.ui('kit/rewards/chest_jade'), width: 28, height: 28), t.mpFirstClearReward, reward.map((e) => e.$2).join(' · '),
                        valueRow: [
                          for (final (i, r) in reward.indexed) ...[
                            if (i > 0) const SizedBox(width: 8),
                            KitImage(r.$1, width: 18, height: 18),
                            const SizedBox(width: 2),
                            Text(r.$2, maxLines: 1, style: nunito(12, color: K.ink, weight: FontWeight.w800, height: 1.2)),
                          ],
                        ]),
                  ],
                  if (sig != null) ...[
                    const SizedBox(height: 5),
                    _prow(KitImage(Art.ui(items[sig.key]!.icon), width: 28, height: 28), t.mpSignatureDrop('${(sig.value * 100).round()}'), '${items[sig.key]!.name} ×1',
                        red: true),
                  ],
                  const SizedBox(height: 9),
                  Row(children: [
                    if (nx != null && sim.mapUnlocked(m.n)) ...[
                      Expanded(flex: 12, child: KitButton(tone: BtnTone.gold, height: 52, semantics: t.mpTravelThere, onTap: () {
                        widget.g.act((s) => s.travel(m.n), sfx: 'ui_tap');
                        context.go('/');
                      }, child: Padding(padding: const EdgeInsets.only(left: 4), child: Row(mainAxisSize: MainAxisSize.min, children: [
                        St(t.mpTravelThere, size: 15),
                        const SizedBox(width: 6),
                        const PictIcon(Pict.chevronRight, size: 14, color: K.white),
                      ])))),
                      const SizedBox(width: 8),
                    ],
                    Expanded(flex: 10, child: KitButton(tone: BtnTone.dark, height: 52, semantics: t.mpKeepFarming, onTap: () {
                      widget.g.act((s) => s.setFarmMode(true), sfx: 'ui_tap');
                      context.canPop() ? context.pop() : context.go('/');
                    }, child: St(t.mpKeepFarming, size: 12, color: K.muted))),
                  ]),
                ])),
              ]),
              Positioned(left: -2, top: -6, child: PaperSeal(nx != null ? '新地' : '击败', size: 52)),
            ]),
          )))),
          Transform.translate(offset: const Offset(0, -12), child: const _Rod()),
        ]),
      )),
      const Positioned(left: 0, right: 0, top: 0, height: 120, child: IgnorePointer(child: EdgeBand.top(outer: Color(0x990E0814), child: DecoratedBox(decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x990E0814), Color(0x000E0814)])))))),
      Positioned(left: 70, top: 10, width: 266, height: 44, child: Opacity(opacity: .55, child: Stack(clipBehavior: Clip.none, children: [
        RegionBanner(width: 266, height: 44, child: Padding(padding: const EdgeInsets.only(left: 16), child: St(r.name, size: 15))),
        Positioned(left: -14, top: 2, child: Seal(r.seal, size: 40, fontSize: 15)),
      ]))),
      // boss name kept for screen readers
      Positioned(left: 0, top: 0, child: Semantics(label: t.mpBossDefeatedName(boss.name), child: const SizedBox(width: 1, height: 1))),
    ]);
  }

  /// [valueRow] replaces the value text with a row (icon + count rewards); [value] stays its screen-reader text.
  Widget _prow(Widget icon, String label, String value, {Color valueColor = K.ink, bool red = false, List<Widget>? valueRow}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: red ? const Color(0x14B0281A) : const Color(0x247A5A44),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: red ? const Color(0x66B0281A) : const Color(0x737A5A44), width: 1.5),
        ),
        child: Row(children: [
          icon,
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label.toUpperCase(), style: lbl(color: red ? K.sealPaper : K.ink2, size: 9)),
            const SizedBox(height: 1),
            if (valueRow == null)
              Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: nunito(12, color: valueColor, weight: FontWeight.w800, height: 1.2))
            else
              Semantics(label: value, child: ExcludeSemantics(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                  child: Row(mainAxisSize: MainAxisSize.min, children: valueRow)))),
          ])),
        ]),
      );
}

extension on MapDef {
  int get idx => n - 1;
}

/// The scroll's rod with gold end caps (`.rod`).
class _Rod extends StatelessWidget {
  const _Rod();
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: SizedBox(height: 18, child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, right: 0, top: 1, height: 16, child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF8A4A26), K.rose1, K.rose], stops: [0, .55, 1]),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: K.rose, width: 2),
              boxShadow: const [BoxShadow(color: K.shadow50, offset: Offset(0, 3))],
            ),
            foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFFD6A443), width: 1.5)),
          )),
          for (final left in [true, false])
            Positioned(left: left ? -8 : null, right: left ? null : -8, top: -2, child: Container(width: 16, height: 18, decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.gold1, K.gold2, K.gold3]),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: K.rose, width: 2),
            ))),
        ])),
      );
}

class _GiantSeal extends StatelessWidget {
  const _GiantSeal();
  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: -12 * math.pi / 180,
        child: Container(
          width: 150,
          height: 150,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: const RadialGradient(center: Alignment(-.2, -.3), radius: .9, colors: [K.seal1, K.seal2]),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: K.goldEdge, width: 5),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 3), BoxShadow(color: Color(0xCCF04A30), blurRadius: 34),
              BoxShadow(color: Color(0x73140804), offset: Offset(0, 14), spreadRadius: 3)],
          ),
          child: Text('击\n败', textAlign: TextAlign.center, style: brush(62, color: K.goldEdge, height: .9)),
        ),
      );
}

/// The portrait's cracks (board frame 1 SVG, 110 x 110).
class _Cracks extends CustomPainter {
  const _Cracks();
  static final _w = ['M20 28 L44 46 L38 62 L58 78 L54 96', 'M44 46 L66 40 L80 52 L92 48', 'M38 62 L24 72', 'M58 78 L76 84'].map(parsePictPath).toList();
  static final _d = parsePictPath('M22 30 L46 48 L40 64 L60 80');
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..style = PaintingStyle.stroke..strokeWidth = 2.2..strokeJoin = StrokeJoin.round..color = const Color(0xE6FFFFFF);
    for (final x in _w) {
      c.drawPath(x, p);
    }
    c.drawPath(_d, Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = const Color(0xB32A1008));
  }

  @override
  bool shouldRepaint(_Cracks o) => false;
}

/// Shockwave rings and ink splatter around the lair (frame 1).
class _Shock extends CustomPainter {
  final Offset at;
  final double k;
  const _Shock(this.at, this.k);
  @override
  void paint(Canvas c, Size s) {
    final a = (1 - k).clamp(0.0, 1.0);
    c.drawCircle(at + const Offset(0, 40), 60 + 36 * k, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = Color.fromRGBO(255, 243, 214, .7 * a));
    c.drawCircle(at + const Offset(0, 40), 80 + 48 * k, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = Color.fromRGBO(255, 243, 214, .35 * a));
    final ink = Paint()..color = Color.fromRGBO(142, 10, 4, .85 * math.min(1, k * 4));
    for (final (dx, dy, r) in const [(-99.0, -38.0, 7.0), (-111.0, -10.0, 3.0), (105.0, -54.0, 5.0), (123.0, -20.0, 8.0), (-63.0, 86.0, 4.0),
      (81.0, 82.0, 6.0), (19.0, -98.0, 4.0), (-35.0, -80.0, 2.5), (55.0, 100.0, 3.0), (135.0, 50.0, 3.5)]) {
      c.drawCircle(at + Offset(dx, dy + 40), r, ink);
    }
    final streak = Paint()..strokeWidth = 2.5..strokeCap = StrokeCap.round..color = Color.fromRGBO(255, 255, 255, .8 * a);
    c.drawLine(Offset(12, at.dy + 40), Offset(34, at.dy + 40), streak);
    c.drawLine(Offset(8, at.dy + 54), Offset(22, at.dy + 54), streak);
    c.drawLine(Offset(356, at.dy + 40), Offset(378, at.dy + 40), streak);
    c.drawLine(Offset(368, at.dy + 54), Offset(382, at.dy + 54), streak);
  }

  @override
  bool shouldRepaint(_Shock o) => o.k != k || o.at != at;
}

/// Golden Qi pouring from the lair up the trail into the clouds (frame 2), drawn to [k] of its length.
class _QiPath extends CustomPainter {
  final double k, off;
  const _QiPath(this.k, this.off);
  static final _up = parsePictPath('M195 360 C200 300 176 250 186 190 C194 146 224 116 252 82');
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.translate(0, -off);
    // the next land's colour seeping into the clouds
    c.drawOval(Rect.fromCenter(center: Offset(250, 100 + off - 60), width: 240 * k, height: 120 * k),
        Paint()..shader = ui.Gradient.radial(Offset(250, 100 + off - 60), 120 * math.max(k, .01), [const Color(0xE69ADF8A), const Color(0x009ADF8A)]));
    for (final m in _up.computeMetrics()) {
      final p = m.extractPath(0, m.length * k);
      c.drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 18..color = const Color(0x99FFD45A)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      c.drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 5..strokeCap = StrokeCap.round..color = K.gold1);
      final tip = m.getTangentForOffset(m.length * k)?.position;
      if (tip != null) c.drawCircle(tip, 6, Paint()..color = const Color(0xFFFFF0B8)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_QiPath o) => o.k != k || o.off != off;
}

/// The lock shattering into gold shards, and dust falling (frame 3).
class _Shards extends CustomPainter {
  final double k;
  const _Shards(this.k);
  @override
  void paint(Canvas c, Size s) {
    if (k <= 0) return;
    final gold = Paint()..color = K.gold2;
    final edge = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = K.rose;
    const ctr = Offset(100, 100);
    for (final (x, y) in const [(64.0, 36.0), (124.0, 30.0), (140.0, 72.0), (50.0, 80.0), (96.0, 20.0)]) {
      final dir = Offset(x, y) - ctr;
      final at = ctr + dir * (.4 + .8 * k);
      final p = Path()..moveTo(at.dx, at.dy)..lineTo(at.dx + 12, at.dy - 6)..lineTo(at.dx + 10, at.dy + 8)..close();
      c.drawPath(p, gold..color = K.gold2.withValues(alpha: 1 - k * .6));
      c.drawPath(p, edge);
    }
    final dust = Paint()..color = const Color(0xB3C9B49A);
    for (final (x, y, r) in const [(40.0, 170.0, 7.0), (70.0, 184.0, 10.0), (110.0, 188.0, 8.0), (146.0, 178.0, 9.0), (170.0, 162.0, 6.0)]) {
      c.drawCircle(Offset(x, y + 10 * k), r * k, dust);
    }
  }

  @override
  bool shouldRepaint(_Shards o) => o.k != k;
}
