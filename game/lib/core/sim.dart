// The simulation: Vessel Model (02-Systems §0), breakthroughs (content/01-Realms), body track
// (content/02-Body), activities and the default routine (§0b), action-gauge combat
// (03-Combat-Maps A1-A12), loot, gear, and offline progress (§10).
// Fixed 100 ms steps, deterministic for a given saved RNG state. Pure Dart.

import 'dart:math' as math;
import 'data.dart';
import 'model.dart';
import 'state/save_codec.dart';

part 'sim/vessel.dart';
part 'sim/breakthrough.dart';
part 'sim/body.dart';
part 'sim/gear.dart';
part 'sim/zones.dart';
part 'sim/combat.dart';
part 'offline/offline.dart';
part 'sim/tribulation.dart';
part 'sim/grounds.dart';
part 'sim/progression.dart';
part 'sim/dungeon.dart';
part 'sim/pavilion.dart';
part 'sim/workers.dart';
part 'sim/mining.dart';
part 'sim/gathering.dart';
part 'sim/cooking.dart';
part 'sim/alchemy.dart';
part 'sim/forge.dart';
part 'sim/routines.dart';
part 'sim/rebirth.dart';
part 'sim/economy.dart';
part 'sim/pets.dart';
part 'sim/fields.dart';
part 'sim/cosmetics.dart';
part 'sim/karma.dart';
part 'sim/tower.dart';
part 'sim/quests.dart';
part 'sim/login.dart';
part 'sim/honours.dart';
part 'sim/mail.dart';
part 'sim/ranks.dart';
part 'sim/bt_run.dart';
part 'sim/loadouts.dart';
part 'sim/buffs.dart';
part 'sim/naming.dart';

class SimEvent {
  final String type;
  final Map<String, dynamic> d;
  SimEvent(this.type, [this.d = const {}]);
}

/// Vessel v2 has no `growing` state: a breakthrough is either affordable (ready) or short.
/// [tribulation]: the roll succeeded and the realm is pending until the tribulation is cleared (F21).
/// [nextMilestone]: the v1.0 ceiling (VB 9 / Golden Body 9); `qiBlockedReason` / `bodyBlockedReason` say why.
enum BtStatus { locked, ready, short, needPill, nextMilestone, tribulation }

class Sim {
  final GameState s;
  final List<SimEvent> events = [];
  bool offline = false;
  double _acc = 0;
  Enemy? enemy;
  double respawnTimer = 0.6;
  double fightTime = 0, playerGauge = 0;
  bool enraged = false;
  List<double> poison = [];
  /// The tribulation fight in progress (F22), if any. Not saved: a reload never resumes a fight.
  TribulationFight? trib;
  /// The breakthrough run in progress or just finished (F09, sim/bt_run.dart). Not saved.
  BtRun? btRun;
  /// EXT sources the sim does not model yet (Talisman, achievements...): a pacing/debug hook, not saved.
  double extraQiMult = 1.0, extraTemperMult = 1.0;
  /// Combat runtime (statuses, boss timers, dungeon run, estimates): sim/combat.dart. Not saved.
  final CombatRt cr = CombatRt();
  /// S3 runtime (life-skill output log, Routine driving flag): sim/workers.dart. Not saved.
  final S3Rt rt3 = S3Rt();
  /// Wall clock (ms since epoch) for daily resets, dungeon entries and the Pavilion's 6 h stock; tests inject one.
  int Function() clock = wallClockMs;
  // offline counters
  int _retreats = 0, _healed = 0;
  final Map<Activity, double> _actTime = {};

  Sim(this.s);

  void emit(String type, [Map<String, dynamic> d = const {}]) {
    _questEvent(type, d); // quests and achievements count offline play too (sim/quests.dart)
    if (offline && type != 'notice') return;
    events.add(SimEvent(type, d));
  }

  /// A toast line (F71A): [text] is the short line (about 4 words, '' for gains only); [extra] may carry
  /// 'detail' (the long form, kept in the app's log), 'gains' ({stones|jade|qi|insight|item id: n}),
  /// 'label' (what a screen reader says) and 'zone'.
  void notice(String kind, String text, [Map<String, dynamic>? extra]) => emit('notice', {'kind': kind, 'text': text, ...?extra});

  // ------------------------------------------------------------------ derived stats
  int stacks(InjuryType t) => s.injuries.where((i) => i.type == t).length;

  Item? equippedItem(ItemKind k) {
    final uid = s.equipped[k.name];
    if (uid == null) return null;
    for (final it in s.bag) {
      if (it.uid == uid) return it;
    }
    return null;
  }

  double gearStat(ItemKind k, String stat) => equippedItem(k)?.stats[stat] ?? 0;

  double groundMult(String kind) {
    // the selected ground if usable, else the best usable one; x1.10 on an element match (sim/grounds.dart)
    return groundEffMult(activeGround(kind));
  }

  double get qiRateNow {
    final r = qiRate(s.realm, s.level) * groundMult('meditate') * methodQiMult * gearQiMult * extraQiMult * econQiMult * petMult('qi') * honourQiMult; // pets (sim/pets.dart), rebirth, Monthly Card, Qi Surge, Qi pills (sim/economy.dart)
    return r * math.pow(injuryRateMult, stacks(InjuryType.qiDeviation));
  }

