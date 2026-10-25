// Heavenly Tribulation I (content/01-Realms "Heavenly Tribulations", boards F21 pre-fight, F22 fight).
// After a successful FE 9 -> GC roll the realm is pending: the gate pill and the Qi are spent, the
// cultivator stays at FE 9 (pools refill, Max Qi keeps growing) and may postpone without limit.
// The fight uses the CURRENT pools, counts as Battle (base regen + pills) and is a short auto-sim:
// N strikes, damage = power x (1 - resist) x power / (power + DEF). Win: the new realm (HP stays as
// the strikes left it). Loss: HP 0, +1 Internal Injury, realm stays pending, retry in 10 min.
part of '../sim.dart';

/// A fight in progress (Sim.trib; not saved).
class TribulationFight {
  final TribulationDef def;
  final bool ward; // a Lightning Ward Pill was used for this fight
  int strike = 0; // strikes landed so far
  double timer = tribIntroSeconds; // seconds until the next strike
  final List<double> damage = [];
  int heals = 0;
  TribulationFight(this.def, this.ward);
  bool get lastStrikeNext => strike == def.strikes - 1;
}

enum TribRating { low, fair, good, certain }

const tribRatingNames = {TribRating.low: 'Low', TribRating.fair: 'Fair', TribRating.good: 'Good', TribRating.certain: 'Certain'};

/// Everything the pre-fight screen (F21) shows.
class TribulationPreview {
  final TribulationDef def;
  final double recHp, recDef, recResist; // "Heaven asks"
  final double maxHp, defense, resist; // yours
  final Map<String, double> resistParts; // 'Copper Skin' -> 0.05, 'Lightning Ward Pill' -> 0.20
  final List<double> strikeDamage; // expected damage per strike (with your DEF and resist)
  final double hp, qi, qiMax;
  final double survival, survivalAtFull; // 0..1, from current HP / from full HP
  final TribRating rating, ratingAtFull;
  final double expectedEndHp; // HP left after the last strike (expected, heals included)
  final int healingPills;
  final bool bodyWeak; // body stage 2+ behind the realm
  final double cooldown; // seconds before a retry (0 = may fight)
  const TribulationPreview({required this.def, required this.recHp, required this.recDef, required this.recResist,
      required this.maxHp, required this.defense, required this.resist, required this.resistParts,
      required this.strikeDamage, required this.hp, required this.qi, required this.qiMax, required this.survival,
      required this.survivalAtFull, required this.rating, required this.ratingAtFull, required this.expectedEndHp,
      required this.healingPills, required this.bodyWeak, required this.cooldown});

  double get totalDamage => strikeDamage.fold(0, (a, b) => a + b);
  bool get hpFull => hp >= maxHp - poolEps;
}

TribRating tribRatingFor(double p) =>
    p >= 0.99 ? TribRating.certain : p >= 0.80 ? TribRating.good : p >= 0.50 ? TribRating.fair : TribRating.low;

extension SimTribulation on Sim {
  TribulationDef? get pendingTribulation => s.tribPending == null ? null : tribulations[s.tribPending];

  bool get tribulationActive => trib != null;

  /// Each completed body stage: -5% lightning damage.
  double get bodyLightningResist => tribStageResist * completedBodyStages;

  Map<String, double> _resistParts(bool ward) => {
        for (var i = 0; i < completedBodyStages; i++) bodyStages[i].name: tribStageResist,
        if (ward) items[lightningWardPill]?.name ?? 'Lightning Ward Pill': lightningWardResist,
      };

  double _resist(bool ward) => math.min(tribResistCap, bodyLightningResist + (ward ? lightningWardResist : 0));

  /// Expected damage of strike [i] (0-based) before the +-10% variance.
  double tribStrikeDamage(TribulationDef d, int i, {bool ward = false, double? defense}) {
    final p = d.strikePower * (i == d.strikes - 1 ? d.lastStrikeMult : 1);
    final df = defense ?? def;
    return p * (1 - _resist(ward)) * p / (p + df) * perkTribDamageMult; // Tribulation Scar (sim/karma.dart)
  }

