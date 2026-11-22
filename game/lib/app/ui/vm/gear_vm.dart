// View model of the Character screens (F30 Equipment, F31 Overview, F32 Item compare, F33 Techniques,
// F34 Bag) and the Sword Pavilion (F53): item presentation (names, rarity colours, stat icons, roll
// positions in their ranges), deltas against the equipped piece, the verdict line, and the
// multiplier breakdowns of the Overview. Everything is read from the core; values with no core
// system yet come from the board fixture (gear_fixture.dart) or are marked STUB(core).

import 'dart:math' as math;
import 'package:flutter/painting.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import 'gear_fixture.dart';

/// Whole numbers with thousands separators ("38,420", "1,240").
String fmtInt(double v) {
  final n = v.round().abs().toString();
  final b = StringBuffer(v.round() < 0 ? '−' : '');
  for (var i = 0; i < n.length; i++) {
    if (i > 0 && (n.length - i) % 3 == 0) b.write(',');
    b.write(n[i]);
  }
  return b.toString();
}

/// Board number style for prices and pools: full digits under 100K ("14,700" -> boards write "14.7K"
/// from 10K), so prices use [fmtNum] and readouts use this.
String fmtCount(double v) => v.abs() < 1e6 ? fmtInt(v) : fmtNum(v);

/// A percentage with at most one decimal ("14.5%", "6.0%" when [fixed]).
String fmtPct(double f, {bool fixed = false, bool sign = false}) {
  final p = f * 100;
  final s = fixed || (p - p.roundToDouble()).abs() >= 0.05 ? p.toStringAsFixed(1) : p.round().toString();
  return '${sign && p >= 0 ? '+' : ''}$s%';
}

enum ChipTone { plain, jade, red, violet, gold }

class SourceChip {
  final String text;
  final ChipTone tone;
  const SourceChip(this.text, [this.tone = ChipTone.plain]);
}

class MultRow {
  final String icon, label, total;
  final Color color;
  final List<SourceChip> sources;
  const MultRow(this.icon, this.label, this.total, this.color, this.sources);
}

class GearVm {
  final GameController g;
  final L10n t;
  final GearFixture? fx;
  GearVm(this.g, this.t) : fx = GearFixture.of(g);

  GameState get s => g.state;
  Sim get sim => g.sim;

  // ------------------------------------------------------------------ items
  static SlotRarity slotRarity(Rarity r) => SlotRarity.values[r.index];

  /// Rarity text colours as drawn on the boards (Earth Ring #8FC2FF, Spirit Pendant #9AFFD8, Heaven #C9A7FF).
  static Color rarityColor(Rarity r) => const [Color(0xFFDCE2EE), K.jadeBar1, Color(0xFF8FC2FF), Color(0xFFC9A7FF), K.gold2][r.index];

  /// The F53 `.rar` pill gradients (Mortal grey, Spirit jade, Earth blue).
  static List<Color> rarityPill(Rarity r) => const [
        [Color(0xFFCFD6E4), Color(0xFF7E8698)],
        [K.jade2, K.jade3],
        [Color(0xFF3B7FE0), Color(0xFF1A2A6E)],
        [Color(0xFFB08AF0), Color(0xFF4A2A8E)],
        [K.gold2, K.gold4],
      ][r.index];

  String rarityName(Rarity r) => rarityNames[r.index];
  String name(Item it) => sim.displayName(it);
  String slotName(ItemKind k) => gearKindNames[k] ?? '';
  bool equipped(Item it) => sim.isEquipped(it.uid);

  /// Sort key of the gear grid: equipped first (in slot order), then the chosen order.
  List<Item> sortedGear(String sort) {
    final gear = s.bag.where((i) => i.isGear).toList();
    final eq = [for (final k in gearSlots) ?sim.equippedItem(k)];
    final rest = gear.where((i) => !equipped(i)).toList();
    switch (sort) {
      case 'rarity':
        rest.sort((a, b) => b.rarity.index != a.rarity.index ? b.rarity.index - a.rarity.index : b.def.tier != a.def.tier ? b.def.tier - a.def.tier : b.uid - a.uid);
      case 'slot':
        rest.sort((a, b) => a.def.kind.index != b.def.kind.index ? gearSlots.indexOf(a.def.kind) - gearSlots.indexOf(b.def.kind) : b.rarity.index - a.rarity.index);
      default:
        rest.sort((a, b) => b.uid - a.uid);
    }
    return [...eq, ...rest];
  }