  bool get bodyUnlocked => s.bodyStage >= 0;

  double get temperNow {
    final base = bodyUnlocked ? temperRate(s.bodyStage, s.bodyLayer) : mortalTemper;
    final r = base * groundMult('train') * temperBonusMult * gearTemperMult * extraTemperMult * econTemperMult * petMult('temper') * honourTemperMult; // pets, exercise, bath, stages (sim/body.dart), rebirth
    return r * math.pow(injuryRateMult, stacks(InjuryType.internalInjury));
  }

  /// The Max Qi % bonus (balance pass 2026-11-23; before it was carried but never applied): the equipped
  /// methods' bias (Endless Sea +20%, the second slot half of it), the Talisman's Max Qi %, the Kraken pet's
  /// passive and the Brimming Vessel achievement.
  double get qiMaxBonusMult => (1 + gearMaxQiPct) * petMult('maxQi') * (1 + honourBonus('maxQi'));

  /// Keeps [GameState.qiMax] at the raw pool × [qiMaxBonusMult]: when the bonus changes, Max Qi moves with it
  /// (current Qi stays, clamped to the new Max). Called every step and before an offline return.
  void _syncQiMaxBonus() {
    final m = qiMaxBonusMult, a = s.qiMaxMult;
    if ((m - a).abs() < 1e-12 || a <= 0) return;
    s.qiMax *= m / a;
    if (s.qi > s.qiMax) s.qi = s.qiMax;
    s.qiMaxMult = m;
  }

  double get hpMaxEff => gearHpMax(s.hpMax * masteryMult('hp')) * petMult('hp') * honourHpMult * buffMult('hp'); // + the meal's Max HP (sim/cooking.dart) // pet passives, robe HP, +HP % (sim/gear.dart)

  double get atk {
    final base = playerBaseAtk * math.pow(1.12, s.realmIndexForAtk) * realms[s.realm].atkMult;
    return gearAtk(base) * masteryMult('atk') * buffMult('atk') * perkCombatMult * petMult('atk') * honourAtkMult * bodyAtkMult * // Jade Flesh (sim/body.dart)
        (1 - injuryStatCut * stacks(InjuryType.qiDeviation)).clamp(injuryStatFloor, 1.0);
  }

  double get def {
    var d = baseDef;
    if (bodyUnlocked) {
      d *= math.pow(1.06, s.bodyLayer - 1);
      for (var i = 0; i < s.bodyStage; i++) {
        d *= bodyStages[i].defMult;
      }
    }
    d = gearDef(d) * buffMult('def') * perkCombatMult * petMult('def') * honourDefMult; // pets, Battle Instinct (sim/karma.dart), robe DEF, +DEF % (sim/gear.dart), Iron Skin Pill
    return d * masteryMult('def') * (1 - injuryStatCut * stacks(InjuryType.internalInjury)).clamp(injuryStatFloor, 1.0);
  }

  // combat stats with gear, affixes, accessories and the method bias (sim/gear.dart)
  double get spd => gearSpd(playerBaseSpd + masteryBonus('spd')) * buffMult('spd') * petMult('spd') * honourSpdMult; // Shadow Footwork +0.5/level; "+% all stats" honours
  double get crit => gearCrit(playerBaseCrit + petBonus('crit'));
  double get critDmg => gearCritDmg(playerCritDmg + petBonus('critDmg') + mealBonus('critDmg') + honourBonus('critDmg')); // Void Angler Sashimi (sim/cooking.dart), Legend Bearer
  double get dodge => math.min(0.60, gearDodge() + petBonus('dodge') + masteryBonus('dodge') + honourBonus('dodge')); // A3 cap 60%; Shadow Footwork; Untouchable
  double get swordMult => gearSwordMult();

  bool get battleUnlocked => s.realm > 0 || s.level >= 5;

  int get openArtSlots => artSlotRealm.where((r) => s.realm >= r).length;

  // ------------------------------------------------------------------ main loop
  void advance(double dt) {
    _acc += dt;
    while (_acc >= combatTick) {
      _acc -= combatTick;
      step(combatTick);
    }
  }

