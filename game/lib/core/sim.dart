// The simulation: Vessel Model (02-Systems §0), breakthroughs (content/01-Realms), body track
// (content/02-Body), activities and the default routine (§0b), action-gauge combat
// (03-Combat-Maps A1-A12), loot, gear, and offline progress (§10).
// Fixed 100 ms steps, deterministic for a given saved RNG state. Pure Dart.

import 'dart:math' as math;
import 'data.dart';
import 'model.dart';

part 'sim/vessel.dart';
part 'sim/breakthrough.dart';
part 'sim/body.dart';
part 'sim/gear.dart';
part 'sim/zones.dart';
part 'sim/combat.dart';
part 'offline/offline.dart';

class SimEvent {
  final String type;
  final Map<String, dynamic> d;
  SimEvent(this.type, [this.d = const {}]);
}

class OfflineSummary {
  final double seconds;
  final double qiMaxGained, hpMaxGained, stonesGained;
  final int kills;
  final Map<String, int> itemsGained;
  final Map<Activity, double> activityTime;
  final int retreats;
  final int injuriesHealed;
  final bool capped;
  OfflineSummary(this.seconds, this.qiMaxGained, this.hpMaxGained, this.stonesGained, this.kills, this.itemsGained,
      this.activityTime, this.retreats, this.injuriesHealed, this.capped);
}

/// Vessel v2 has no `growing` state: a breakthrough is either affordable (ready) or short.
enum BtStatus { locked, ready, short, needPill, nextMilestone }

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
  // offline counters
  int _retreats = 0, _healed = 0;
  final Map<Activity, double> _actTime = {};

  Sim(this.s);

  void emit(String type, [Map<String, dynamic> d = const {}]) {
    if (offline && type != 'notice') return;
    events.add(SimEvent(type, d));
  }

  void notice(String kind, String text) => emit('notice', {'kind': kind, 'text': text});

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
    final id = kind == 'meditate' ? s.meditateGround : s.trainGround;
    return groundById(id).mult;
  }

  double get qiRateNow {
    final r = qiRate(s.realm, s.level) * groundMult('meditate');
    return r * math.pow(0.8, stacks(InjuryType.qiDeviation));
  }

  bool get bodyUnlocked => s.bodyStage >= 0;

  double get temperNow {
    final base = bodyUnlocked ? temperRate(s.bodyStage, s.bodyLayer) : mortalTemper;
    final r = base * groundMult('train');
    return r * math.pow(0.8, stacks(InjuryType.internalInjury));
  }

  double get hpMaxEff => s.hpMax + gearStat(ItemKind.robe, 'hp');

  double get atk {
    final base = playerBaseAtk * math.pow(1.12, s.realmIndexForAtk) * realms[s.realm].atkMult;
    return (base + gearStat(ItemKind.bracers, 'atk')) * (1 - 0.05 * stacks(InjuryType.qiDeviation)).clamp(0.2, 1.0);
  }

  double get def {
    var d = baseDef;
    if (bodyUnlocked) {
      d *= math.pow(1.06, s.bodyLayer - 1);
      for (var i = 0; i < s.bodyStage; i++) {
        d *= bodyStages[i].defMult;
      }
    }
    d += gearStat(ItemKind.robe, 'def');
    return d * (1 - 0.05 * stacks(InjuryType.internalInjury)).clamp(0.2, 1.0);
  }

  double get spd => playerBaseSpd + gearStat(ItemKind.boots, 'spd');
  double get crit => playerBaseCrit + gearStat(ItemKind.bracers, 'crit');
  double get critDmg => playerCritDmg + gearStat(ItemKind.sword, 'critDmg');
  double get dodge => gearStat(ItemKind.boots, 'dodge');
  double get swordMult => equippedItem(ItemKind.sword)?.stats['dmg'] ?? 1.0;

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
    s.playSeconds += dt;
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

    switch (s.activity) {
      case Activity.meditate:
        _vesselQi(qiRateNow, true, dt);
        _vesselHp(temperNow * baseRegen, false, dt);
      case Activity.train:
        _vesselHp(temperNow, bodyUnlocked, dt);
        _vesselQi(qiRateNow * baseRegen, false, dt);
        if (s.routineReturnToBattle && s.hp >= s.resumePct * hpMaxEff - 1e-6) {
          s.routineReturnToBattle = false;
          s.activity = Activity.battle;
          respawnTimer = 0.6;
          notice('resume', 'HP full · back to battle');
        }
      case Activity.battle:
        _vesselQi(qiRateNow * baseRegen, false, dt);
        _vesselHp(temperNow * baseRegen, false, dt);
        if (s.bossCleared && s.bossRespawn > 0) s.bossRespawn = math.max(0, s.bossRespawn - dt);
        _combat(dt);
    }
    _checkGift();
  }

  void _vesselQi(double rate, bool grow, double dt) => _addQi(rate * dt, grow);
  void _vesselHp(double rate, bool grow, double dt) => _addHp(rate * dt, grow);

  /// Vessel v2: the amount refills the pool first; with [grow], what is left raises Max at
  /// 25% efficiency, with no ceiling.
  void _addQi(double amount, bool grow) {
    final fill = math.min(amount, math.max(0.0, s.qiMax - s.qi));
    s.qi += fill;
    if (grow && amount > fill) {
      s.qiMax += growthEfficiency * (amount - fill);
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
      notice('gift', 'Elder\'s gift: a Foundation Pill');
    }
  }
}
