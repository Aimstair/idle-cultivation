// View model of the Battle view (F10) and its Combat settings panel (F11): everything the HUD shows,
// read from the core in one place. Values the core has no API for are computed here (marked
// DERIVED) and listed in the M1 report; board fixtures override only the headless readouts.

import 'dart:math' as math;
import 'package:flutter/painting.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/art.dart';
import '../kit/monster_art.dart';
import '../kit/slots.dart' show SlotRarity;
import '../kit/tokens.dart';
import 'm1_fixture.dart';
import 'portraits.dart';

enum StationState { done, now, todo }

enum BossDisc { lock, ready, beat }

enum BossBtn { locked, ready, fighting, cooling }

class SkillVm {
  final String name, label;
  final String? icon; // null = locked / empty slot
  final Gradient face;
  final String? cost;
  final double veil; // 0..1, height of the cooldown veil
  final String? secs; // cooldown seconds left
  final bool ready, locked;
  final Color color;
  const SkillVm({required this.name, required this.label, this.icon, required this.face, this.cost, this.veil = 0, this.secs,
      this.ready = false, this.locked = false, this.color = K.white});
}

/// One slot of the loot panel: [icon] under ui/ (kit ItemSlot), "×N" (compact numbers for currencies).
class LootVm {
  final String icon, count, name;
  final SlotRarity rarity;
  final int fresh;
  final bool currency;
  const LootVm(this.icon, this.rarity, this.count, this.name, this.fresh, {this.currency = false});
}

class StatusVm {
  final String icon, label;
  final int stacks;
  const StatusVm(this.icon, this.label, [this.stacks = 0]);
}

/// The element disc colours of nameplates (board F10/F11: Metal #D8DDE6, Water #7CC4EA; the others
/// follow the element colours of VFX-BRIEF rule 5: an assumption).
const elemDisc = <Elem, Color>{
  Elem.metal: Color(0xFFD8DDE6), Elem.water: Color(0xFF7CC4EA), Elem.wood: Color(0xFF8CE07C), Elem.fire: Color(0xFFFF9A6A),
  Elem.earth: Color(0xFFE0B878), Elem.none: Color(0xFFC9B49A),
};

/// Combat-art medallion faces per element (F11: Metal, Wood; the others derived from VFX-BRIEF colours).
Gradient artFace(Elem e) {
  const c = <Elem, List<Color>>{
    Elem.metal: [Color(0xFFE9EEF5), Color(0xFF8C96AC), Color(0xFF3A4256)],
    Elem.wood: [Color(0xFF9ADF8A), Color(0xFF3E8A4A), Color(0xFF173A1E)],
    Elem.water: [Color(0xFFBDE6FA), Color(0xFF3FA7D6), Color(0xFF0E3A5A)],
    Elem.fire: [Color(0xFFFFD0A0), Color(0xFFF2643B), Color(0xFF5A140A)],
    Elem.earth: [Color(0xFFF0D8A8), Color(0xFFC9954C), Color(0xFF4A2E10)],
    Elem.none: [Color(0xFF5A4A3A), Color(0xFF2A1A10), Color(0xFF1A0804)],
  };
  return RadialGradient(center: const Alignment(-.24, -.4), radius: .95, colors: c[e]!, stops: const [0, .55, 1]);
}

const lockedFace = RadialGradient(center: Alignment(-.24, -.4), radius: .95, colors: [Color(0xFF5A4A3A), Color(0xFF2A1A10), K.rose3], stops: [0, .6, 1]);

/// The realm disc on the hero's nameplate: 筑 on jade at FE (F10), 金 on gold at GC (F11); earlier
/// realms derived (assumption).
Gradient realmDisc(int realm) {
  const c = <List<Color>>[
    [Color(0xFFC9B49A), Color(0xFF6A5040)],
    [Color(0xFF9AF6FF), Color(0xFF1A8E98)],
    [Color(0xFF7CC4EA), Color(0xFF1A4E8A)],
    [Color(0xFF3FC79A), Color(0xFF1C6A50)],
    [Color(0xFFF0B040), Color(0xFF8A4A10)],
  ];
  return RadialGradient(center: const Alignment(-.3, -.4), radius: .9, colors: c[realm.clamp(0, 4)]);
}

class BattleVm {
  final GameController g;
  final L10n t;
  final M1Fixture? fx;
  /// Kills since the Battle view first opened (BattleGame.sessionKills).
  final int liveKills;
  BattleVm(this.g, this.t, {this.liveKills = 0}) : fx = M1Fixture.of(g);