  // ------------------------------------------------------------------ stats
  static String statIcon(String key) {
    final k = key.split('.').first;
    if (key.startsWith('elemPct.')) return Art.ui('kit/rarity/el_${key.split('.')[1]}');
    return Art.ui(switch (k) {
      'qiMult' || 'maxQiPct' || 'artCostPct' => 'kit/rarity/stat_qi',
      'temperMult' || 'temperPct' => 'kit/rarity/stat_tempering',
      'hp' || 'hpPct' => 'kit/rarity/stat_hp',
      'def' || 'defPct' => 'kit/rarity/stat_def',
      'spd' => 'kit/rarity/stat_spd',
      'crit' || 'critPct' => 'kit/rarity/stat_crit',
      'critDmg' || 'critDmgPct' => 'kit/rarity/stat_critdmg',
      'dodge' || 'dodgePct' => 'kit/rarity/stat_dodge',
      'stonesMult' => 'kit/rarity/stat_stones',
      'btChance' => 'kit/rarity/stat_breakthrough',
      'healPct' => 'kit/status/st_regen',
      'injuryPct' => 'kit/status/st_injury',
      'lifeMult' || 'dropRarity' => 'kit/rarity/stat_luck',
      _ => 'kit/rarity/stat_atk',
    });
  }

  /// Value colour of a stat line (F32: Tempering violet, Max HP red, others cream).
  static Color statColor(String key) => switch (key.split('.').first) {
        'temperMult' || 'temperPct' => K.vio1,
        'hp' || 'hpPct' || 'healPct' => K.hp1,
        'qiMult' || 'maxQiPct' => K.qiText,
        'dmg' || 'dmgMult' || 'atk' || 'atkPct' => K.hpText,
        _ => K.cream,
      };

  static RollTone rollTone(String key) => switch (key.split('.').first) {
        'temperMult' || 'temperPct' => RollTone.violet,
        'hp' || 'hpPct' || 'healPct' => RollTone.jade,
        'qiMult' || 'maxQiPct' => RollTone.cyan,
        _ => RollTone.gold,
      };

  static AccStat? _acc(Item it, String key) {
    final pool = accessoryPools[it.def.kind];
    if (pool == null) return null;
    for (final a in pool) {
      if (a.id == key) return a;
    }
    return null;
  }

  /// Rolled-stat label ("× Tempering rate", "+ Max HP", "+ATK").
  String statName(Item it, String key) {
    final a = _acc(it, key);
    if (a != null) return '${a.kind == StatKind.mult ? '×' : reducingStats.contains(key) ? '−' : '+'} ${a.label}';
    return statLabel(key);
  }

  /// Comparison label ("× Tempering", "+ Max HP").
  String compareName(Item it, String key) => statName(it, key).replaceFirst(RegExp(r' rate$'), '');

  /// The range a stat rolls in for this item's slot, tier and rarity (null for fixed stats).
  ({double lo, double hi})? range(Item it, String key) {
    final d = it.def, r = it.rarity.index, tier = math.max(1, d.tier);
    final a = _acc(it, key);
    if (a != null) {
      final rg = accessoryRanges[a.kind]![r];
      return a.kind == StatKind.mult
          ? (lo: rg[0] + accMultTierShift * (tier - 1), hi: rg[1] + accMultTierShift * (tier - 1))
          : (lo: rg[0] * (1 + accPctTierShift * (tier - 1)), hi: rg[1] * (1 + accPctTierShift * (tier - 1)));
    }
    if (it.affixes.containsKey(key)) {
      final af = affixById(key), rg = af.range(tier), floor = affixRollFloor[r];
      return (lo: rg[0] + (rg[1] - rg[0]) * floor, hi: rg[1]);
    }
    final scale = math.pow(tierStatGrowth, tier - 1) * (1 + itemLevelStep * (it.ilvl - 1));
    final spdScale = bootSpdTierScale(tier) * (1 + itemLevelStep * (it.ilvl - 1));
    final mr = mainRoll[r];
    return switch (key) {
      'dmg' => (lo: swordDamage[r][0] + swordTierBonus * (tier - 1), hi: swordDamage[r][1] + swordTierBonus * (tier - 1)),
      'hp' when d.kind == ItemKind.robe => (lo: robeBaseHp * scale * mr[0], hi: robeBaseHp * scale * mr[1]),
      'atk' when d.kind == ItemKind.bracers => (lo: bracerBaseAtk * scale * mr[0], hi: bracerBaseAtk * scale * mr[1]),
      'spd' when d.kind == ItemKind.boots => (lo: bootBaseSpd * spdScale * mr[0], hi: bootBaseSpd * spdScale * mr[1]),
      _ => null,
    };
  }