  /// The recommended DEF: the intended body's DEF plus the robe it wears (TribulationDef.recDef), so
  /// "needed vs yours" compare like with like.
  double tribRecDef(TribulationDef d) => d.recDef;

  /// The F11 combat setting "Healing Pill auto-use" (default 40%), used everywhere, tribulations included.
  double get healPillThreshold => s.healPillPct;

  /// Survival from [startHp] with the Healing Pills owned, auto-used below the threshold. Monte Carlo
  /// over the strike variance with a fixed seed (never touches the game RNG).
  ({double p, double endHp}) _survival(TribulationDef d, double startHp, bool ward) {
    final rng = Rng(0x7A1B);
    const n = 300;
    var ok = 0;
    var endSum = 0.0;
    final maxHp = hpMaxEff;
    final pills0 = count(healingPill);
    for (var k = 0; k < n; k++) {
      var hp = startHp;
      var pills = pills0;
      var alive = true;
      for (var i = 0; i < d.strikes; i++) {
        hp -= tribStrikeDamage(d, i, ward: ward) * rng.range(1 - tribStrikeVariance, 1 + tribStrikeVariance);
        if (hp <= 0) {
          alive = false;
          break;
        }
        if (i < d.strikes - 1 && pills > 0 && hp < healPillThreshold * maxHp) {
          hp = math.min(maxHp, hp + healingPillRestore * maxHp);
          pills--;
        }
      }
      if (alive) {
        ok++;
        endSum += hp;
      }
    }
    return (p: ok / n, endHp: ok == 0 ? 0 : endSum / ok);
  }

  /// The F21 pre-fight numbers for the pending tribulation (or [id]). [hp] overrides current HP.
  TribulationPreview? tribulationPreview({String? id, double? hp}) {
    final d = tribulations[id ?? s.tribPending ?? ''];
    if (d == null) return null;
    final ward = count(lightningWardPill) > 0;
    final cur = hp ?? s.hp;
    final now = _survival(d, cur, ward), full = _survival(d, hpMaxEff, ward);
    return TribulationPreview(
      def: d,
      recHp: d.recHp,
      recDef: tribRecDef(d),
      recResist: d.recResist,
      maxHp: hpMaxEff,
      defense: def,
      resist: _resist(ward),
      resistParts: _resistParts(ward),
      strikeDamage: [for (var i = 0; i < d.strikes; i++) tribStrikeDamage(d, i, ward: ward)],
      hp: cur,
      qi: s.qi,
      qiMax: s.qiMax,
      survival: now.p,
      survivalAtFull: full.p,
      rating: tribRatingFor(now.p),
      ratingAtFull: tribRatingFor(full.p),
      expectedEndHp: now.endHp,
      healingPills: count(healingPill),
      bodyWeak: (d.intoRealm - 3) - s.bodyStage >= 2,
      cooldown: s.tribCooldown,
    );
  }

  /// "Face the Heavens" (F21). Uses a Lightning Ward Pill if one is owned. [skipCooldown]: the
  /// once-a-day rewarded-ad retry (its daily cap lives with the ad placements). Never called by
  /// Routines or Auto-Breakthrough.
  bool startTribulation({bool skipCooldown = false}) {
    final d = pendingTribulation;
    if (d == null || trib != null) return false;
    if (s.tribCooldown > 0 && !skipCooldown) return false;
    final ward = count(lightningWardPill) > 0;
    if (ward) removeItem(lightningWardPill, 1);
    s.refillPlan = 0;
    trib = TribulationFight(d, ward);
    emit('tribStart', {'id': d.id, 'strikes': d.strikes, 'hp': s.hp, 'hpMax': hpMaxEff, 'ward': ward});
    return true;
  }