  GameState get s => g.state;
  Sim get sim => g.sim;
  MapDef get map => sim.curMap;
  int get mapIdx => s.mapIdx;
  DungeonRun? get run => sim.dungeonRun;
  bool get inDungeon => run != null;

  // ------------------------------------------------------------------ map pill
  String get placeName => inDungeon ? dungeonById(run!.id).name : map.name;
  String get elemIcon => Art.ui('kit/rarity/el_${(inDungeon ? dungeonById(run!.id).elements.first : map.element).name}');
  /// The zone numeral next to the map name (boss fights stay on 三, as on the live-sim board).
  String get zoneGlyph => inDungeon ? '' : map.zones[math.min(s.zone, 2)].glyph;

  // ------------------------------------------------------------------ zone progress rail
  /// Station centres on the 318 px rail box (F11: discs at 34 / 117 / 200 / 283, 28 px wide).
  static const stationX = <double>[34, 117, 200, 283];
  static const railLeft = 34.0, railWidth = 276.0;
  static double _pos(int i) => (stationX[i] + 14 - railLeft) / railWidth;

  /// DERIVED: the first uncleared zone of the current map, 3 when all three are cleared.
  int get frontier {
    final w = sim.winsOn(mapIdx);
    for (var z = 0; z < 3; z++) {
      if (w[z] < winsToClear) return z;
    }
    return 3;
  }

  bool get bossBeaten => sim.bossClearedOn(mapIdx);

  List<StationState> get stations => [
        for (var z = 0; z < 3; z++) sim.zoneCleared(mapIdx, z) ? StationState.done : z == frontier ? StationState.now : StationState.todo,
      ];

  BossDisc get bossDisc => bossBeaten ? BossDisc.beat : sim.bossUnlocked ? BossDisc.ready : BossDisc.lock;

  /// 0..1 along the rail: the current zone's disc plus its share of 20 wins towards the next disc.
  double get railFill {
    if (inDungeon) {
      final r = run!;
      return (r.cleared / (dungeonWaves + 1)).clamp(0.0, 1.0);
    }
    final f = frontier;
    if (f >= 3) return bossBeaten ? 1 : _pos(3);
    final w = sim.winsOn(mapIdx)[f];
    return _pos(f) + (_pos(f + 1) - _pos(f)) * w / winsToClear;
  }

  String get plaque {
    if (inDungeon) {
      final r = run!;
      return r.wave > dungeonWaves ? t.bvWaveBoss : t.bvWaveOf('${r.wave}', '$dungeonWaves');
    }
    final f = frontier;
    if (f >= 3) return bossBeaten ? t.bvMapCleared(map.name) : t.bvBossAwaits;
    return '${map.zones[f].name} · ${sim.winsOn(mapIdx)[f]}/$winsToClear';
  }

  String get railLabel {
    if (inDungeon) return plaque;
    final f = frontier;
    final zone = f >= 3 ? plaque : t.bvRailZone('${f + 1}', map.zones[f].name, '${sim.winsOn(mapIdx)[f]}', '$winsToClear');
    final cleared = [for (var z = 0; z < 3; z++) if (sim.zoneCleared(mapIdx, z)) '${z + 1}'];
    return [zone, if (cleared.isNotEmpty && f < 3) t.bvRailCleared(cleared.join(', ')), switch (bossDisc) {
      BossDisc.lock => t.bvBossLocked,
      BossDisc.ready => t.bvBossOpen,
      BossDisc.beat => t.bvBossBeaten,
    }].join('; ');
  }

  /// Boss disc crop of the portrait (F11: hawk 90 x 137 at -7, -41 in the 32 px disc).
  Rect bossCrop(double size) => portraitCrop(MonsterArt.sprite(monsters[map.boss]!), size);

  String get bossSprite => MonsterArt.path(monsters[map.boss]!);
  String get bossName => monsters[map.boss]!.name;

  // ------------------------------------------------------------------ fighters
  String get heroName => s.name;
  String get realmGlyph => realms[s.realm].hanzi.substring(0, 1);
  double get hp => math.max(0, s.hp);
  double get hpMax => sim.hpMaxEff;
  double get hpFrac => hpMax <= 0 ? 0 : (hp / hpMax).clamp(0.0, 1.0);
  double get qiFrac => s.qiMax <= 0 ? 0 : (s.qi / s.qiMax).clamp(0.0, 1.0);
  double get retreatPct => s.retreatPct;
  bool get retreating => s.activity != Activity.battle;