  /// 0..1: where the rolled value landed in its range.
  double? rollPos(Item it, String key) {
    final rg = range(it, key);
    final v = it.stats[key] ?? it.affixes[key];
    if (rg == null || v == null || rg.hi <= rg.lo) return null;
    return ((v - rg.lo) / (rg.hi - rg.lo)).clamp(0.0, 1.0);
  }

  /// The stats an item rolled (main rolls, accessory stats, affixes), in display order.
  List<String> rolledKeys(Item it) => [
        for (final k in it.stats.keys) if (range(it, k) != null) k,
        for (final k in it.affixes.keys) k,
      ];

  String fmtV(String key, double v) => fmtStat(key, v);

  String fmtRange(String key, ({double lo, double hi}) r) => '${fmtStat(key, r.lo)} – ${fmtStat(key, r.hi)}';

  /// Signed change ("−0.02", "+9%", "+186").
  String fmtDelta(String key, double d) {
    final sign = d < 0 ? '−' : '+';
    if (isMultStat(key)) return '$sign${d.abs().toStringAsFixed(2)}';
    final v = fmtStat(key, d.abs());
    return '$sign${v.replaceFirst(RegExp(r'^[+−×-]'), '')}';
  }

  /// Accessory "2 of 3 stats": the most the rarity can roll (never below what it has).
  int accessoryMax(Item it) => math.max(it.stats.length, accessoryStatCount[it.rarity.index][1]);

  /// Armour stat line under a paper-doll slot ("+1,240 HP · +62 DEF").
  String armorLine(Item it) {
    final st = sim.effStats(it);
    String pct(double v) => fmtPct(v);
    return switch (it.def.kind) {
      ItemKind.robe => t.chArmorRobeLine(fmtNum(st['hp'] ?? 0), fmtNum(st['def'] ?? 0)),
      ItemKind.bracers => t.chArmorBracersLine(fmtNum(st['atk'] ?? 0), pct(st['crit'] ?? 0)),
      ItemKind.boots => t.chArmorBootsLine(fmtInt(st['spd'] ?? 0), pct(st['dodge'] ?? 0)),
      _ => '',
    };
  }

  /// Affix line of a sword card ("+ATK 6% · +Crit 3%").
  String affixLine(Item it) => [
        for (final e in it.affixes.entries) '${statLabel(e.key)} ${fmtStat(e.key, e.value).replaceFirst(RegExp(r'^[+−]'), '')}',
      ].join(' · ');

  String swordTraitOf(Item it) => it.def.swordType == null ? '' : swordTrait(it.def.swordType!, math.max(1, it.def.tier));
  String swordTypeName(Item it) => swordTypeNames[it.def.swordType] ?? '';
  double swordDmg(Item it) => sim.effStats(it)['dmg'] ?? 1;

  /// The two most telling changes vs the equipped piece for the bag card (best gain, worst loss).
  ({StatDelta? up, StatDelta? down}) topDeltas(Item it) {
    final ds = sim.compare(it);
    StatDelta? up, down;
    // a change of a stat both pieces have ranks before a stat that is only gained or lost (F34: "−0.02 Temp")
    // flat HP/DEF/ATK are in game units (x Balance.unit); SPD is not
    double flat(StatDelta d) => d.key == 'spd' ? d.delta / 10 : d.delta / (10 * Balance.unit);
    double score(StatDelta d) => (isMultStat(d.key) ? d.delta * 100 : isFlatStat(d.key) ? flat(d) : d.delta * 100) *
        (d.status == 'up' || d.status == 'down' ? 1000 : 1);
    for (final d in ds) {
      if (d.status == 'same') continue;
      final sc = score(d);
      if (sc > 0 && (up == null || sc > score(up))) up = d;
      if (sc < 0 && (down == null || sc < score(down))) down = d;
    }
    return (up: up, down: down);
  }

  /// Short stat names for the delta chips ("HP", "Temp").
  String shortName(String key) => t.chStatShort(key.split('.').first);

  // ------------------------------------------------------------------ verdict (F32)
  static final Map<String, List<(String, bool)>> _verdicts = {};

