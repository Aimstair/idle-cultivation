// The simulation: Vessel Model (02-Systems §0), breakthroughs (content/01-Realms), body track
// (content/02-Body), activities and the default routine (§0b), action-gauge combat
// (03-Combat-Maps A1-A12), loot, gear, and offline progress (§10).
// Fixed 100 ms steps, deterministic for a given saved RNG state. Pure Dart.

import 'dart:math' as math;
import 'data.dart';
import 'model.dart';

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

  // ------------------------------------------------------------------ actions: activity, focus
  void setActivity(Activity a) {
    if (a == Activity.battle && !battleUnlocked) return;
    s.activity = a;
    s.routineReturnToBattle = false;
    if (a == Activity.battle) {
      respawnTimer = 0.6;
      enemy = null;
    }
  }

  /// Tap to cultivate (online only): one second of the current rate, at most once per 0.1 s.
  /// The gain follows the vessel rules (fill the pool, then raise Max at 25%). Returns the gain.
  double tap() {
    if (s.activity == Activity.battle) return 0;
    if (s.lastTapAt >= 0 && s.playSeconds - s.lastTapAt < tapMinInterval - 1e-9) return 0;
    s.lastTapAt = s.playSeconds;
    final meditate = s.activity == Activity.meditate;
    final amount = (meditate ? qiRateNow : temperNow) * tapSeconds;
    if (meditate) {
      _addQi(amount, true);
    } else {
      _addHp(amount, true);
    }
    emit('tapGained', {'amount': amount, 'kind': meditate ? 'qi' : 'hp'});
    return amount;
  }

  // ------------------------------------------------------------------ actions: Qi breakthrough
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

  // ------------------------------------------------------------------ actions: body breakthrough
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

  // ------------------------------------------------------------------ inventory
  int count(String defId) => s.bag.where((i) => i.defId == defId).fold(0, (a, b) => a + b.count);

  int get bagUsed => s.bag.length;

  Item? addItem(String defId, {int count = 1, Rarity rarity = Rarity.mortal, Map<String, double>? stats}) {
    final def = items[defId]!;
    final stack = def.kind == ItemKind.material || def.kind == ItemKind.pill;
    if (stack) {
      for (final it in s.bag) {
        if (it.defId == defId) {
          it.count += count;
          return it;
        }
      }
    }
    if (s.bag.length >= bagSize) {
      if (!stack) {
        s.stones += salvageStones[rarity.index];
        notice('bagFull', 'Bag full · ${def.name} salvaged');
        return null;
      }
    }
    final it = Item(s.nextUid++, defId, rarity: rarity, count: count, stats: stats);
    s.bag.add(it);
    return it;
  }

  void removeItem(String defId, int n) {
    for (final it in s.bag.toList()) {
      if (it.defId != defId || n <= 0) continue;
      final take = math.min(n, it.count);
      it.count -= take;
      n -= take;
      if (it.count <= 0) s.bag.remove(it);
    }
  }

  Map<String, double> rollGearStats(ItemKind k, Rarity r, String? swordType) {
    final i = r.index;
    double rr(List<List<double>> t) => s.rng.range(t[i][0], t[i][1]);
    switch (k) {
      case ItemKind.sword:
        return {'dmg': rr(swordDamage), if (swordType == 'saber') 'critDmg': 0.20};
      case ItemKind.robe:
        return {'hp': rr(robeHp).roundToDouble(), 'def': rr(robeDef)};
      case ItemKind.bracers:
        return {'atk': rr(bracerAtk), 'crit': rr(bracerCrit)};
      case ItemKind.boots:
        return {'spd': rr(bootSpd).roundToDouble(), 'dodge': rr(bootDodge)};
      default:
        return {};
    }
  }

  Item? addGear(String defId, Rarity r) {
    final def = items[defId]!;
    return addItem(defId, rarity: r, stats: rollGearStats(def.kind, r, def.swordType));
  }

  void equip(int uid) {
    final it = s.bag.firstWhere((i) => i.uid == uid);
    if (!it.isGear) return;
    s.equipped[it.def.kind.name] = uid;
    s.hp = math.min(s.hp, hpMaxEff);
  }

  void unequip(ItemKind k) {
    s.equipped.remove(k.name);
    s.hp = math.min(s.hp, hpMaxEff);
  }

  void salvage(int uid) {
    final it = s.bag.firstWhere((i) => i.uid == uid);
    if (!it.isGear) return;
    s.equipped.removeWhere((k, v) => v == uid);
    s.bag.remove(it);
    s.stones += salvageStones[it.rarity.index];
    s.hp = math.min(s.hp, hpMaxEff);
  }

  bool usePill(String defId) {
    if (count(defId) == 0) return false;
    if (defId == 'mending_pill') {
      if (s.injuries.isEmpty) return false;
      s.injuries.clear();
      removeItem(defId, 1);
      notice('heal', 'Meridians mended · all injuries cleared');
      return true;
    }
    return false;
  }

  void slotArt(int slot, String? artId) {
    if (slot >= openArtSlots) return;
    for (var i = 0; i < s.artSlots.length; i++) {
      if (s.artSlots[i] == artId) s.artSlots[i] = null;
    }
    s.artSlots[slot] = artId;
  }

  // ------------------------------------------------------------------ zones & boss
  bool get bossUnlocked => s.zoneWins[2] >= winsToClear;
  bool get bossReady => bossUnlocked && (!s.bossCleared || s.bossRespawn <= 0);

  bool challengeBoss() {
    if (!bossReady || s.activity != Activity.battle) return false;
    s.zone = 3;
    enemy = null;
    respawnTimer = 0.4;
    return true;
  }

  void setZone(int z) {
    if (z < 0 || z > 2) return;
    if (z > 0 && s.zoneWins[z - 1] < winsToClear) return;
    s.zone = z;
    enemy = null;
    respawnTimer = 0.4;
  }

  // ------------------------------------------------------------------ combat
  Enemy _makeEnemy(String id, bool boss) {
    final m = monsters[id]!;
    final a = archetypes[boss ? 'Boss' : m.archetype]!;
    final zm = map1.zones[math.min(s.zone, 2)].mult;
    return Enemy(m, boss, map1.baseHp * zm * a.hp, map1.baseAtk * zm * a.atk, map1.baseDef * zm * a.def, map1.baseSpd * a.spd);
  }

  void _spawn() {
    final autoBoss = s.zone == 2 && s.bossCleared && s.bossRespawn <= 0;
    if (s.zone == 3 || autoBoss) {
      s.zone = 3;
      enemy = _makeEnemy(map1.boss, true);
    } else {
      enemy = _makeEnemy(s.rng.pick(map1.zones[s.zone].roster), false);
    }
    fightTime = 0;
    enraged = false;
    poison.clear();
    playerGauge = s.rng.range(0, 300);
    enemy!.gauge = s.rng.range(0, 200);
    emit('spawn', {'enemy': enemy});
  }

  double _damage(double atk, double mult, double def, double elem, bool crit, double critMul) {
    final mitig = atk / (atk + def);
    final v = s.rng.range(0.95, 1.05);
    return math.max(1, atk * mult * mitig * elem * (crit ? critMul : 1) * v);
  }

  void _combat(double dt) {
    final e = enemy;
    if (e == null) {
      respawnTimer -= dt;
      if (respawnTimer <= 0) _spawn();
      return;
    }
    fightTime += dt;
    if (e.boss && !enraged && fightTime >= bossEnrageSeconds) {
      enraged = true;
      e.atk *= 1.5;
      e.spd *= 1.3;
      emit('enrage');
    }
    if (e.boss && fightTime >= bossTimeoutSeconds) {
      _lose('The Viper King outlasted you');
      return;
    }
    // poison on the player (A6: 2% max HP per second per stack)
    if (poison.isNotEmpty) {
      s.hp -= bossPoisonPct * hpMaxEff * poison.length * dt;
      for (var i = 0; i < poison.length; i++) {
        poison[i] -= dt;
      }
      poison.removeWhere((p) => p <= 0);
    }
    if (e.rootTime > 0) e.rootTime = math.max(0, e.rootTime - dt);

    playerGauge += spd;
    e.gauge += e.spd * (e.rootTime > 0 ? 0.75 : 1.0);

    if (playerGauge >= gaugeFull) {
      playerGauge -= gaugeFull;
      _playerAct(e);
      if (enemy == null) return;
    }
    if (e.gauge >= gaugeFull) {
      e.gauge -= gaugeFull;
      _enemyAct(e);
    }
    if (s.hp <= 0) {
      _lose('You were defeated');
      return;
    }
    if (s.hp < s.retreatPct * hpMaxEff) _retreat();
  }

  void _playerAct(Enemy e) {
    ArtDef? art;
    for (var i = 0; i < openArtSlots; i++) {
      final id = s.artSlots[i];
      if (id == null) continue;
      final a = arts[id]!;
      final cost = a.qiCost * s.qiMax;
      if ((s.artCd[id] ?? 0) <= 0 && s.qi >= cost && s.qi / s.qiMax >= s.qiFloor) {
        art = a;
        s.qi -= cost;
        s.artCd[id] = a.cooldown;
        break;
      }
    }
    final crit = s.rng.chance(crit_);
    final elem = art == null ? 1.0 : elementMod(art.element, e.def.element);
    var dmg = _damage(atk, (art?.mult ?? 1.0) * swordMult, e.def_, elem, crit, critDmg);
    if (e.shield > 0) {
      final absorbed = math.min(e.shield, dmg);
      e.shield -= absorbed;
      dmg -= absorbed;
    }
    e.hp -= dmg;
    if (art != null && art.rootChance > 0 && s.rng.chance(art.rootChance)) e.rootTime = 3.0;
    emit('hit', {'byPlayer': true, 'amount': dmg, 'crit': crit, 'art': art?.id, 'elem': elem, 'root': e.rootTime == 3.0});
    if (e.boss && !e.phase2 && e.hp > 0 && e.hp < e.hpMax * 0.5) {
      e.phase2 = true;
      e.shield = 0.15 * e.hpMax;
      e.spd *= 1.3;
      emit('phase2');
    }
    if (e.hp <= 0) _kill(e);
  }

  double get crit_ => crit;

  void _enemyAct(Enemy e) {
    final dodgeChance = e.boss ? dodge * 0.5 : dodge;
    if (e.rootTime <= 0 && s.rng.chance(dodgeChance)) {
      emit('hit', {'byPlayer': false, 'amount': 0.0, 'dodged': true});
      return;
    }
    final dmg = _damage(e.atk, 1.0, def, 1.0, false, 1.0);
    s.hp -= dmg;
    e.hits++;
    var poisoned = false;
    if (e.boss && e.hits % 3 == 0 && poison.length < bossPoisonMaxStacks) {
      poison.add(bossPoisonSeconds);
      poisoned = true;
    }
    emit('hit', {'byPlayer': false, 'amount': dmg, 'poison': poisoned});
  }

  void _kill(Enemy e) {
    enemy = null;
    respawnTimer = respawnDelay;
    poison.clear();
    s.kills++;
    s.consecutiveLosses = 0;
    final eff = offline ? offlineCombatEfficiency : 1.0;
    final zi = math.min(s.zone, 2);
    var stones = map1.stonesPerKill * map1.zones[zi].stones * (e.boss ? 20 : 1) * eff;
    s.stones += stones;
    final loot = <Map<String, dynamic>>[];
    void got(String id, int n, [Rarity r = Rarity.mortal]) => loot.add({'id': id, 'n': n, 'r': r.index});
    if (s.rng.chance(dropBeastCore * eff)) {
      addItem('beast_core_t1');
      got('beast_core_t1', 1);
    }
    if (s.rng.chance(dropMaterial * eff)) {
      final mats = map1.materials.keys.toList();
      final id = mats[s.rng.weighted(map1.materials.values.toList())];
      addItem(id);
      got(id, 1);
    }
    if (s.rng.chance((e.boss ? 0.6 : dropGear) * eff)) {
      final r = Rarity.values[s.rng.weighted(e.boss ? bossRarityWeights : dropRarityWeights)];
      String id;
      if (s.rng.chance(1 / 6) || e.boss && s.rng.chance(0.4)) {
        id = s.rng.chance(0.5) ? 'iron_jian' : 'bamboo_saber';
      } else {
        id = s.rng.pick(['hemp_robe', 'leather_bracers', 'cloth_boots']);
      }
      if (addGear(id, r) != null) got(id, 1, r);
    }
    emit('kill', {'enemy': e, 'stones': stones, 'loot': loot});

    if (e.boss) {
      // signature drops with bad-luck protection (A10)
      map1.bossSig.forEach((id, p) {
        final n = (s.pity[id] ?? 0) + 1;
        if (s.rng.chance(p) || n >= (2 / p).round()) {
          addItem(id);
          got(id, 1);
          s.pity[id] = 0;
        } else {
          s.pity[id] = n;
        }
      });
      if (!s.bossCleared) {
        s.bossCleared = true;
        s.stones += 100;
        s.jade += 50;
        addGear('iron_jian', Rarity.spirit);
        if (!s.knownArts.contains('vine_bind')) {
          s.knownArts.add('vine_bind');
          if (s.artSlots[0] == null) s.artSlots[0] = 'vine_bind';
        }
        if (!s.unlockedGrounds.contains(map1.unlockGround)) {
          s.unlockedGrounds.add(map1.unlockGround);
          s.meditateGround = map1.unlockGround;
        }
        notice('firstClear', 'Bamboo Viper King defeated! · Vine Bind learned · Bamboo Grove Hermitage unlocked');
      } else {
        notice('boss', 'Bamboo Viper King defeated');
      }
      emit('bossDefeated');
      s.bossRespawn = bossRespawnSeconds;
      s.zone = 2;
      return;
    }
    final z = s.zone;
    if (s.zoneWins[z] < winsToClear) {
      s.zoneWins[z]++;
      if (s.zoneWins[z] == winsToClear) {
        if (z < 2) {
          notice('zone', '${map1.zones[z].name} cleared · onward to ${map1.zones[z + 1].name}');
          s.zone = z + 1;
        } else {
          notice('bossUnlocked', 'Viper Hollow cleared · the Bamboo Viper King awakens');
        }
      }
    }
  }

  void _lose(String why) {
    enemy = null;
    poison.clear();
    s.hp = math.max(s.hp, 0);
    s.injuries.add(Injury(InjuryType.internalInjury, injuryStackSeconds));
    s.consecutiveLosses++;
    if (s.zone == 3) {
      s.zone = 2;
      notice('defeat', '$why · Internal Injury');
    } else if (s.zoneWins[s.zone] < winsToClear) {
      // A death or lost fight restarts the zone from its first fight (03-Combat-Maps A8).
      final lost = s.zoneWins[s.zone];
      s.zoneWins[s.zone] = 0;
      emit('zoneReset', {'zone': s.zone, 'lost': lost, 'name': map1.zones[s.zone].name});
      notice('defeat', '$why · ${map1.zones[s.zone].name} back to 0/$winsToClear');
    } else {
      notice('defeat', '$why · Internal Injury');
    }
    if (s.consecutiveLosses >= 3 && s.zone > 0) {
      s.zone--;
      s.consecutiveLosses = 0;
      notice('fallback', 'Your cultivation is insufficient · back to ${map1.zones[s.zone].name}');
    }
    _retreat();
  }

  void _retreat() {
    enemy = null;
    poison.clear();
    _retreats++;
    if (s.zone == 3) s.zone = 2;
    s.activity = Activity.train;
    s.routineReturnToBattle = s.autoRoutine;
    emit('retreat');
  }

  // ------------------------------------------------------------------ offline
  OfflineSummary simulateOffline(double seconds) {
    final capped = seconds > offlineCapSeconds;
    final secs = math.min(seconds, offlineCapSeconds);
    final qi0 = s.qiMax, hp0 = s.hpMax, st0 = s.stones, k0 = s.kills;
    final counts0 = {for (final it in s.bag) it.defId: count(it.defId)};
    _retreats = 0;
    _healed = 0;
    _actTime.clear();
    offline = true;
    var t = 0.0;
    while (t < secs) {
      step(combatTick);
      t += combatTick;
    }
    offline = false;
    events.removeWhere((e) => e.type != 'notice');
    final gained = <String, int>{};
    for (final it in s.bag) {
      final d = count(it.defId) - (counts0[it.defId] ?? 0);
      if (d > 0) gained[it.defId] = d;
    }
    // re-entering after offline can't carry an unfinished fight
    enemy = null;
    respawnTimer = 0.6;
    return OfflineSummary(secs, s.qiMax - qi0, s.hpMax - hp0, s.stones - st0, s.kills - k0, gained,
        Map.of(_actTime), _retreats, _healed, capped);
  }
}