  List<StatusVm> get heroStatus {
    final p = sim.cr.pst;
    bool on(String k) => (p[k] ?? 0) > 0;
    return [
      if (on('slow')) StatusVm(Art.ui('kit/status/st_slow'), t.bvStSlow),
      if (on('stun')) StatusVm(Art.ui('kit/status/st_stun'), t.bvStStun),
      if (on('freeze')) StatusVm(Art.ui('kit/status/st_freeze'), t.bvStFreeze),
      if (on('armorBreak')) StatusVm(Art.ui('kit/status/st_armorbreak'), t.bvStArmorBreak),
      if (sim.poison.isNotEmpty) StatusVm(Art.ui('kit/status/st_poison'), t.bvStPoison, sim.poison.length),
      if (sim.cr.burn.isNotEmpty) StatusVm(Art.ui('kit/status/st_burn'), t.bvStBurn, sim.cr.burn.length),
      if (sim.cr.bleed.isNotEmpty) StatusVm(Art.ui('kit/status/st_bleed'), t.bvStBleed, sim.cr.bleed.length),
      if (sim.cr.shield > 0) StatusVm(Art.ui('kit/status/st_shield'), t.bvStShield),
      if (on('defBuff')) StatusVm(Art.ui('kit/status/st_shield'), t.bvStGuard),
    ];
  }

  Enemy? get enemy => retreating ? null : sim.enemy;

  List<StatusVm> enemyStatus(Enemy e) {
    bool on(String k) => (e.st[k] ?? 0) > 0;
    return [
      if (on('root')) StatusVm(Art.ui('kit/status/st_root'), t.bvStRoot),
      if (on('freeze')) StatusVm(Art.ui('kit/status/st_freeze'), t.bvStFreeze),
      if (on('stun')) StatusVm(Art.ui('kit/status/st_stun'), t.bvStStun),
      if (on('burn')) StatusVm(Art.ui('kit/status/st_burn'), t.bvStBurn, (e.v['burnN'] ?? 0).round()),
      if (on('pmist')) StatusVm(Art.ui('kit/status/st_poison'), t.bvStPoison),
      if (e.boss && sim.enraged) StatusVm(Art.ui('kit/status/st_enrage'), t.bvStEnrage),
      if (e.shield > 0) StatusVm(Art.ui('kit/status/st_shield'), t.bvStShield),
    ];
  }

  // ------------------------------------------------------------------ readouts (A11)
  CombatEstimate? get _est => inDungeon ? null : sim.currentEstimate;

  String get kpm => fx?.kpm ?? (_est?.killsPerMin ?? 0).toStringAsFixed(1);
  String get sph => fx?.sph ?? fmtNum(_est?.stonesPerHour ?? 0);
  String get dph => fx?.dph ?? (_est?.dropsPerHour ?? 0).round().toString();
  String get retreatEta {
    if (fx?.retreat != null) return fx!.retreat!;
    if (inDungeon) {
      final left = math.max(0.0, dungeonTimeLimit - run!.time);
      return '${left ~/ 60}:${(left % 60).floor().toString().padLeft(2, '0')}';
    }
    if (retreating) return '—';
    return etaText(t, sim.retreatEta);
  }

  static String etaText(L10n t, double seconds) {
    if (seconds.isInfinite || seconds.isNaN) return '—';
    final m = seconds / 60;
    if (m < 1) return '<${t.tuM('1')}';
    if (m >= 90) return '~${t.tuH('${(m / 60).round()}')}';
    return '~${t.tuM('${m.round()}')}';
  }

  // ------------------------------------------------------------------ combat arts
  List<SkillVm> get skills {
    final out = <SkillVm>[];
    final open = sim.openArtSlots;
    for (var i = 0; i < 3; i++) {
      if (i >= open) {
        final r = artSlotRealm[i];
        final lab = t.realmShort(realmAbbr(r), '1');
        out.add(SkillVm(name: lab, label: t.bvArtSlotLocked('${i + 1}', r < realms.length ? realms[r].name : realmBeyondName(r)),
            face: lockedFace, locked: true, color: K.dim));
        continue;
      }
      final id = s.artSlots.length > i ? s.artSlots[i] : null;
      final a = id == null ? null : arts[id];
      if (a == null) {
        out.add(SkillVm(name: t.bvArtEmpty, label: t.bvArtEmptyLabel('${i + 1}'), face: lockedFace, color: K.dim));
        continue;
      }
      final cd = s.artCd[a.id] ?? 0;
      final full = sim.artCooldown(a);
      final cost = sim.artCost(a);
      final noQi = s.qi < cost * s.qiMax || (s.qiMax > 0 && (s.qi - cost * s.qiMax) / s.qiMax < s.qiFloor - 1e-9);
      final off = i < s.artModes.length && s.artModes[i] == artModeOff;
      final veil = cd > 0 ? (cd / full).clamp(0.0, 1.0) : (noQi || off) ? 1.0 : 0.0;
      final ready = cd <= 0 && !noQi && !off;
      final costTxt = fmtNum(cost * s.qiMax); // absolute Qi: art costs are small fractions of Max Qi
      out.add(SkillVm(
        name: a.name,
        icon: Art.ui(a.icon),
        face: artFace(a.element),
        cost: costTxt,
        veil: veil,
        secs: cd > 0 ? '${cd.ceil()}' : null,
        ready: ready,
        color: ready ? K.white : const Color(0xFFC9D2E4),
        label: cd > 0 ? t.bvArtCooling(a.name, '${cd.ceil()}', costTxt) : noQi ? t.bvArtNoQi(a.name, costTxt) : t.bvArtReady(a.name, costTxt),
      ));
    }
    return out;
  }

