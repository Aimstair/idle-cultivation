// Qi breakthroughs (content/01-Realms "Breaking through", 02-Systems §2, VESSEL-V2, boards F03-F08):
// level costs paid from current Qi (chained), gate pills with quality, the success roll with Insight
// pity and up to 2 chance pills, the tribulation hand-off (from FE -> GC on), the NS -> SF gate's extra
// Soul Lotus x3 and the v1.0 ceiling at VB 9.
part of '../sim.dart';

/// One line of the F03 chance breakdown ("Base chance 55%", "Nascent Pill · High +10%", ...).
class ChancePart {
  /// base | gatePill | chancePill | insight | body | affix | perk | honour | ad
  final String kind;
  final String label;
  final double value;
  const ChancePart(this.kind, this.label, this.value);
}

extension SimBreakthrough on Sim {
  /// Vessel v2: ready whenever current Qi covers the cost (a full pool is not required).
  BtStatus get qiStatus {
    if (s.tribPending != null) return BtStatus.tribulation;
    if (s.level >= 9) {
      if (s.realm + 1 >= realms.length) return BtStatus.nextMilestone;
      final pill = realms[s.realm + 1].gatePill;
      if (pill != null && count(pill) == 0) return BtStatus.needPill;
      if (gateItemsMissing.isNotEmpty) return BtStatus.needPill;
    }
    return s.qi >= qiCost - poolEps ? BtStatus.ready : BtStatus.short;
  }

  /// Why the Qi plaque is blocked at the v1.0 ceiling (VB 9 -> MA), else null.
  String? get qiBlockedReason => s.level >= 9 && s.realm + 1 >= realms.length ? beyondCeilingText : null;

  /// Cost paid from current Qi: 0.8 x cap(R,L) for levels 1->8, cap(R,9) at the gate.
  double get qiCost => s.level >= 9 ? qiCap(s.realm, 9) : levelSpend * qiCap(s.realm, s.level);

  /// The realm a level-9 breakthrough leads into (null below level 9 or at the ceiling).
  RealmDef? get nextRealm => s.level >= 9 && s.realm + 1 < realms.length ? realms[s.realm + 1] : null;

  /// The realm shown on the gate, including the sealed one past the ceiling (F03 at VB 9).
  RealmDef? get gateRealm => s.level < 9 ? null : (nextRealm ?? (s.realm == realmCeiling ? realmBeyond : null));

  /// The raw items the next gate needs on top of its pill (NS -> SF: Soul Lotus x3): {item: needed}.
  Map<String, int> get gateItems => nextRealm?.gateItems ?? const {};

  /// The gate's raw items still missing: {item: how many more}.
  Map<String, int> get gateItemsMissing {
    final out = <String, int>{};
    gateItems.forEach((k, v) {
      final have = count(k);
      if (have < v) out[k] = v - have;
    });
    return out;
  }

  /// Best gate pill grade owned (0 Low ... 3 Perfect), or -1 when none is owned.
  int get gatePillGrade {
    final pill = nextRealm?.gatePill;
    if (pill == null) return -1;
    var best = -1;
    for (final it in s.bag) {
      if (it.defId == pill && it.count > 0) best = math.max(best, _grade(it));
    }
    return best;
  }

  int _grade(Item it) => (it.stats['grade'] ?? 0).round().clamp(0, 3);

  /// The chance pills that will be used on the next roll: the filled slots whose pill is owned
  /// (the same pill in both slots needs two of it).
  List<String> get chancePillsInUse {
    final used = <String>[];
    for (final id in s.chancePills.take(maxChancePills)) {
      if (id == null || !chancePillBonus.containsKey(id)) continue;
      final need = used.where((u) => u == id).length + 1;
      if (count(id) >= need) used.add(id);
    }
    return used;
  }

  /// Puts a chance pill in slot 0 or 1 (null empties it). Only pills of chancePillBonus fit.
  bool setChancePill(int slot, String? id) {
    if (slot < 0 || slot >= maxChancePills) return false;
    if (id != null && !chancePillBonus.containsKey(id)) return false;
    while (s.chancePills.length < maxChancePills) {
      s.chancePills.add(null);
    }
    s.chancePills[slot] = id;
    return true;
  }

