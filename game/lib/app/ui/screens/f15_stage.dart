// F15 Stage map (design/screens/F15_Stage.dc.html): the map's own illustrated climb (gate -> Zone 1 ->
// 2 -> 3 -> the boss lair at the summit) with jade-disc zone nodes (red 击败 seals on cleared ones,
// your pin on the current one), the boss medallion ("Clear Zone 3 to challenge"), the map's Cultivation
// Ground beside the lair (sealed until the boss falls), the next-land teaser, and the zone card with
// its monsters, drops, kills/min, stones/h, drops/h, Battle here and + Routine.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/hero_look.dart';
import '../vm/map_vm.dart';
import '../vm/portraits.dart';
import 'f13_region.dart' show BeatSeal;

class F15Stage extends StatefulWidget {
  final GameController g;
  final int map; // index into maps
  final int? zone; // zone card open on start
  const F15Stage(this.g, {super.key, required this.map, this.zone});
  @override
  State<F15Stage> createState() => _F15StageState();
}

class _F15StageState extends State<F15Stage> {
  late final MapVm vm = MapVm(widget.g);
  late int? card = widget.zone;
  late final ScrollController _scroll;
  double _offset = 0;

  GameController get g => widget.g;
  Sim get sim => g.sim;
  MapDef get m => maps[widget.map];
  int get i => widget.map;

