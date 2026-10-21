// Body breakthroughs: layer costs and stage materials (content/02-Body).
part of '../sim.dart';

extension SimBody on Sim {
  /// HP cost of the next layer (80% of the cost scale) or of the stage gate (the layer-9 scale).
  double get bodyCost {
    if (!bodyUnlocked) return double.infinity;
    final cap = hpCap(s.bodyStage, s.bodyLayer);
    return s.bodyLayer >= 9 ? cap : levelSpend * cap;
  }

  BtStatus get bodyStatus {
    if (!bodyUnlocked) return BtStatus.locked;
    if (s.bodyLayer >= 9 && s.bodyStage + 1 >= bodyStages.length) return BtStatus.nextMilestone;
    if (s.bodyLayer >= 9) {
      final mats = bodyStages[s.bodyStage].materials;
      if (mats.entries.any((e) => count(e.key) < e.value)) return BtStatus.needPill;
    }
    return s.hp >= bodyCost - 1e-6 ? BtStatus.ready : BtStatus.short;
  }

  String attemptBody() {
    final st = bodyStatus;
    if (st == BtStatus.locked || st == BtStatus.needPill || st == BtStatus.nextMilestone) return 'blocked';
    final cost = bodyCost;
    if (st == BtStatus.short) {
      final had = s.hp;
      s.hp = 1;
      s.injuries.add(Injury(InjuryType.internalInjury, injuryStackSeconds));
      emit('btFail', {'kind': 'body', 'had': had, 'need': cost});
      notice('injury', 'Internal Injury · not enough HP');
      return 'failPool';
    }
    if (s.bodyLayer < 9) {
      s.hp -= cost;
      s.bodyLayer++;
      emit('bodyUp', {'stage': s.bodyStage, 'layer': s.bodyLayer});
      return 'level';
    }
    bodyStages[s.bodyStage].materials.forEach((k, v) => removeItem(k, v));
    s.hp = math.max(1, s.hp - cost);
    s.bodyStage++;
    s.bodyLayer = 1;
    s.hpMax = math.max(s.hpMax, hpStartMax(s.bodyStage)); // Max never shrinks
    emit('bodyStageUp', {'stage': s.bodyStage});
    return 'stage';
  }
}