  /// "Use a Healing Pill now" (F21/F22): +30% of Max HP. Returns the HP restored.
  double tribHeal() {
    if (count(healingPill) == 0 || s.hp >= hpMaxEff) return 0;
    removeItem(healingPill, 1);
    final before = s.hp;
    s.hp = math.min(hpMaxEff, s.hp + healingPillRestore * hpMaxEff);
    trib?.heals++;
    emit('tribHeal', {'amount': s.hp - before, 'hp': s.hp});
    return s.hp - before;
  }

  void _tribulationStep(double dt) {
    final f = trib!;
    f.timer -= dt;
    if (f.timer > 0) return;
    f.timer += tribStrikeSeconds;
    final i = f.strike;
    final dmg = tribStrikeDamage(f.def, i, ward: f.ward) * s.rng.range(1 - tribStrikeVariance, 1 + tribStrikeVariance);
    s.hp -= dmg;
    f.damage.add(dmg);
    f.strike++;
    emit('tribStrike', {'n': f.strike, 'of': f.def.strikes, 'damage': dmg, 'hp': math.max(0.0, s.hp), 'hpMax': hpMaxEff,
        'resist': _resistParts(f.ward), 'last': f.strike == f.def.strikes});
    if (s.hp <= 0) {
      _loseTribulation(f);
      return;
    }
    if (f.strike >= f.def.strikes) {
      _winTribulation(f);
      return;
    }
    if (s.hp < healPillThreshold * hpMaxEff) tribHeal();
  }

  void _winTribulation(TribulationFight f) {
    trib = null;
    s.tribPending = null;
    final d = f.def;
    final first = !s.tribCleared.contains(d.id);
    _cosmeticsOnTribWin(d.id); // Thunder Violet, Ink-Wash Hermit, Thunder Crown (sim/cosmetics.dart)
    if (first) {
      s.tribCleared.add(d.id);
      addItem(thunderEssence, count: d.essence);
      s.jade += d.jade;
      if (d.title != null && !s.titles.contains(d.title)) s.titles.add(d.title!);
    }
    final rewards = {'essence': first ? d.essence : 0, 'jade': first ? d.jade : 0, 'title': first ? d.title : null};
    emit('tribulationWon', {'id': d.id, 'firstClear': first, 'hp': s.hp, ...rewards});
    _enterRealm(d.intoRealm, extra: {'trib': d.id, 'firstClear': first, ...rewards});
  }

  void _loseTribulation(TribulationFight f) {
    trib = null;
    _cosmeticsOnTribLoss(f.def.id);
    s.hp = 0;
    s.injuries.add(Injury(InjuryType.internalInjury, injuryStackSeconds));
    s.tribCooldown = tribRetrySeconds;
    emit('tribulationLost', {'id': f.def.id, 'strike': f.strike, 'cooldown': s.tribCooldown});
    notice('defeat', 'Struck down', {'detail': '${f.def.name} struck you down · Internal Injury · retry in 10 min'});
  }

  /// "Postpone & refill" (F21): keeps the realm pending and runs the one-tap refill Routine:
  /// Train until HP is full, then Meditate until Qi is full.
  void postponeTribulation() {
    if (s.tribPending == null || trib != null) return;
    s.refillPlan = bodyUnlocked ? 1 : 2;
    s.activity = bodyUnlocked ? Activity.train : Activity.meditate;
    s.routineReturnToBattle = false;
    enemy = null;
    emit('tribPostponed', {'id': s.tribPending});
  }

  /// Runs a whole pending tribulation at once (tests, debug). Returns true on a win.
  bool resolveTribulationNow({bool skipCooldown = true}) {
    if (!startTribulation(skipCooldown: skipCooldown)) return false;
    var guard = 0;
    while (trib != null && guard++ < 10000) {
      step(combatTick);
    }
    return s.tribPending == null;
  }
}
