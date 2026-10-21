// The Battle screen, laid out like the ★ Battle · live sim board (content/14-UI-Tutorial §2.2):
// no top bar, map pill + settings, zone progress rail, nameplates, 2x2 readouts, combat-art
// cooldown medallions + boss button, loot feed, activity tiles.

import 'dart:math' as math;
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../core/data.dart';
import '../core/model.dart';
import 'battle_stage.dart';
import '../core/sim.dart';
import 'controller.dart';
import 'sheets.dart';
import 'ui.dart';

class BattleScreen extends StatefulWidget {
  final GameController g;
  const BattleScreen(this.g, {super.key});
  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen> {
  late final BattleStage stage = BattleStage(widget.g);
  GameController get g => widget.g;

  @override
  Widget build(BuildContext context) {
    final s = g.state, sim = g.sim;
    final e = sim.enemy;
    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xFF0E1626), Color(0xFF0E1626), kRose], stops: [0, 0.66, 1])),
      child: Stack(children: [
        Positioned(left: 0, top: 0, width: 390, height: 560, child: GameWidget(game: stage)),
        Positioned(left: 0, right: 0, top: 0, height: 140, child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF0E0814).withValues(alpha: 0.55), Colors.transparent]))))),
        // map pill + combat settings
        Positioned(left: 10, top: 14, child: GestureDetector(
          onTap: () => showGrounds(context, g),
          child: RosePill(pad: const EdgeInsets.fromLTRB(3, 3, 12, 3), child: Row(children: [
            img('el_wood', w: 28, h: 28), const SizedBox(width: 6), St(map1.name, size: 15), const SizedBox(width: 6),
            Text('· ${s.zone >= 3 ? '首' : map1.zones[s.zone].glyph}', style: brush(17)),
          ])),
        )),
        Positioned(right: 10, top: 9, child: GestureDetector(
          onTap: () => showCombatSettings(context, g),
          child: Container(width: 44, height: 44, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: kRose, width: 2.5),
              gradient: const RadialGradient(colors: [Color(0xFF8A4A26), kRoseMid, kRose]), boxShadow: const [BoxShadow(color: kGoldDeep, spreadRadius: 1.5)]),
              child: const Icon(Icons.tune, color: kGoldLight, size: 22)),
        )),
        Positioned(left: 36, top: 60, width: 318, height: 68, child: _rail()),
        if (e != null && e.boss) Positioned(left: 62, right: 62, top: 136, child: _bossBar(e)),
        // hero nameplate + bars
        Positioned(left: 36, top: 186, width: 98, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [_glyphDisc(realms[s.realm].hanzi.characters.first, const Color(0xFF3FC79A)), const SizedBox(width: 4), St(s.name, size: 12)]),
          const SizedBox(height: 3),
          PoolBar(value: s.hp, max: sim.hpMaxEff, tick: s.retreatPct),
          const SizedBox(height: 3),
          PoolBar(value: s.qi, max: s.qiMax, qi: true, height: 6),
          if (sim.poison.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Row(children: [img('st_poison', w: 18, h: 18), St('×${sim.poison.length}', size: 11, color: const Color(0xFF9BE07C))])),
        ])),
        if (e != null && !e.boss) _enemyHud(e),
        if (s.activity != Activity.battle) Positioned(left: 30, right: 30, top: 300, child: Center(child: RosePill(
            child: Text(s.routineReturnToBattle ? 'Retreated · training back to full' : 'Not battling', style: baloo(14, color: kCream))))),
        Positioned(left: 40, right: 40, top: 418, child: _readouts()),
        Positioned(left: 0, right: 0, top: 500, height: 96, child: _skillsRow()),
        // loot feed
        Positioned(left: 0, right: 0, top: 600, height: 112, child: Container(decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [kRoseMid, kRose]),
            border: Border(top: BorderSide(color: kGoldDeep, width: 2))))),
        Positioned(left: 12, right: 70, top: 610, child: Row(children: [const St('Loot', size: 13, color: kGoldLight), const Spacer(), St('${s.kills} kills', size: 11.5, color: const Color(0xFFF2D9A8))])),
        Positioned(left: 14, top: 634, child: Row(children: [for (final l in g.recentLoot) Padding(padding: const EdgeInsets.only(right: 12), child: _lootSlot(l))])),
        Positioned(right: 4, top: 660, child: GestureDetector(
          onTap: () => g.act((sm) => sm.s.autoRoutine = !sm.s.autoRoutine, sfx: 'ui_tap'),
          child: SizedBox(width: 56, height: 66, child: Stack(alignment: Alignment.topCenter, children: [
            Opacity(opacity: s.autoRoutine ? 1 : 0.45, child: img('act_auto', w: 56, h: 56)),
            Positioned(top: 48, child: St(s.autoRoutine ? 'Auto' : 'Auto off', size: 12, color: s.autoRoutine ? Colors.white : kDim)),
          ])),
        )),
        Positioned(left: 0, right: 0, bottom: 0, child: ActivityTiles(g)),
        ToastLayer(g, top: 300),
      ]),
    );
  }

  Widget _glyphDisc(String ch, Color bg) => Container(width: 17, height: 17, alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: bg, border: Border.all(color: kRose, width: 1.5)),
      child: Text(ch, style: brush(12, color: kRose)));

  Widget _enemyHud(Enemy e) {
    final h = e.def.height;
    final top = math.max(150.0, ground - h - 34);
    final elGlyph = {Elem.wood: '木', Elem.earth: '土', Elem.water: '水', Elem.metal: '金', Elem.fire: '火'}[e.def.element] ?? '';
    final elCol = {Elem.wood: const Color(0xFF9BE07C), Elem.earth: const Color(0xFFD6A443), Elem.water: const Color(0xFF7CC4EA)}[e.def.element] ?? kMuted;
    return Positioned(left: 236, top: top, width: 140, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [_glyphDisc(elGlyph, elCol), const SizedBox(width: 4), St(e.def.name, size: e.def.name.length > 16 ? 11 : 12)]),
      const SizedBox(height: 3),
      PoolBar(value: e.hp, max: e.hpMax),
    ]));
  }

  Widget _bossBar(Enemy e) => Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(padding: const EdgeInsets.fromLTRB(6, 2, 6, 1), decoration: BoxDecoration(color: kLacquer, borderRadius: BorderRadius.circular(6), border: Border.all(color: kGoldLight, width: 1.5)),
              child: const St('BOSS', size: 10)),
          const SizedBox(width: 6),
          St(e.def.name, size: 14),
          if (e.shield > 0) ...[const SizedBox(width: 6), St('shield ${e.shield.toStringAsFixed(0)}', size: 11, color: const Color(0xFF9BE07C))],
        ]),
        const SizedBox(height: 3),
        PoolBar(value: e.hp, max: e.hpMax, height: 12, tick: 0.5),
      ]);

  Widget _rail() {
    final s = g.state, sim = g.sim;
    const stops = [0.0, 0.3, 0.6, 0.9];
    const railX = 34.0, railW = 276.0;
    final frontier = s.zoneWins.indexWhere((w) => w < winsToClear);
    final f = frontier < 0 ? (s.bossCleared ? 1.0 : stops[3]) : stops[frontier] + (stops[frontier + 1] - stops[frontier]) * s.zoneWins[frontier] / winsToClear;
    final plaque = frontier < 0 ? (s.bossCleared ? 'Grove cleared' : 'Boss awaits') : '${map1.zones[frontier].name} · ${s.zoneWins[frontier]}/$winsToClear';
    final headX = railX + f * railW;
    Widget disc(int i) {
      final cleared = s.zoneWins[i] >= winsToClear;
      final now = i == frontier;
      final colors = cleared ? const [Color(0xFF9AFFD8), Color(0xFF2FC49A), Color(0xFF0E6A50)] : now ? const [Color(0xFFFFF6C8), kGold, Color(0xFF8A5A1E)] : const [Color(0xFF8A6A50), Color(0xFF4A2A16)];
      return Container(width: 28, height: 28, alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(center: const Alignment(-0.25, -0.4), colors: colors),
              border: Border.all(color: kRose, width: 2), boxShadow: [BoxShadow(color: kGoldDeep, spreadRadius: 0.5), if (now) BoxShadow(color: kGoldLight.withValues(alpha: 0.8), blurRadius: 10)]),
          child: Text(map1.zones[i].glyph, style: brush(16, color: cleared ? const Color(0xFF0E3A2C) : now ? const Color(0xFF4A0A04) : const Color(0xFFC9B49A))));
    }

    return Stack(clipBehavior: Clip.none, children: [
      Positioned(left: railX, top: 22, width: railW, height: 14, child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(7), border: Border.all(color: kRose, width: 2),
            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [kRoseMid, kRose]),
            boxShadow: const [BoxShadow(color: kGoldDeep, spreadRadius: 0.8)]),
        child: Align(alignment: Alignment.centerLeft, child: FractionallySizedBox(widthFactor: f.clamp(0.02, 1.0), child: Container(
            margin: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(5), gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Color(0xFFFFF6C8), Color(0xFFFFD45A), Color(0xFFE8A030)]), boxShadow: [BoxShadow(color: const Color(0xFFFFD45A).withValues(alpha: 0.9), blurRadius: 8)])))),
      )),
      for (var i = 0; i < 3; i++)
        Positioned(left: railX + stops[i + 1] * railW - 14, top: 30, child: Column(children: [Container(width: 2, height: 8, color: kGold), disc(i)])),
      Positioned(left: railX + railW - 16, top: 30, child: Column(children: [
        Container(width: 2, height: 7, color: kGold),
        Opacity(opacity: sim.bossUnlocked ? 1 : 0.55, child: ClipOval(child: Container(width: 32, height: 32, color: const Color(0xFF0E1A3A),
            child: OverflowBox(maxWidth: 70, maxHeight: 70, child: img('mon_viper_king', w: 60, h: 62))))),
      ])),
      // flaming Qi pearl
      Positioned(left: -6, top: 4, child: Container(width: 40, height: 40, decoration: const BoxDecoration(shape: BoxShape.circle,
          gradient: RadialGradient(colors: [Color(0xFFFFFDF0), Color(0xFFFFD45A), Color(0xFFFF8A3A), Color(0x00FF8A3A)], stops: [0, 0.35, 0.6, 1])))),
      Positioned(left: (headX - 52).clamp(0.0, 318.0 - 104), top: 0, width: 104, child: Container(
        padding: const EdgeInsets.fromLTRB(2, 3, 2, 2),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(7), border: Border.all(color: kRose, width: 1.5),
            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [kGoldLight, kGoldDeep, Color(0xFF8A5A1E)])),
        child: St(plaque, size: 11, align: TextAlign.center),
      )),
    ]);
  }

  Widget _readouts() {
    final s = g.state;
    final kpm = g.killsPerMin;
    final zi = math.min(s.zone, 2);
    final sph = kpm * 60 * map1.stonesPerKill * map1.zones[zi].stones;
    final dph = kpm * 60 * (dropBeastCore + dropMaterial + dropGear);
    final eta = g.retreatEtaMin;
    Widget pill(IconData ic, Color c, String b, String rest) => RosePill(child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(ic, size: 14, color: c), const SizedBox(width: 5), Text(b, style: baloo(12, color: kGoldLight)), Text(rest, style: baloo(12, color: kCream))]));
    return Wrap(spacing: 8, runSpacing: 5, alignment: WrapAlignment.center, children: [
      pill(Icons.flash_on, kGoldLight, kpm.toStringAsFixed(1), '/min'),
      pill(Icons.diamond_outlined, const Color(0xFF8FDCFF), fmt(sph), '/h'),
      pill(Icons.shopping_bag_outlined, kGoldLight, fmt(dph), ' drops/h'),
      pill(Icons.arrow_back, kHp1, 'Retreat ', eta == null ? '—' : eta < 1 ? '<1m' : '~${eta.round()}m'),
    ]);
  }

  Widget _skillsRow() {
    final s = g.state, sim = g.sim;
    final slots = <Widget>[];
    for (var i = 0; i < 3; i++) {
      final open = i < sim.openArtSlots;
      final id = s.artSlots[i];
      final art = id == null ? null : arts[id];
      final cd = art == null ? 0.0 : (s.artCd[id] ?? 0);
      final noQi = art != null && s.qi < art.qiCost * s.qiMax;
      final ready = art != null && cd <= 0 && !noQi;
      final veil = art == null ? 0.0 : noQi && cd <= 0 ? 1.0 : (cd / art.cooldown).clamp(0.0, 1.0);
      slots.add(GestureDetector(
        onTap: () => showArts(context, g, i),
        child: SizedBox(width: 68, height: 76, child: Column(children: [
          Container(width: 54, height: 54, decoration: BoxDecoration(shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: ready ? kGoldLight.withValues(alpha: 0.9) : kGoldDeep, spreadRadius: ready ? 2.5 : 1.5, blurRadius: ready ? 8 : 0)]),
            child: ClipOval(child: Stack(fit: StackFit.expand, children: [
              Container(decoration: BoxDecoration(gradient: RadialGradient(colors: open ? const [Color(0xFF8A4A26), kRoseMid, kRose] : const [Color(0xFF6A5040), kRose]))),
              if (art != null) Padding(padding: const EdgeInsets.all(3), child: img(art.icon)),
              if (art == null) Icon(open ? Icons.add : Icons.lock, color: open ? kGoldLight.withValues(alpha: 0.6) : const Color(0xFFC9B49A), size: 22),
              if (veil > 0) Align(alignment: Alignment.bottomCenter, child: FractionallySizedBox(heightFactor: veil, widthFactor: 1,
                  child: Container(color: const Color(0xB80A0612)))),
              if (cd > 0) Center(child: St('${cd.ceil()}s', size: 16)),
            ]))),
          const SizedBox(height: 3),
          St(art?.name ?? (open ? 'Empty' : 'Slot ${i + 1} · ${realms.length > artSlotRealm[i] ? realms[math.min(artSlotRealm[i], realms.length - 1)].id : 'SF'}'),
              size: 10.5, color: ready ? kGoldLight : open ? kMuted : kDim),
        ])),
      ));
    }
    final bossOpen = sim.bossUnlocked;
    final bossReady = sim.bossReady && s.zone != 3;
    final tag = s.zone == 3 ? 'Fighting' : !bossOpen ? '' : bossReady ? 'Challenge' : fmtTime(s.bossRespawn);
    return Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
      ...slots,
      Padding(padding: const EdgeInsets.only(top: 24), child: Container(width: 14, height: 3, color: kGold)),
      GestureDetector(
        onTap: () {
          if (bossReady) {
            g.act((sm) => sm.challengeBoss(), sfx: 'map_seal_slam');
          } else {
            g.audio.sfx('ui_error');
          }
        },
        child: SizedBox(width: 96, height: 96, child: Column(children: [
          Transform.translate(offset: const Offset(0, -8), child: img(bossOpen ? 'node_boss' : 'node_boss_locked', w: 64, h: 64)),
          bossOpen
              ? Container(padding: const EdgeInsets.fromLTRB(7, 2, 7, 1),
                  decoration: BoxDecoration(color: bossReady || s.zone == 3 ? kLacquer : const Color(0xFF4A3E5A), borderRadius: BorderRadius.circular(7), border: Border.all(color: kGoldLight, width: 1.5)),
                  child: St(tag, size: 11))
              : const St('Viper King', size: 10.5, color: kDim),
        ])),
      ),
    ]);
  }

  Widget _lootSlot(Map<String, dynamic> l) {
    final def = items[l['id']]!;
    final r = l['r'] as int;
    final fresh = g.frame - (l['fresh'] as int) < 20;
    return AnimatedScale(
      scale: fresh ? 1.12 : 1.0,
      duration: const Duration(milliseconds: 200),
      child: SizedBox(width: 46, height: 46, child: Stack(clipBehavior: Clip.none, children: [
        img('rarity_${rarityNames[r].toLowerCase()}', w: 46, h: 46),
        Positioned(left: 8, top: 8, child: img(def.icon, w: 30, h: 30)),
        Positioned(right: -5, bottom: -5, child: Container(padding: const EdgeInsets.fromLTRB(5, 0, 5, 0),
            decoration: BoxDecoration(color: kRose, borderRadius: BorderRadius.circular(8), border: Border.all(color: kGold, width: 1.5)),
            child: Text('×${l['n']}', style: baloo(11, color: kCream, height: 1.35)))),
      ])),
    );
  }
}