  /// "Body loadout: +1,314 Max HP, slower Tempering by 1.5%. Better for Battle, not for Train."
  /// As spans: (text, highlighted gain).
  List<(String, bool)> verdict(Item it) {
    final key = '${it.uid}|${it.defId}|${it.enh}|${s.equipped}|${s.realm}.${s.level}|${s.equippedMethod}|${s.activity}|${s.injuries.length}';
    final hit = _verdicts[key];
    if (hit != null) return hit;
    if (_verdicts.length > 64) _verdicts.clear();
    final d = sim.equipDelta(it);
    final parts = <(String, bool)>[];
    final hp = d['hp']!, qi = d['qi']!, temper = d['temper']!, power = d['power']!;
    final qiPct = sim.qiRateNow <= 0 ? 0.0 : qi / sim.qiRateNow;
    final tPct = sim.temperNow <= 0 ? 0.0 : temper / sim.temperNow;
    // thresholds in game units (Qi/HP/power are x Balance.unit since 2026-10-25)
    if (hp.abs() >= Balance.unit) parts.add((t.chVerdictHp('${hp >= 0 ? '+' : '−'}${fmtNum(hp.abs())}'), hp > 0));
    if (qiPct.abs() >= 0.001) parts.add((qiPct > 0 ? t.chVerdictQiUp(fmtPct(qiPct.abs())) : t.chVerdictQiDown(fmtPct(qiPct.abs())), qiPct > 0));
    if (tPct.abs() >= 0.001) {
      parts.add((tPct > 0 ? t.chVerdictTemperUp(fmtPct(tPct.abs())) : t.chVerdictTemperDown(fmtPct(tPct.abs())), tPct > 0));
    }
    if (parts.isEmpty && power.abs() >= Balance.unit) parts.add((t.chVerdictPower('${power >= 0 ? '+' : '−'}${fmtNum(power.abs())}'), power > 0));
    const half = 0.5 * Balance.unit;
    final better = <String>[if (power > half) t.chActBattle, if (temper > poolEpsFine) t.chActTrain, if (qi > poolEpsFine) t.chActMeditate];
    final worse = <String>[if (power < -half) t.chActBattle, if (temper < -poolEpsFine) t.chActTrain, if (qi < -poolEpsFine) t.chActMeditate];
    final tail = better.isEmpty && worse.isEmpty
        ? ''
        : better.isEmpty
            ? t.chVerdictWorseFor(worse.join(t.chListOr))
            : worse.isEmpty
                ? t.chVerdictBetterFor(better.join(t.chListAnd))
                : t.chVerdictMixed(better.join(t.chListAnd), worse.join(t.chListAnd));
    final out = <(String, bool)>[('${t.chVerdictLoadout(_priorityName(it))} ', false)];
    if (parts.isEmpty) {
      out.add((t.chVerdictSame, false));
    } else {
      for (var i = 0; i < parts.length; i++) {
        if (i > 0) out.add((', ', false));
        out.add(parts[i]);
      }
    }
    out.add(('.${tail.isEmpty ? '' : ' $tail'}', false));
    _verdicts[key] = out;
    return out;
  }

  /// The Prioritise group an item mostly feeds (Qi / Body / Damage / Stones), used as the verdict's
  /// loadout name (Loadouts are M2: the name follows the item's main stat).
  String _priorityName(Item it) {
    final keys = it.stats.keys;
    if (keys.contains('qiMult') || keys.contains('maxQiPct')) return t.chPrioQi;
    if (keys.contains('temperMult') || it.def.kind == ItemKind.robe || keys.contains('hpPct')) return t.chPrioBody;
    if (keys.contains('stonesMult')) return t.chPrioStones;
    return t.chPrioDamage;
  }

  // ------------------------------------------------------------------ overview (F31)
  String get power => fmtNum(sim.combatPower);
  int get schoolMatches {
    final e = sim.methodElement;
    var n = e == Elem.none ? 0 : 1;
    for (var i = 0; i < sim.openArtSlots; i++) {
      final id = s.artSlots[i];
      if (id != null && arts[id]!.element == e) n++;
    }
    return n;
  }

  int get schoolOf {
    var n = 1;
    for (var i = 0; i < sim.openArtSlots; i++) {
      if (s.artSlots[i] != null) n++;
    }
    return n;
  }

  String _gearSrc(ItemKind k) {
    final it = sim.equippedItem(k);
    return it == null ? slotName(k) : (k == ItemKind.sword ? name(it) : slotName(k));
  }