  void step(double dt) {
    _syncQiMaxBonus();
    s.playSeconds += dt;
    _questTick(dt); // quest timers, kills, daily/weekly resets, Path and achievement checks (sim/quests.dart)
    _loadoutTick(); // Prepared Mind: the loadout follows the activity (sim/loadouts.dart)
    _actTime[s.activity] = (_actTime[s.activity] ?? 0) + dt;
    for (final inj in s.injuries) {
      inj.remaining -= dt;
    }
    final before = s.injuries.length;
    s.injuries.removeWhere((i) => i.remaining <= 0);
    if (s.injuries.length < before) {
      _healed += before - s.injuries.length;
      emit('injuryHealed');
    }
    for (final k in s.artCd.keys.toList()) {
      s.artCd[k] = math.max(0, s.artCd[k]! - dt);
    }
    _progressionTick(dt); // bath timer, tribulation cooldown (sim/progression.dart)
    if (!offline) _btRunTick(dt); // a breakthrough run drains its pool (sim/bt_run.dart)
    _systemsTick(dt); // pill buffs, Qi Surge, worker jobs (sim/economy.dart, sim/workers.dart)
    if (trib != null) {
      // A tribulation counts as Battle: base regen only, pills heal (content/01-Realms); Paralysis (III) x0.8.
      _vesselQi(qiRateNow * baseRegenNow, false, dt);
      _vesselHp(temperNow * baseRegenNow * trib!.healFactor, false, dt);
      _tribulationStep(dt);
      return;
    }

    switch (s.activity) {
      case Activity.meditate:
        _vesselQi(qiRateNow, true, dt);
        _vesselHp(temperNow * baseRegenNow, false, dt);
        // a Mortal Body's retreat waits here (Train opens at QC 1, sim/combat.dart _retreat)
        if (s.routineReturnToBattle && !bodyUnlocked && s.hp >= s.resumePct * hpMaxEff - poolEps) {
          s.routineReturnToBattle = false;
          s.activity = Activity.battle;
          respawnTimer = 0.6;
          notice('resume', ct('n.backToBattle', 'Back to battle'));
        }
      case Activity.train:
        _vesselHp(temperNow, bodyUnlocked, dt);
        _vesselQi(qiRateNow * baseRegenNow, false, dt);
        if (s.routineReturnToBattle && s.hp >= s.resumePct * hpMaxEff - poolEps) {
          s.routineReturnToBattle = false;
          s.activity = Activity.battle;
          respawnTimer = 0.6;
          notice('resume', ct('n.backToBattle', 'Back to battle'));
        }
      case Activity.battle:
        _vesselQi(qiRateNow * baseRegenNow, false, dt);
        _vesselHp(temperNow * baseRegenNow, false, dt);
        _combat(dt); // includes the boss respawn timer and dungeon runs (sim/combat.dart)
    }
    _afterActivity(dt); // mastery XP, Postpone & refill, Auto-Breakthrough (sim/progression.dart)
    _routineTick(dt); // Routines (sim/routines.dart)
    _checkGift();
  }

  /// A rate-driven gain over [dt] (Meditate, Train, base regen; Vessel v2 + the refill boost): while
  /// the pool is below Max it refills at [refillBoost] x [rate], so it fills in deficit / (4 x rate);
  /// the rest of [dt] runs at 1x and, with [grow], raises Max at 25% efficiency (never boosted).
  void _vesselQi(double rate, bool grow, double dt) {
    if (rate <= 0 || dt <= 0) return;
    final left = _boostedFill(s.qiMax - s.qi, rate, dt, (v) => s.qi += v, () => s.qi = s.qiMax);
    if (left > 0) _addQi(rate * left, grow);
  }

  void _vesselHp(double rate, bool grow, double dt) {
    if (rate <= 0 || dt <= 0) return;
    final max = hpMaxEff;
    final left = _boostedFill(max - s.hp, rate, dt, (v) => s.hp += v, () => s.hp = max);
    if (left > 0) _addHp(rate * left, grow);
  }

  /// Refills a [deficit] at the boosted rate; returns the seconds of [dt] left once the pool is full.
  double _boostedFill(double deficit, double rate, double dt, void Function(double) add, void Function() fill) {
    if (deficit <= 0) return dt;
    final fast = refillBoost * rate;
    final tFill = deficit / fast;
    if (tFill >= dt) {
      add(fast * dt);
      return 0;
    }
    fill();
    return dt - tFill;
  }

  /// Vessel v2, amount-based (taps, pills, rewards; no refill boost): the amount refills the pool
  /// first; with [grow], what is left raises Max at 25% efficiency, with no ceiling.
  void _addQi(double amount, bool grow) {
    final fill = math.min(amount, math.max(0.0, s.qiMax - s.qi));
    s.qi += fill;
    if (grow && amount > fill) {
      s.qiMax += growthEfficiency * (amount - fill) * s.qiMaxMult; // the Max Qi % bonus grows the pool too (as Max HP %)
      s.qi = s.qiMax;
    }
  }

  void _addHp(double amount, bool grow) {
    final fill = math.min(amount, math.max(0.0, hpMaxEff - s.hp));
    s.hp += fill;
    if (grow && bodyUnlocked && amount > fill) {
      s.hpMax += growthEfficiency * (amount - fill);
      s.hp = hpMaxEff;
    }
  }

  void _checkGift() {
    // Safety net (OPEN-QUESTIONS #47): the first Foundation Pill is a quest gift at Qi Sea 9.
    if (!s.giftedFoundationPill && s.realm == 2 && s.level == 9) {
      s.giftedFoundationPill = true;
      addItem('foundation_pill', count: 1);
      notice('gift', ct('n.eldersGift', "Elder's gift"), {'gains': {'foundation_pill': 1}, 'detail': ct('n.eldersGiftDetail', "Elder's gift: a {item}", {'item': items['foundation_pill']!.name})});
    }
  }
}
