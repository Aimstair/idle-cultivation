// Body track (content/02-Body, boards F02/F05): layer costs from current HP (chained), stage gates
// with materials (no roll), exercises + mastery, baths, beast-blood bursts and Internal Injury.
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
    if (s.bodyLayer >= 9 && bodyGateMissing.isNotEmpty) return BtStatus.needPill;
    return s.hp >= bodyCost - poolEps ? BtStatus.ready : BtStatus.short;
  }

  /// Why the body plaque is blocked at the v1.0 ceiling (Golden Body 9 -> Diamond Vajra Body), else null.
  String? get bodyBlockedReason => bodyUnlocked && s.bodyLayer >= 9 && s.bodyStage + 1 >= bodyStages.length ? bodyBeyondCeilingText : null;

  /// The stage a layer-9 breakthrough leads into (null below layer 9 or at the ceiling).
  BodyStageDef? get nextBodyStage => bodyUnlocked && s.bodyLayer >= 9 && s.bodyStage + 1 < bodyStages.length ? bodyStages[s.bodyStage + 1] : null;

  /// Materials of the stage gate (F05 Step 2): {item: needed}. Empty below layer 9.
  Map<String, int> get bodyGateMaterials => nextBodyStage == null ? const {} : bodyStages[s.bodyStage].materials;

  /// The gate materials still missing: {item: how many more}.
  Map<String, int> get bodyGateMissing {
    final out = <String, int>{};
    bodyGateMaterials.forEach((k, v) {
      final have = count(k);
      if (have < v) out[k] = v - have;
    });
    return out;
  }

  /// Returns 'level', 'stage', 'failPool' (HP to 1, +1 Internal Injury, materials kept) or 'blocked'.
  String attemptBody({bool auto = false}) {
    final st = bodyStatus;
    if (st == BtStatus.locked || st == BtStatus.needPill || st == BtStatus.nextMilestone) return 'blocked';
    final cost = bodyCost;
    if (st == BtStatus.short) {
      final had = s.hp;
      s.hp = hpLeftOnFail;
      s.injuries.add(Injury(InjuryType.internalInjury, injuryLength(injuryStackSeconds)));
      emit('btFail', {'kind': 'body', 'had': had, 'need': cost, 'stacks': stacks(InjuryType.internalInjury)});
      notice('injury', ct('n.internalInjury', 'Internal Injury'), {'detail': ct('n.internalInjuryHp', 'Internal Injury · not enough HP')});
      return 'failPool';
    }
    if (s.bodyLayer < 9) {
      s.hp -= cost;
      s.bodyLayer++;
      emit('bodyUp', {'stage': s.bodyStage, 'layer': s.bodyLayer, 'cost': cost, 'auto': auto});
      return 'level';
    }
    bodyGateMaterials.forEach((k, v) => removeItem(k, v));
    final hpMax0 = hpMaxEff;
    s.hp = math.max(hpLeftOnFail, s.hp - cost);
    s.bodyStage++;
    s.bodyLayer = 1;
    s.hpMax = math.max(s.hpMax, hpStartMax(s.bodyStage)); // Max never shrinks
    emit('bodyStageUp', {'stage': s.bodyStage, 'defMult': bodyStages[s.bodyStage - 1].defMult, 'hpMaxFrom': hpMax0, 'hpMaxTo': hpMaxEff});
    return 'stage';
  }

  // ------------------------------------------------------------------ Tempering multipliers
  /// Exercise rate x bath (only while Training) x completed-stage bonuses (02-Body "Tempering multipliers").
  double get temperBonusMult {
    var m = exerciseDef.rate;
    final b = activeBath;
    if (b != null && s.activity == Activity.train) m *= b.temperMult;
    for (var i = 0; i < completedBodyStages && i < bodyStages.length; i++) {
      m *= 1 + bodyStages[i].temperBonus;
    }
    return m;
  }

  // ------------------------------------------------------------------ exercises + mastery
  ExerciseDef get exerciseDef => exercises[s.exercise] ?? exercises['stone_lifting']!;

  bool exerciseUnlocked(String id) {
    final e = exercises[id];
    return e != null && s.bodyStage >= e.unlockStage;
  }

  List<ExerciseDef> get availableExercises => [for (final e in exercises.values) if (exerciseUnlocked(e.id)) e];

  /// Switching is free and instant (02-Body).
  bool setExercise(String id) {
    if (!exerciseUnlocked(id)) return false;
    s.exercise = id;
    return true;
  }

  int masteryLevel(String id) => s.mastery[id] ?? 0;

  /// Progress into the current mastery level, 0..1.
  double masteryProgress(String id) =>
      masteryLevel(id) >= masteryMaxLevel ? 1 : ((s.masteryXp[id] ?? 0) / masteryXpToNext(masteryLevel(id))).clamp(0.0, 1.0);

  /// The mastery bonus of the exercises feeding [stat] (def | hp | atk): 1 + their % per level.
  double masteryMult(String stat) => 1 + masteryBonus(stat);

  /// The summed mastery bonus on [stat]: shares for def / hp / atk / dodge / dr / lightningRes, flat
  /// points for spd (Shadow Footwork +0.5 SPD per level). Golden Bell Cover's 'dr' is capped at 30%.
  double masteryBonus(String stat) {
    var m = 0.0;
    final gm = honourBonus('exerciseStat'); // Grandmaster of the Body: +5% to the bonus of an exercise at mastery 99
    for (final e in exercises.values) {
      final p = e.per(stat);
      if (p == 0) continue;
      final lv = masteryLevel(e.id);
      m += p * lv * (lv >= masteryMaxLevel ? 1 + gm : 1);
    }
    return stat == 'dr' ? math.min(masteryDrCap, m) : m;
  }

  /// Completed-stage bonuses (02-Body "On completion"): Jade Flesh +10% Physical ATK (multiplier).
  double get bodyAtkMult {
    var m = 1.0;
    for (var i = 0; i < completedBodyStages && i < bodyStages.length; i++) {
      m *= 1 + bodyStages[i].atkBonus;
    }
    return m;
  }

  /// Golden Body done: +15% element resist, the share taken off monster hits.
  double get bodyElemResist {
    var r = 0.0;
    for (var i = 0; i < completedBodyStages && i < bodyStages.length; i++) {
      r += bodyStages[i].elemResist;
    }
    return r;
  }

  /// Damage taken x this in combat and tribulations: Golden Bell Cover's damage reduction (cap 30%).
  double get damageTakenMult => 1 - masteryBonus('dr');

  /// Mastery XP per second while Training: 1 XP/s, +50% on the ground's focus exercise, x2 in a
  /// Purple Cloud Bath.
  double get masteryXpRate {
    var r = masteryXpPerSecond;
    if (activeGround('train').focus == s.exercise) r *= 1 + groundFocusXpBonus;
    final b = activeBath;
    if (b != null) r *= b.masteryMult;
    return r * perkMasteryXpMult; // Muscle Memory+ (sim/karma.dart)
  }

  void _gainMastery(double dt) {
    final id = s.exercise;
    var lvl = masteryLevel(id);
    if (lvl >= masteryMaxLevel) return;
    var xp = (s.masteryXp[id] ?? 0) + masteryXpRate * dt;
    while (lvl < masteryMaxLevel && xp >= masteryXpToNext(lvl)) {
      xp -= masteryXpToNext(lvl);
      lvl++;
      emit('masteryUp', {'exercise': id, 'level': lvl});
    }
    s.mastery[id] = lvl;
    s.masteryXp[id] = lvl >= masteryMaxLevel ? 0 : xp;
  }

  // ------------------------------------------------------------------ baths
  BathDef? get activeBath => s.bath != null && s.bathLeft > 0 ? baths[s.bath] : null;

  bool bathUnlocked(String id) {
    final b = baths[id];
    return b != null && s.bodyStage >= b.unlockStage;
  }

  /// Starts a bath (one at a time; a new one replaces the old). Its timer runs in real time, but it
  /// only boosts Tempering while Training. [free]: granted (e.g. the rewarded ad), no item spent.
  bool useBath(String id, {bool free = false}) {
    if (!bathUnlocked(id)) return false;
    if (!free && count(id) == 0) return false;
    if (!free) removeItem(id, 1);
    s.bath = id;
    s.bathLeft = baths[id]!.seconds * (1 + honourBonus('bathTime')); // Bath Lover +10%
    emit('bathStarted', {'id': id, 'seconds': s.bathLeft});
    return true;
  }

  // ------------------------------------------------------------------ beast blood bursts
  /// Instant Tempering from consuming [id]: Tempering/s x 20 min x (blood tier / stage tier), max 60 min.
  double bloodBurstAmount(String id) {
    final tier = bloodTiers[id];
    if (tier == null || !bodyUnlocked) return 0;
    final minutes = math.min(bloodBurstCapMinutes, bloodBurstMinutes * tier / bodyStageTier(s.bodyStage));
    return temperNow * minutes * 60;
  }

  /// Consumes one blood during any activity: refills HP first, the rest grows Max HP at 25%.
  /// Returns the Tempering gained (0 if none owned). The UI warns when the blood is a gate material.
  double consumeBlood(String id) {
    if (count(id) == 0) return 0;
    final amount = bloodBurstAmount(id) * perkBloodMult; // Bloodline Awakening (sim/karma.dart)
    if (amount <= 0) return 0;
    removeItem(id, 1);
    _addHp(amount, true);
    emit('bloodBurst', {'id': id, 'amount': amount});
    return amount;
  }

  /// True when consuming one [id] would leave less than the current stage's gate needs (F02 warning).
  bool bloodNeededForGate(String id) {
    if (!bodyUnlocked || s.bodyStage + 1 >= bodyStages.length) return false;
    final need = bodyStages[s.bodyStage].materials[id] ?? 0;
    return need > 0 && count(id) - 1 < need;
  }
}
