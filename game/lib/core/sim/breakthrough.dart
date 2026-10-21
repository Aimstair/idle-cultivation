// Qi breakthroughs: level costs, gate pills, the success roll and Insight (content/01-Realms).
part of '../sim.dart';

extension SimBreakthrough on Sim {
  /// Ready whenever current Qi covers the cost; the pool need not be full (Vessel v2).
  BtStatus get qiStatus {
    if (s.level >= 9 && s.realm >= m0MaxRealm) return BtStatus.nextMilestone;
    if (s.level >= 9) {
      final pill = realms[s.realm + 1].gatePill;
      if (pill != null && count(pill) == 0) return BtStatus.needPill;
    }
    return s.qi >= qiCost - 1e-6 ? BtStatus.ready : BtStatus.short;
  }

  double get qiCost => s.level >= 9 ? qiCap(s.realm, 9) : levelSpend * qiCap(s.realm, s.level);

  double? get gateChance {
    if (s.level < 9 || s.realm + 1 >= realms.length) return null;
    final c = realms[s.realm + 1].gateChance;
    if (c == null) return null;
    return math.min(1.0, c + insightBonus * s.insight);
  }

  /// Returns 'level', 'realm', 'failPool', 'failRoll' or 'blocked'.
  String attemptQi() {
    final st = qiStatus;
    if (st == BtStatus.needPill || st == BtStatus.nextMilestone) return 'blocked';
    final cost = qiCost;
    if (st == BtStatus.short) {
      final had = s.qi;
      s.qi = 0;
      s.injuries.add(Injury(InjuryType.qiDeviation, injuryStackSeconds));
      emit('btFail', {'kind': 'pool', 'had': had, 'need': cost});
      notice('injury', 'Qi Deviation · not enough Qi');
      return 'failPool';
    }
    if (s.level < 9) {
      s.qi -= cost;
      s.level++;
      emit('levelUp', {'realm': s.realm, 'level': s.level});
      return 'level';
    }
    final next = s.realm + 1;
    final chance = gateChance;
    if (chance != null && !s.rng.chance(chance)) {
      s.qi -= 0.5 * cost;
      s.insight++;
      emit('btFail', {'kind': 'roll', 'chance': chance});
      notice('btFail', 'The breakthrough slipped away · +1 Insight');
      return 'failRoll';
    }
    final pill = realms[next].gatePill;
    if (pill != null) removeItem(pill, 1);
    s.qi = math.max(0, s.qi - cost);
    s.realm = next;
    s.level = 1;
    s.qiMax = math.max(s.qiMax, qiStartMax(next)); // Max never shrinks
    s.insight = 0;
    emit('realmUp', {'realm': next, 'from': next - 1});
    if (next == 1 && !bodyUnlocked) {
      s.bodyStage = 0;
      s.bodyLayer = 1;
      s.hpMax = hpStartMax(0);
      notice('unlock', 'Body Cultivation · Copper Skin unlocked');
    }
    return 'realm';
  }
}