  static String realmBeyondName(int r) => r < realms.length ? realms[r].name : realmBeyond.name;

  // ------------------------------------------------------------------ boss button
  BossBtn get bossBtn {
    if (!sim.bossUnlocked) return BossBtn.locked;
    if (s.zone == 3) return BossBtn.fighting;
    if (s.bossCleared && s.bossRespawn > 0) return BossBtn.cooling;
    if (sim.cr.bossCd > 0) return BossBtn.cooling;
    return BossBtn.ready;
  }

  String get bossCountdown {
    final secs = math.max(s.bossCleared ? s.bossRespawn : 0.0, sim.cr.bossCd).ceil();
    return '${secs ~/ 60}:${(secs % 60).toString().padLeft(2, '0')}';
  }

  String get bossLabel => switch (bossBtn) {
        BossBtn.locked => t.bvBossBtnLocked(bossName),
        BossBtn.ready => t.bvBossBtnReady(bossName),
        BossBtn.fighting => t.bvBossBtnFighting(bossName),
        BossBtn.cooling => t.bvBossBtnCooling(bossName, bossCountdown),
      };

  // ------------------------------------------------------------------ loot feed
  /// Currency counts read as whole numbers below 1K ("×1", not "×1.9"; a kill's stones are fractional early on).
  static double _whole(double n) => n >= 1000 ? n : (n < 1 ? 1 : n.floorToDouble());

  /// The session's loot, newest first: items (rarity frames) and the currencies the fights paid (Spirit
  /// Stones, first-clear Jade, event Lanterns) as icon slots with "×N" (icons, not words: user 2026-11-29).
  List<LootVm> get loot => [
        for (final l in g.recentLoot)
          if (l['cur'] != null)
            LootVm(switch (l['cur']) { 'jade' => 'hub/cur_jade', 'lanterns' => 'screens/cur_lantern', _ => 'hub/cur_stone' }, SlotRarity.mortal,
                '×${fmtGain(_whole((l['n'] as num).toDouble()))}',
                switch (l['cur']) { 'jade' => t.evJade, 'lanterns' => t.evLanterns, _ => t.evStones }, l['fresh'] as int, currency: true)
          else if (items[l['id']] != null)
            LootVm(items[l['id']]!.icon, SlotRarity.values[(l['r'] as int).clamp(0, 4)], '×${fmtGain((l['n'] as num).toDouble())}',
                items[l['id']]!.name, l['fresh'] as int),
      ];

  int get sessionKills => fx?.kills != null ? int.parse(fx!.kills!) : liveKills;

  String get killsText => inDungeon ? t.bvKillsDungeon('$sessionKills') : t.bvKills('$sessionKills', '${math.min(s.zone, 2) + 1}');

  // ------------------------------------------------------------------ tiles
  /// "Peak Z2": the map's last word and the zone (DERIVED; PlayVm still reads map 1).
  String get battleChip {
    final short = map.name.split(' ').last;
    return s.zone >= 3 ? t.bossChip(short) : t.zoneChip(short, '${s.zone + 1}');
  }

  // ------------------------------------------------------------------ combat settings (F11)
  String get healPillCount => '${sim.count('healing_pill') + sim.count('greater_healing_pill')}';
  bool get petsUnlocked => sim.petsUnlocked; // NS 1 (sim/pets.dart)
  String get settingsMapName => map.name;

  /// "Retreat in ~14 min · 7.2 kills/min at these settings"
  String get settingsEstimate {
    final e = sim.combatEstimate(mapIdx, math.min(s.zone, 2));
    final eta = fx?.retreat ?? etaText(t, e.retreatSeconds);
    return t.bvSettingsEstimate(fx?.retreat != null ? eta.replaceAll('m', ' min') : eta, fx?.kpm ?? e.killsPerMin.toStringAsFixed(1));
  }
}