  @override
  void initState() {
    super.initState();
    final focus = sim.bossUnlockedOn(i) && !sim.bossClearedOn(i) ? stageLair : stageZones[vm.hereZone(i)];
    _offset = (focus.dy - 750).clamp(0.0, 1688 - 844.0);
    _scroll = ScrollController(initialScrollOffset: _offset)..addListener(() => setState(() => _offset = _scroll.offset));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool _cleared(int z) => sim.zoneCleared(i, z);
  bool _open(int z) => sim.zoneOpen(i, z);

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final r = regions[sim.regionOf(i)];
    final here = vm.hereZone(i);
    final trail = <(String, TrailTone)>[
      (stageTrail[0], TrailTone.gold),
      for (var z = 0; z < 3; z++) (stageTrail[z + 1], _cleared(z) ? TrailTone.gold : TrailTone.grey),
    ];
    final below = [for (var z = 0; z < 3; z++) if (stageZones[z].dy > _offset + 844 - 40) z];
    return SizedBox(
      width: 390,
      height: 844,
      child: Stack(clipBehavior: Clip.none, children: [
          // full bleed (kit/bleed.dart): the map scrolls under the whole phone, its edges mirrored past the art
          const Positioned.fill(child: Bleed(child: ColoredBox(color: K.page))),
          Positioned.fill(child: BleedMapScroll(
            controller: _scroll,
            height: 1688,
            art: Art.bg('maps/stage/${m.stage}'),
            artHeight: 1688,
            child: SizedBox(width: 390, height: 1688, child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: GestureDetector(onTap: () => KitSound.tap(() => setState(() => card = null), card == null ? null : 'ui_close'),
                  child: KitImage(Art.bg('maps/stage/${m.stage}'), width: 390, height: 1688))),
              Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: MapTrail(trail, gap: 16)))),
              ..._lair(t),
              ..._ground(t),
              for (var z = 2; z >= 0; z--) ..._zone(t, z, here),
              if (card != null) ..._card(t, card!),
            ])),
          )),
          // next-land teaser
          const Positioned(left: 0, right: 0, top: 0, height: 200, child: FogLayer([
            FogSpec(-70, -40, 200, 116, .9), FogSpec(230, -50, 220, 128, .92, reverse: true), FogSpec(270, 20, 170, 100, .75),
            FogSpec(-50, 30, 150, 88, .6, reverse: true),
          ])),
          if (m.n < maps.length)
            Positioned(right: 14, top: 62, child: _dimChip([
              if (!sim.mapUnlocked(m.n)) const PictIcon(Pict.lock, size: 10, color: K.muted, strokeWidth: 3.2),
              St.thin(t.mpLiesBeyond(maps[m.n].name), size: 10.5, color: K.muted),
            ])),
          // header
          const Positioned(left: 0, right: 0, top: 0, height: 110, child: IgnorePointer(child: EdgeBand.top(outer: Color(0x990E0814), child: DecoratedBox(decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x990E0814), Color(0x000E0814)])))))),
          Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => _back(context), semantics: t.mpBackTo(r.name))),
          Positioned(left: 0, right: 0, top: 13, child: Center(child: Container(
            height: 36,
            padding: const EdgeInsets.fromLTRB(7, 0, 12, 0),
            decoration: BoxDecoration(
              gradient: KGrad.roseV,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: K.goldRim, width: 2),
              boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5), BoxShadow(color: K.shadow50, offset: Offset(0, 3), spreadRadius: 1.5)],
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              KitImage(vm.elemIcon(m.element), width: 24, height: 24, semanticLabel: elemNames[m.element]),
              const SizedBox(width: 6),
              St(m.name, size: 16),
              const SizedBox(width: 6),
              KitChip(vm.rangeChip(m), size: 10.5, thin: true),
            ]),
          ))),
          if (below.isNotEmpty)
            Positioned(left: 18, bottom: 16, child: Pressable( // clear of the rounded phone corner
              onTap: () => _scroll.animateTo(math.min(844.0, _offset + 400), duration: const Duration(milliseconds: 500), curve: Curves.easeOut),
              semantics: _belowText(t, below.first),
              child: _dimChip([const PictIcon(Pict.down, size: 10, color: K.muted), St.thin(_belowText(t, below.first), size: 10.5, color: K.muted)]),
            )),
        ]),
    );
  }

  void _back(BuildContext context) {
    g.audio.sfx('ui_tap');
    if (card != null) {
      setState(() => card = null);
      return;
    }
    context.canPop() ? context.pop() : context.go('/map/region/${sim.regionOf(i) + 1}');
  }

  String _belowText(L10n t, int z) {
    final zone = m.zones[z];
    final state = _cleared(z) ? t.mpCleared : _open(z) ? '${sim.winsOn(i)[z]}/$winsToClear' : t.mpLocked;
    return '${zone.name} ${zone.glyph} · $state';
  }

  Widget _dimChip(List<Widget> kids) => Container(
        padding: const EdgeInsets.fromLTRB(9, 2.5, 9, 2.5),
        decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.dim, width: 1.5),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
        child: Row(mainAxisSize: MainAxisSize.min, children: [for (var k = 0; k < kids.length; k++) ...[if (k > 0) const SizedBox(width: 5), kids[k]]]),
      );

  // ------------------------------------------------------------------ boss lair
  List<Widget> _lair(L10n t) {
    final boss = monsters[m.boss]!;
    final open = sim.bossUnlockedOn(i);
    final beaten = sim.bossClearedOn(i);
    final respawn = sim.bossRespawnOn(i);
    final c = stageLair;
    final sub = !open
        ? t.mpClearZone3
        : beaten
            ? (respawn > 0 ? t.mpRespawnsIn(vm.respawn(i)) : t.mpBossReady)
            : t.mpChallenge;
    final label = !open ? t.mpLairLocked(boss.name) : t.mpLairOpen(boss.name, sub);
    return [
      Positioned(left: c.dx - 80, top: c.dy - 80, child: IgnorePointer(child: Looping(builder: (cx, tm) => Opacity(opacity: Kf.pulse(tm),
          child: const RadialGlow(width: 160, height: 160, colors: [Color(0x8CF04A30), Color(0x33F04A30), Color(0x00F04A30)], stops: [0, .55, 1]))))),
      Positioned(left: c.dx - 58, top: c.dy - 58, child: IgnorePointer(child: Looping(builder: (cx, tm) => Transform.rotate(angle: Kf.spin(tm, 14),
          child: const DashedCircle(size: 116, width: 2.5, color: Color(0xE6FF785A)))))),
      Positioned(left: c.dx - 48, top: c.dy - 48, width: 96, height: 96, child: Pressable(
        onTap: () => _challenge(open),
        sink: 0,
        semantics: label,
        child: Container(
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: K.lac2, width: 4),
              boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 2.5), BoxShadow(color: K.shadow50, offset: Offset(0, 5), spreadRadius: 2.5)]),
          child: ClipOval(child: Stack(clipBehavior: Clip.hardEdge, children: [
            const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(center: Alignment(0, -.3), radius: .8,
                colors: [Color(0xFF2E4A8A), Color(0xFF0E1A3A)])))),
            Positioned.fromRect(rect: portraitCrop(MonsterArt.sprite(boss), 96).translate(-4, -4), child: KitImage(MonsterArt.path(boss),
                filter: beaten ? grayBright(.9, .6) : null)),
            if (!open) const Positioned.fill(child: ColoredBox(color: Color(0x6B0A0612))),
            Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: K.goldEdge, width: 2)))),
          ])),
        ),
      )),
      if (!open) Positioned(left: c.dx + 22, top: c.dy + 18, child: IgnorePointer(child: KitImage(Art.ui('kit/map/lock_badge'), width: 30, height: 30,
          dropShadow: const Offset(0, 2), dropColor: K.shadow50))),
      if (beaten) Positioned(left: c.dx - 16, top: c.dy - 14, child: const IgnorePointer(child: BeatSeal(size: 62))),
      // 48 wide like the board, wider (centred) when the word is ("THỦ LĨNH" ran past both ends)
      Positioned(left: c.dx - 45, top: c.dy + 38, width: 90, child: IgnorePointer(child: Center(child: Container(
        constraints: const BoxConstraints(minWidth: 48),
        padding: const EdgeInsets.fromLTRB(5, 1.5, 5, 1.5),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.lac1, K.lac2, Color(0xFF7A0E06)], stops: [0, .6, 1]),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: K.goldEdge, width: 1.5),
          boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)],
        ),
        child: St(t.bvBossTag, size: 11, align: TextAlign.center),
      )))),
      // plates keep 12 px from the screen edges (rounded phone corners)
      Positioned(left: c.dx.clamp(95.0, 295.0) - 120, top: c.dy + 64, width: 240, child: IgnorePointer(child: Column(children: [
        RegionBanner(width: 166, child: St(boss.name, size: 13)),
        const SizedBox(height: 3),
        MapSub(children: [
          if (!open) const PictIcon(Pict.lock, size: 10, color: K.goldEdge),
          St.thin(sub, size: 10.5, color: K.hpText),
        ]),
      ]))),
    ];
  }

  void _challenge(bool open) {
    if (!open) {
      g.audio.sfx('ui_error');
      return;
    }
    // to the map's zone 3, then the boss entrance on Battle (boss_intro.dart) starts the fight
    g.act((s) => s.travel(i, zone: 2, farm: true), sfx: 'ui_tap');
    context.go('/');
    final m = maps[i];
    g.startBossIntro(m.boss, m.name, then: () => g.act((s) => s.challengeBoss()));
  }

  // ------------------------------------------------------------------ the map's Cultivation Ground
  List<Widget> _ground(L10n t) {
    final gd = vm.groundOf(i);
    if (gd == null) return const [];
    final sealed = !sim.groundUnlocked(gd.id);
    final usable = sim.groundUsable(gd.id);
    final c = stageGround + const Offset(3, 6);
    final kind = gd.meditate ? t.tileCultivate : t.tileTrain;
    final sub = '$kind ${fmtMult(sim.groundEffMult(gd))}${sealed ? ' · ${t.mpSealed}' : !usable ? ' · ${t.mpRequires('${realmAbbr(gd.minRealm)} ${gd.minLevel}')}' : ''}';
    return [
      Positioned(left: c.dx - 32, top: c.dy - 32, child: IgnorePointer(child: DashedCircle(size: 64, width: 2,
          color: gd.meditate ? const Color(0xD9C8FFE6) : const Color(0xD9DCD6F5)))),
      Positioned(left: c.dx - 26, top: c.dy - 26, width: 52, height: 52, child: Pressable(
        onTap: () {
          g.audio.sfx('ui_tap');
          context.push('/map/region/${sim.regionOf(i) + 1}?f=${gd.kind}&sel=${gd.id}');
        },
        sink: 0,
        semantics: sealed ? t.mpGroundPinSealed(gd.name, gd.meditate ? t.mpSite : t.mpGround, fmtMult(sim.groundEffMult(gd)), t.mpSealedUntil(gd.bossName ?? ''))
            : t.mpGroundPin(gd.name, gd.meditate ? t.mpSite : t.mpGround, fmtMult(sim.groundEffMult(gd))),
        child: KitImage(Art.ui(gd.meditate ? 'kit/map/node_ground_meditate' : 'kit/map/node_ground_train'), width: 52, height: 52,
            dropShadow: const Offset(0, 2), dropColor: K.shadow50, filter: sealed ? grayBright(.6, .72) : null),
      )),
      if (sealed) Positioned(left: c.dx + 12, top: c.dy - 30, child: IgnorePointer(child: KitImage(Art.ui('kit/map/lock_badge'), width: 22, height: 22))),
      Positioned(left: (c.dx - 40).clamp(117.0, 273.0) - 120, top: c.dy + 34, width: 240, child: IgnorePointer(child: Column(children: [
        RegionBanner(width: 210, child: FittedBox(fit: BoxFit.scaleDown, child: St(gd.name, size: 11.5, color: K.muted))),
        const SizedBox(height: 3),
        MapSub(children: [St.thin(sub, size: 10.5, color: gd.meditate ? K.jade1 : K.vioText)]),
      ]))),
    ];
  }

  // ------------------------------------------------------------------ zone nodes
  List<Widget> _zone(L10n t, int z, int here) {
    final c = stageZones[z];
    final zone = m.zones[z];
    final cleared = _cleared(z);
    final open = _open(z);
    final current = open && z == here && !(cleared && z < here);
    final mineIsHere = i == g.state.mapIdx && z == math.min(g.state.zone, 2);
    final winsLeft = z > 0 ? winsToClear - sim.winsOn(i)[z - 1] : 0;
    final label = current
        ? t.mpZoneHere('${z + 1}', zone.name, '${sim.winsOn(i)[z]}', '$winsToClear')
        : cleared
            ? t.mpZoneCleared('${z + 1}', zone.name)
            : t.mpZoneLocked('${z + 1}', zone.name, '$winsLeft', '$z');
    final out = <Widget>[];
    if (current) {
      out.add(Positioned(left: c.dx - 48, top: c.dy - 48, child: IgnorePointer(child: Looping(builder: (cx, tm) => Opacity(opacity: Kf.pulse(tm),
          child: const RadialGlow(width: 96, height: 96, colors: [Color(0xCCFFE7A0), Color(0x4DFFD45A), Color(0x00FFD45A)], stops: [0, .55, 1]))))));
    }
    final size = current ? 60.0 : 50.0;
    final node = current ? 'kit/map/node_stage_current' : cleared ? 'kit/map/node_stage_cleared' : open ? 'kit/map/node_stage_current' : 'kit/map/node_stage_locked';
    out.add(Positioned(left: c.dx - size / 2, top: c.dy - size / 2, width: size, height: size, child: Pressable(
      onTap: () {
        g.audio.sfx('ui_tap');
        setState(() => card = card == z ? null : z);
      },
      sink: 0,
      semantics: label,
      child: Stack(alignment: Alignment.center, children: [
        KitImage(Art.ui(node), width: size, height: size, dropShadow: const Offset(0, 2), dropColor: K.shadow50),
        Text(zone.glyph, style: brush(current ? 22 : 20, color: current || (open && !cleared) ? K.goldEdge : cleared ? const Color(0xFF0E3A2C) : K.tanDim2).copyWith(
            shadows: current || (open && !cleared) ? const [Shadow(color: K.rose, blurRadius: 2), Shadow(color: K.rose, offset: Offset(0, 2))] : null)),
      ]),
    )));
    if (cleared && !current) {
      out.add(Positioned(left: c.dx + 10, top: c.dy - 30, child: const IgnorePointer(child: MiniBeatSeal())));
    }
    if (mineIsHere) {
      out.add(Positioned(left: c.dx - 20, top: c.dy - 84, child: IgnorePointer(child: PlayerPin(portrait: heroLook(g.sim, 'portrait').path))));
    }
    final plateW = current ? 136.0 : 170.0;
    out.add(Positioned(left: c.dx.clamp(12 + plateW / 2, 378 - plateW / 2) - 120, top: c.dy + (current ? 34 : 30), width: 240,
        child: IgnorePointer(child: Column(children: [
      RegionBanner(width: plateW, child: St(zone.name, size: 12, color: open ? K.white : K.muted)),
      if (!open) ...[
        const SizedBox(height: 3),
        MapSub(children: [St.thin(t.mpMoreWins('$winsLeft'), size: 10.5, color: K.muted)]),
      ],
    ]))));
    return out;
  }

  // ------------------------------------------------------------------ zone card
  List<Widget> _card(L10n t, int z) {
    final c = stageZones[z];
    final zone = m.zones[z];
    final open = _open(z);
    final wins = sim.winsOn(i)[z];
    final rightSide = c.dx > 195;
    final left = rightSide ? c.dx - 30 - 228 : c.dx + 30 + 13;
    final top = c.dy - 202;
    final est = open ? sim.combatEstimate(i, z) : null;
    final kpm = vm.fx?.kpm ?? est?.killsPerMin.toStringAsFixed(1) ?? '—';
    final sph = vm.fx?.sph ?? (est == null ? '—' : fmtNum(est.stonesPerHour));
    final dph = vm.fx?.dph ?? (est == null ? '—' : est.dropsPerHour.round().toString());
    final tier = zone.tier;
    final drops = <(String, String, String)>[
      ('kit/rarity/rarity_earth', 'items/armor/bracers_t${math.min(tier, maxGearTier)}', t.mpGearTier('$tier')),
      ('kit/rarity/rarity_spirit', items[beastCoreByTier[m.tier]]!.icon, items[beastCoreByTier[m.tier]]!.name),
      for (final id in m.materials.keys.take(2)) ('kit/rarity/rarity_mortal', items[id]!.icon, items[id]!.name),
    ];
    final stones = tierStones[tier] * zone.stones;
    return [
      Positioned(left: left, top: top, width: 228, child: Semantics(
        label: t.mpZoneCardLabel('${z + 1}', zone.name),
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: rightSide ? null : -13, right: rightSide ? -13 : null, top: 196,
              child: CustomPaint(size: const Size(13, 18), painter: _Tail(rightSide))),
          DecoratedBox(
            decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x99000000), offset: Offset(0, 10), blurRadius: 24)]),
            child: KitCard(width: 228, padding: const EdgeInsets.fromLTRB(2, 4, 2, 2), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(t.mpZoneTitle('${z + 1}', zone.name), size: 15))),
                const SizedBox(width: 6),
                Text(zone.glyph, style: brush(20).copyWith(shadows: const [Shadow(color: K.rose, offset: Offset(0, 2))])),
              ]),
              const SizedBox(height: 5),
              Row(children: [
                Expanded(child: KitBar(wins / winsToClear, height: 6)),
                const SizedBox(width: 6),
                St.thin(t.mpWins('$wins', '$winsToClear'), size: 11, color: K.goldEdge),
              ]),
              const SizedBox(height: 8),
              for (final id in zone.roster) ...[
                _monRow(t, id),
                const SizedBox(height: 4),
              ],
              const SizedBox(height: 4),
              Row(children: [
                for (final d in drops) ...[
                  Semantics(label: d.$3, child: SizedBox(width: 36, height: 36, child: Stack(children: [
                    Positioned.fill(child: KitImage(Art.ui(d.$1))),
                    Positioned(left: 6, top: 6, width: 24, height: 24, child: KitImage(Art.ui(d.$2))),
                  ]))),
                  const SizedBox(width: 4),
                ],
                // all the room right of the drops (a Spacer beside it halved that: "2000" drew at 4 px)
                Expanded(child: Align(alignment: Alignment.centerRight, child: FittedBox(fit: BoxFit.scaleDown,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      KitImage(Art.ui('hub/cur_stone'), width: 18, height: 18),
                      const SizedBox(width: 3),
                      St.thin(fmtNum(stones), size: 11),
                    ])))),
              ]),
              const SizedBox(height: 7),
              DefaultTextStyle(
                style: nunito(10.5, color: K.muted, height: 1.2),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Shrink(_stat(kpm, t.mpKillsPerMin)),
                  Shrink(_stat(sph, t.mpStonesPerHour), alignment: Alignment.center),
                  Shrink(_stat(dph, t.mpDropsPerHour), alignment: Alignment.centerRight),
                ]),
              ),
              const SizedBox(height: 9),
              Row(children: [
                // the label wraps onto a second line before the button shrinks it ("Chiến đấu ở đây" drew at 8 px)
                Expanded(child: LayoutBuilder(builder: (context, box) => KitButton(
                  tone: BtnTone.red,
                  height: 48,
                  onTap: open ? () => _battleHere(z) : null,
                  semantics: t.mpBattleHereLabel('${z + 1}'),
                  child: SizedBox(width: box.maxWidth - 28, child: Text(t.mpBattleHere, maxLines: 2, textAlign: TextAlign.center,
                      style: baloo(12, color: open ? K.white : K.muted, height: 1.05).copyWith(shadows: KOutline.st))),
                ))),
                const SizedBox(width: 8),
                KitButton(
                  tone: BtnTone.dark,
                  width: 88,
                  height: 48,
                  onTap: open ? () => _addToRoutine(t, z) : null,
                  semantics: t.mpAddRoutineLabel('${z + 1}'),
                  child: St(t.mpAddRoutine, size: 11, color: open ? K.vioText : K.muted),
                ),
              ]),
            ])),
          ),
        ]),
      )),
    ];
  }

  Widget _stat(String v, String k) => Text.rich(TextSpan(children: [
        TextSpan(text: v, style: const TextStyle(color: K.cream, fontWeight: FontWeight.w800)),
        TextSpan(text: ' $k'),
      ]));

  Widget _monRow(L10n t, String id) {
    final mon = monsters[id]!;
    return Container(
      height: 24,
      padding: const EdgeInsets.fromLTRB(3, 0, 8, 0),
      decoration: BoxDecoration(color: const Color(0x991A0804), borderRadius: BorderRadius.circular(12), border: Border.all(color: K.roseRim, width: 1.5)),
      child: Row(children: [
        SizedBox(width: 30, height: 21, child: OverflowBox(maxHeight: 30, maxWidth: 30, child: CropCircle(img: MonsterArt.path(mon), size: 30,
            imgRect: portraitCrop(MonsterArt.sprite(mon), 30), border: 1.5, ring: elemDiscColor(mon.element), ringWidth: 1))),
        const SizedBox(width: 6),
        Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St.thin(mon.name, size: 11.5))),
        const SizedBox(width: 4),
        Text(mon.archetype, style: nunito(10, color: K.tanDim2, height: 1)),
      ]),
    );
  }

  static Color elemDiscColor(Elem e) => const {Elem.metal: Color(0xFFD8DDE6), Elem.water: Color(0xFF7CC4EA), Elem.wood: Color(0xFF8CE07C),
        Elem.fire: Color(0xFFFF9A6A), Elem.earth: Color(0xFFE0B878)}[e] ?? K.tanDim2;

  /// "+ Routine": this zone becomes the Routine's Battle step (the first one; a new first step when it
  /// has none and a step is free), then the Routine editor (F60) opens to show it.
  void _addToRoutine(L10n t, int z) {
    if (!sim.routinesUnlocked) {
      g.act((sm) => sm.notice('info', t.lfRoutinesLocked(unlockById('routines').at), {'tone': 'error'}), sfx: 'ui_error');
      return;
    }
    final r = sim.routineOrPreset.copy();
    final where = '$i:$z';
    final b = r.steps.indexWhere((st) => st.act == Activity.battle.index);
    if (b >= 0) {
      r.steps[b].where = where;
    } else if (r.steps.length < sim.routineStepsMax) {
      r.steps.insert(0, RoutineStep(Activity.battle.index, 'hpBelow', where: where, v: g.state.retreatPct));
    } else {
      g.act((sm) => sm.notice('info', t.mpRoutineFull, {'tone': 'error'}), sfx: 'ui_error');
      context.push('/routine');
      return;
    }
    g.act((sm) {
      if (sm.saveRoutine(r)) sm.notice('info', t.mpAddedRoutine);
    }, sfx: 'ui_tap');
    context.push('/routine');
  }

  void _battleHere(int z) {
    g.act((s) => s.travel(i, zone: z, farm: z != vm.frontier(i)), sfx: 'ui_tap');
    context.go('/');
  }
}

class _Tail extends CustomPainter {
  final bool right;
  const _Tail(this.right);
  @override
  void paint(Canvas c, Size s) {
    final p = Path();
    if (right) {
      p..moveTo(0, 0)..lineTo(s.width, s.height / 2)..lineTo(0, s.height);
    } else {
      p..moveTo(s.width, 0)..lineTo(0, s.height / 2)..lineTo(s.width, s.height);
    }
    c.drawPath(p..close(), Paint()..color = K.rose);
  }

  @override
  bool shouldRepaint(_Tail o) => o.right != right;
}

/// `.mseal`: the 30 px red 击败 seal on a cleared zone node (shared with F16).
class MiniBeatSeal extends StatelessWidget {
  const MiniBeatSeal({super.key});
  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: -12 * math.pi / 180,
        child: Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: const RadialGradient(center: Alignment(-.2, -.3), radius: .9, colors: [K.seal1, K.seal2]),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: K.goldEdge, width: 2),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5), BoxShadow(color: K.shadow50, offset: Offset(0, 2))],
          ),
          child: Text('击\n败', textAlign: TextAlign.center, style: brush(12, color: K.goldEdge, height: .9)),
        ),
      );
}