  /// Accessory affix "+Breakthrough chance" (stat key 'btChance' on any equipped item).
  double get btChanceAffix {
    var a = 0.0;
    for (final uid in s.equipped.values) {
      for (final it in s.bag) {
        if (it.uid == uid) a += it.stats['btChance'] ?? 0;
      }
    }
    return a;
  }

  /// Completed body stages (Copper Skin is completed once you are in Iron Bone).
  int get completedBodyStages => math.max(0, s.bodyStage);

  /// The F03 breakdown of the success roll; empty when the gate has no roll (levels, tutorial gates).
  List<ChancePart> gateChanceBreakdown({bool ad = false}) {
    final next = nextRealm;
    if (next == null || next.gateChance == null) return const [];
    final parts = <ChancePart>[ChancePart('base', ct('chance.base', 'Base chance'), next.gateChance!)];
    final g = gatePillGrade;
    if (g > 0) parts.add(ChancePart('gatePill', '${items[next.gatePill]!.name} · ${pillGradeNames[g]}', pillGradeBonus[g]));
    for (final id in chancePillsInUse) {
      parts.add(ChancePart('chancePill', items[id]?.name ?? id, chancePillBonus[id]!));
    }
    if (s.insight > 0) parts.add(ChancePart('insight', ct('chance.insight', 'Insight ×{n}', {'n': s.insight}), insightBonus * s.insight));
    final stages = completedBodyStages;
    if (stages > 0) parts.add(ChancePart('body', ct('chance.body', 'Body · {stage}', {'stage': bodyStages[stages - 1].name}), bodyStageBtBonus * stages));
    final affix = btChanceAffix;
    if (affix > 0) parts.add(ChancePart('affix', ct('chance.affix', 'Accessory affix'), affix));
    if (perkBtChance > 0) parts.add(ChancePart('perk', perkById('dao_heart').name, perkBtChance)); // Karma perk (sim/karma.dart)
    // Stubborn Heart +2%, Heaven-Defying +1% (achievements, sim/honours.dart), each under its own name
    honourParts('btChance').forEach((name, v) => parts.add(ChancePart('honour', name, v)));
    if (ad) parts.add(ChancePart('ad', ct('chance.ad', 'Watch an ad'), adBtBonus));
    return parts;
  }

  /// Success chance of the next gate roll (null = no roll), without the ad bonus.
  double? get gateChance => gateChanceWith();

  double? gateChanceWith({bool ad = false}) {
    final parts = gateChanceBreakdown(ad: ad);
    if (parts.isEmpty) return null;
    return math.min(btChanceCap, parts.fold<double>(0, (a, p) => a + p.value));
  }