  List<MultRow> get multipliers {
    final rows = <MultRow>[];
    // Qi rate
    final g0 = sim.activeGround('meditate');
    final qiBase = qiRate(s.realm, s.level);
    final qi = <SourceChip>[
      SourceChip('${g0.name} ${fmtMult(sim.groundEffMult(g0))}', ChipTone.jade),
      if (sim.methodDef.qiBonus > 0) SourceChip(t.chSrcMethod(fmtPct(sim.methodDef.qiBonus))),
      if ((sim.gearTotals.qiMult - 1).abs() > 1e-9) SourceChip('${_gearSrc(ItemKind.talisman)} ${fmtMult(sim.gearTotals.qiMult)}'),
      if (sim.schoolActive) SourceChip(t.chSrcSchool(fmtPct(schoolBonus)), ChipTone.jade),
      if (fx?.title != null) SourceChip(t.chSrcTitle('1%'))
      else if ((sim.equippedTitle?.fx['qi'] ?? 0) > 0) SourceChip(t.chSrcTitle(fmtPct(sim.equippedTitle!.fx['qi']!))), // sim/honours.dart
      if (sim.stacks(InjuryType.qiDeviation) > 0) SourceChip(t.chSrcInjury(fmtMult(math.pow(0.8, sim.stacks(InjuryType.qiDeviation)).toDouble())), ChipTone.red),
      SourceChip(t.chSrcRebirth(fmtMult(s.rebirthQiMult)), ChipTone.violet), // 1 + the Qi gains of past lives (sim/rebirth.dart)
    ];
    rows.add(MultRow('kit/rarity/stat_qi', t.chMultQi, fmtMult(qiBase <= 0 ? 1 : sim.qiRateNow / qiBase), K.qiText, qi));
    // Tempering
    final g1 = sim.activeGround('train');
    final tBase = sim.bodyUnlocked ? temperRate(s.bodyStage, s.bodyLayer) : mortalTemper;
    final ex = sim.exerciseDef;
    final bath = sim.activeBath;
    final ring = sim.equippedItem(ItemKind.ring);
    final ringT = ring == null ? 1.0 : (sim.effStats(ring)['temperMult'] ?? 1.0);
    final otherT = sim.gearTemperMult / ringT;
    final tm = <SourceChip>[
      SourceChip('${g1.name} ${fmtMult(sim.groundEffMult(g1))}', ChipTone.jade),
      if ((ex.rate - 1).abs() > 1e-9) SourceChip('${ex.name} ${fmtMult(ex.rate)}'),
      if (bath != null && s.activity == Activity.train) SourceChip('${bath.name} ${fmtMult(bath.temperMult)}', ChipTone.jade),
      if ((ringT - 1).abs() > 1e-9) SourceChip('${slotName(ItemKind.ring)} ${fmtMult(ringT)}'),
      if ((otherT - 1).abs() > 1e-6) SourceChip('${slotName(ItemKind.robe)} ${fmtMult(otherT)}'),
      if (sim.stacks(InjuryType.internalInjury) > 0)
        SourceChip(t.chSrcInjury(fmtMult(math.pow(0.8, sim.stacks(InjuryType.internalInjury)).toDouble())), ChipTone.red),
      SourceChip(t.chSrcRebirth(fmtMult(s.rebirthBodyMult)), ChipTone.violet), // 1 + the body gains of past lives
    ];
    rows.add(MultRow('kit/rarity/stat_tempering', t.chMultTemper, fmtMult(tBase <= 0 ? 1 : sim.temperNow / tBase), K.vio1, tm));
    // Damage
    final sw = sim.equippedItem(ItemKind.sword);
    final dm = <SourceChip>[
      if (sw != null) SourceChip('${name(sw)} ${fmtMult(sim.gearSwordMult())}'),
      if ((sim.gearTotals.dmgMult - 1).abs() > 1e-9) SourceChip('${slotName(ItemKind.pendant)} ${fmtMult(sim.gearTotals.dmgMult)}'),
      if (sim.methodElement != Elem.none)
        sim.schoolActive
            ? SourceChip(t.chSrcSchool(fmtPct(schoolBonus)), ChipTone.jade)
            : SourceChip(t.chSrcSchoolPartial('$schoolMatches', '$schoolOf', elemNames[sim.methodElement]!), ChipTone.red),
    ];
    final dmg = sim.damageMult * (sim.schoolActive ? 1 + schoolBonus : 1);
    rows.add(MultRow('kit/rarity/stat_atk', t.chMultDamage, fmtMult(dmg), K.hp1, dm.isEmpty ? [SourceChip(t.chSrcNone)] : dm));
    // Spirit Stones
    final st = sim.gearStonesMult;
    rows.add(MultRow('kit/rarity/stat_stones', t.chMultStones, fmtMult(st), K.goldEdge,
        [(st - 1).abs() > 1e-9 ? SourceChip('${slotName(ItemKind.pendant)} ${fmtMult(st)}') : SourceChip(t.chSrcNoPendantStones)]));
    // Life skills
    final lf = sim.gearLifeMult;
    rows.add(MultRow('kit/rarity/stat_luck', t.chMultLife, fmtMult(lf), K.cream,
        [(lf - 1).abs() > 1e-9 ? SourceChip('${slotName(ItemKind.pendant)} ${fmtMult(lf)}') : SourceChip(t.chSrcNoPendantLife)]));
    return rows;
  }
}