  /// Attempts the next Qi breakthrough. Returns
  ///   'level'       a level 1->8 breakthrough (cost spent, level + 1)
  ///   'realm'       a gate without tribulation: the new realm is entered
  ///   'tribulation' the roll succeeded and a tribulation follows (F21): realm pending
  ///   'failPool'    current < cost: Qi drained to 0, +1 Qi Deviation, pills kept (F07)
  ///   'failRoll'    the roll failed: half the cost lost, +1 Insight, chance pills spent, gate pill kept (F08)
  ///   'blocked'     no gate pill (or the gate's raw items), the v1.0 ceiling, or a tribulation already pending
  /// [ad]: the rewarded-ad +10% for this attempt. [auto]: made by Auto-Breakthrough (levels only).
  String attemptQi({bool ad = false, bool auto = false}) {
    final st = qiStatus;
    if (st == BtStatus.needPill || st == BtStatus.nextMilestone || st == BtStatus.tribulation) return 'blocked';
    final cost = qiCost;
    if (st == BtStatus.short) {
      final had = s.qi;
      s.qi = 0;
      s.injuries.add(Injury(InjuryType.qiDeviation, injuryLength(injuryStackSeconds)));
      emit('btFail', {'kind': 'pool', 'had': had, 'need': cost, 'stacks': stacks(InjuryType.qiDeviation)});
      notice('injury', ct('n.qiDeviation', 'Qi Deviation'), {'detail': ct('n.qiDeviationQi', 'Qi Deviation · not enough Qi')});
      return 'failPool';
    }
    final r0 = s.realm, l0 = s.level;
    if (s.level < 9) {
      s.qi -= cost;
      s.level++;
      _rescaleQiPool(r0, l0); // the Meridian Opening ramp (content/realms.dart)
      emit('levelUp', {'realm': s.realm, 'level': s.level, 'cost': cost, 'auto': auto});
      _checkUnlocks(r0, l0);
      return 'level';
    }
    final next = nextRealm!;
    final chance = gateChanceWith(ad: ad);
    final pills = chancePillsInUse;
    if (chance != null) {
      // the roll spends the chance pills either way (decided 2026-10-21)
      for (final id in pills) {
        removeItem(id, 1);
      }
      if (!s.rng.chance(chance)) {
        final lost = rollFailSpend * cost;
        s.qi -= lost;
        s.insight++;
        emit('btFail', {'kind': 'roll', 'chance': chance, 'lost': lost, 'need': cost, 'insight': s.insight,
            'pillsSpent': pills, 'nextChance': gateChance});
        notice('btFail', ct('n.btFailed', 'Breakthrough failed'), {'gains': {'insight': 1}, 'detail': ct('n.btFailedDetail', 'The Heavens refused · +1 Insight')});
        return 'failRoll';
      }
    }
    if (next.gatePill != null) _takeBestGatePill(next.gatePill!);
    next.gateItems.forEach((k, v) => removeItem(k, v)); // spent with the pill (a failed roll keeps both)
    s.qi = math.max(0, s.qi - cost);
    s.insight = 0; // Insight is spent on success
    if (next.tribulation != null) {
      s.tribPending = next.tribulation;
      emit('tribulationPending', {'id': next.tribulation, 'realm': next.index, 'chance': chance});
      notice('tribulation', ct('n.tribGathers', 'Tribulation gathers'),
          {'detail': ct('n.tribGathersDetail', 'Breakthrough pending · {trib} gathers', {'trib': tribulations[next.tribulation]!.name})});
      return 'tribulation';
    }
    _enterRealm(next.index);
    return 'realm';
  }

  /// The Meridian Opening ramp (content/realms.dart): after a Qi level change from [r0] / [l0] the stored
  /// pool moves into the new level's units (u(new) / u(old): x1.45 per MO level, x1 from MO 9 on).
  void _rescaleQiPool(int r0, int l0) {
    final f = qiRamp(s.realm, s.level) / qiRamp(r0, l0);
    if (f == 1) return;
    s.qi *= f;
    s.qiMax *= f;
  }

  void _takeBestGatePill(String pill) {
    Item? best;
    for (final it in s.bag) {
      if (it.defId == pill && it.count > 0 && (best == null || _grade(it) > _grade(best))) best = it;
    }
    if (best == null) return;
    best.count--;
    if (best.count <= 0) s.bag.remove(best);
  }

  /// Enters realm [next] at level 1: Max Qi jumps to the realm's base (never shrinks), the pool
  /// keeps what is left after the gate cost (consolidation refill, 03-Economy).
  void _enterRealm(int next, {Map<String, dynamic> extra = const {}}) {
    final from = s.realm, l0 = s.level;
    s.realm = next;
    s.level = 1;
    _rescaleQiPool(from, l0);
    s.qiMax = math.max(s.qiMax, qiStartMax(next) * s.qiMaxMult); // the Max Qi % bonus applies to the new base too
    emit('realmUp', {'realm': next, 'from': from, ...extra});
    if (next == 1 && !bodyUnlocked) {
      s.bodyStage = 0;
      s.bodyLayer = 1;
      s.hpMax = math.max(s.hpMax, hpStartMax(0));
      notice('unlock', ct('n.stageUnlocked', '{stage} unlocked', {'stage': bodyStages[0].name}),
          {'detail': ct('n.stageUnlockedDetail', 'Body Cultivation · {stage} unlocked', {'stage': bodyStages[0].name})});
    }
    _checkUnlocks(from, l0);
  }
}
