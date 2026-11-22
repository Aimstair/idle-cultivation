// Pets (content/09-Pets; boards F37 Pets, F38 Pet detail): unlocks and slots, passive bonuses
// (stage × levels × bond), the active pet's assist in battle (sim/combat.dart calls _petTick every
// fight tick, so the analytic offline sim's sampled fights include it), feeding and the stage caps,
// evolution, duplicates and Bond, eggs and the Incubator (real time, also beyond the offline cap),
// boss capture with pity. Rolls use GameState.frng.
part of '../sim.dart';

/// Pet runtime in the current fight (not saved; a reload starts a fresh fight).
class PetRt {
  Enemy? enemy;
  double t = 0; // seconds since the last assist
  int casts = 0;
  /// Healing done by the active pet since the counter was reset (the F11 / F37 readouts use the analytic rate).
  double healed = 0;
}

final _petRt = Expando<PetRt>('petRt');

/// One requirement row of the F38 Evolve card.
class EvolveReq {
  final String kind; // level | item | stones
  final String? item;
  final double have, need;
  const EvolveReq(this.kind, this.have, this.need, {this.item});
  bool get ok => have >= need;
}

extension SimPets on Sim {
  PetRt get petRt => _petRt[this] ??= PetRt();

  // ------------------------------------------------------------------ unlocks and slots
  /// Pets open at NS 1 (00-Registry §1), by the deepest realm ever reached (pets are kept through Rebirth).
  bool get petsUnlocked => _reachedRealm(petSlotRealm[0]);
  bool _reachedRealm(int realm) => s.bestLadder >= ladderPos(realm, 1);

  /// Slot 0 = active, 1-3 = passive slots (NS 1 · NS 1 · SF 1 · VB 1).
  bool petSlotOpen(int slot) => _reachedRealm(petSlotRealm[slot.clamp(0, 3)]);

  PetState? ownedPet(String id) => s.pets.pet(id);
  int get petsOwned => s.pets.owned.length;

  /// 'active' | 'passive' | 'rest'.
  String petRole(String id) => s.pets.active == id ? 'active' : s.pets.passive.contains(id) ? 'passive' : 'rest';

  PetState? get activePet => s.pets.active == null || !petsUnlocked ? null : ownedPet(s.pets.active!);
  PetDef? get activePetDef => activePet == null ? null : petDef(activePet!.id);
  Elem get petElement => activePetDef?.element ?? Elem.none;

  /// Moves [id] to the active slot, the first open passive slot ([slot] to pick one), or rest.
  bool setPetRole(String id, String role, {int? slot}) {
    if (!petsUnlocked || ownedPet(id) == null) return false;
    final p = s.pets;
    if (role == 'active') {
      if (p.active == id) return true;
      final i = p.passive.indexOf(id);
      if (i >= 0) p.passive[i] = p.active; // swap the old active pet into that slot
      p.active = id;
    } else if (role == 'passive') {
      if (p.passive.contains(id)) return true;
      var to = slot;
      if (to == null) {
        for (var i = 0; i < 3; i++) {
          if (petSlotOpen(i + 1) && p.passive[i] == null) {
            to = i;
            break;
          }
        }
        if (to == null) {
          for (var i = 2; i >= 0; i--) {
            if (petSlotOpen(i + 1)) {
              to = i;
              break;
            }
          }
        }
      }
      if (to == null || !petSlotOpen(to + 1)) return false;
      if (p.active == id) p.active = p.passive[to];
      p.passive[to] = id;
    } else {
      if (p.active == id) p.active = null;
      for (var i = 0; i < 3; i++) {
        if (p.passive[i] == id) p.passive[i] = null;
      }
    }
    emit('petRole', {'id': id, 'role': role});
    return true;
  }

  // ------------------------------------------------------------------ levels, stages, passives
  int petCap(PetState p) => petStageCap[(p.stage - 1).clamp(0, 2)];
  double petStageMultOf(PetState p) => petStageMult[(p.stage - 1).clamp(0, 2)];
  /// Levels gained within the current stage (passives grow +1% relative per level of the stage).
  int petStageLevels(PetState p) => p.level - (p.stage == 1 ? 0 : petStageCap[p.stage - 2]);

  /// The passive of [p]: stat -> share (base × stage × (1 + 1%/level in the stage) × (1 + 10%/Bond)).
  Map<String, double> petPassive(PetState p) {
    final d = petDef(p.id);
    if (d == null) return const {};
    final k = petStageMultOf(p) * (1 + petPassivePerLevel * petStageLevels(p)) * (1 + petBondPassive * p.bond) *
        (1 + gearTotals.petPct) * honourPetStatsMult; // Ten-Thousand Beast Scripture; Beast Tamer / Menagerie
    return {for (final e in d.passive.entries) e.key: e.value * k};
  }

  /// The pets whose passive applies: the active pet and the pets in open passive slots.
  Iterable<PetState> get _bonusPets sync* {
    if (!petsUnlocked || s.pets.owned.isEmpty) return;
    final a = activePet;
    if (a != null) yield a;
    for (var i = 0; i < 3; i++) {
      final id = s.pets.passive[i];
      if (id == null || !petSlotOpen(i + 1) || id == s.pets.active) continue;
      final p = ownedPet(id);
      if (p != null) yield p;
    }
  }

  /// Sum of a passive stat over the slotted pets (+0.05 = +5%).
  double petBonus(String stat) {
    if (s.pets.owned.isEmpty) return 0;
    var v = 0.0;
    for (final p in _bonusPets) {
      v += petPassive(p)[stat] ?? 0;
    }
    return v;
  }

  /// Multiplier for a rate or stat: 1 + bonus ("+5% all stats" counts for ATK, DEF, SPD, HP).
  double petMult(String stat) {
    if (s.pets.owned.isEmpty) return 1;
    final all = const {'atk', 'def', 'spd', 'hp'}.contains(stat) ? petBonus('all') : 0.0;
    return 1 + petBonus(stat) + all;
  }

  // ------------------------------------------------------------------ the assist
  /// Assist power = your ATK × (0.2 + 0.005 × pet level) × stage multiplier.
  double petAssistPower(PetState p) =>
      atk * (petAssistBase + petAssistPerLevel * p.level) * petStageMultOf(p) * (1 + gearTotals.petPct) * honourPetStatsMult;

  /// A healer's heal per cast as a share of Max HP (5% × stage), or 0.
  double petHealShare(PetState p) {
    final d = petDef(p.id)!;
    return d.assist.kind == 'heal' ? d.assist.pct * petStageMultOf(p) : 0;
  }

  /// Expected HP per minute a healer restores in battle (F37 role card, F11 "Pet heals ~X HP/min").
  double petHealPerMin(PetState p) {
    final d = petDef(p.id)!;
    if (d.assist.kind == 'heal') return petHealShare(p) * hpMaxEff * 60 / d.assist.every;
    if (d.assist.lifesteal > 0) return 0;
    return 0;
  }

  /// Called by _fightTick after the statuses and before the gauges (03-Combat-Maps A1: the pet acts
  /// after the player and before the enemies; its assist fires on its own cooldown).
  void _petTick(Enemy e, double dt) {
    final p = activePet;
    if (p == null) return;
    final d = petDef(p.id)!;
    final rt = petRt;
    rt.enemy = e; // the cooldown runs on across fights (fights are often shorter than it)
    // the pet's damage over time and Slow on the enemy (A6: Poison 2% max HP/s per stack; Slow halves the gauge)
    final pn = e.v['petPoisonN'] ?? 0;
    if (pn > 0) {
      if ((e.st['petPoison'] ?? 0) > 0) {
        e.hp -= 0.02 * e.hpMax * pn * dt;
      } else {
        e.v['petPoisonN'] = 0;
      }
    }
    if ((e.st['slow'] ?? 0) > 0 && !_paused(e.st) && (e.v['chan'] ?? 0) <= 0 && (e.v['sub'] ?? 0) <= 0) {
      e.gauge -= 0.5 * e.spd * ((e.st['root'] ?? 0) > 0 ? 0.75 : 1) * (enraged ? 1.3 : 1);
    }
    if (d.assist.every <= 0) return; // passive-only assists (revive: M3)
    rt.t += dt;
    if (rt.t < d.assist.every - 1e-9) return;
    rt.t -= d.assist.every;
    rt.casts++;
    final a = d.assist;
    final st = petStageMultOf(p);
    double dealt = 0;
    switch (a.kind) {
      case 'dmg':
        final power = petAssistPower(p);
        final adv = elemBeats[d.element] == e.def.element ? 1 + petElementBonus : 1.0;
        for (var i = 0; i < a.hits; i++) {
          final mitig = atk / (atk + e.def_ * petDefMult(e));
          final v = s.rng.range(0.95, 1.05);
          final dmg = math.max(minDamage, power * a.pct * mitig * adv * v);
          _hurtEnemy(e, dmg);
          dealt += dmg;
        }
        if (a.lifesteal > 0) s.hp = math.min(hpMaxEff, s.hp + a.lifesteal * dealt * healFactor);
      case 'heal':
        final before = s.hp;
        s.hp = math.min(hpMaxEff, s.hp + a.pct * st * hpMaxEff * healFactor);
        rt.healed += s.hp - before;
        if (a.cleanse) _petCleanse();
      case 'shield':
        cr.shield = math.max(cr.shield, a.pct * st * hpMaxEff);
        cr.pst['shield'] = petStatusSeconds['shield']!;
    }
    final status = a.status;
    if (status != null && s.rng.chance(a.statusChance)) {
      final secs = petStatusSeconds[status] ?? 3;
      switch (status) {
        case 'burn':
          e.st['burn'] = secs;
          e.v['burnN'] = math.min(3, (e.v['burnN'] ?? 0) + 1);
        case 'poison':
          e.st['petPoison'] = secs;
          e.v['petPoisonN'] = math.min(5, (e.v['petPoisonN'] ?? 0) + 1);
        case 'slow' || 'freeze' || 'root':
          e.st[status] = secs;
        case 'atkUp':
          cr.pst['petAtkUp'] = secs;
          cr.pst['petAtkUpV'] = a.pct * st;
        case 'defDown':
          e.st['petDefDown'] = secs;
          e.v['petDefDownV'] = a.pct * st;
      }
    }
    emit('petAssist', {'pet': p.id, 'kind': a.kind, 'amount': dealt, 'status': status});
  }

  /// War Roar: your ATK +15% × stage while it lasts (applied to your hits in _playerAct).
  double get petAtkMult => (cr.pst['petAtkUp'] ?? 0) > 0 ? 1 + (cr.pst['petAtkUpV'] ?? 0) : 1;

  /// Void Dust: the enemy's DEF −10% × stage while it lasts.
  double petDefMult(Enemy e) => (e.st['petDefDown'] ?? 0) > 0 ? math.max(0.1, 1 - (e.v['petDefDownV'] ?? 0)) : 1;

  void _petCleanse() {
    if (poison.isNotEmpty) {
      poison.removeAt(0);
    } else if (cr.burn.isNotEmpty) {
      cr.burn.removeAt(0);
    } else if (cr.bleed.isNotEmpty) {
      cr.bleed.removeAt(0);
    } else {
      for (final k in const ['stun', 'freeze', 'slow', 'armorBreak']) {
        if ((cr.pst[k] ?? 0) > 0) {
          cr.pst[k] = 0;
          return;
        }
      }
    }
  }

  // ------------------------------------------------------------------ feeding
  /// XP one unit of [food] gives [p]: pet food (+50% above the pet's tier), Beast Cores (25% of the
  /// same-tier food), pet pills (flat).
  double petFoodXp(PetState p, String food) {
    final d = petDef(p.id)!;
    if (food.startsWith('beast_core_t')) {
      final t = int.tryParse(food.substring(12)) ?? 1;
      return petFoodXpOfTier(t) * petCoreShare;
    }
    for (final f in petFoods) {
      if (f.id != food) continue;
      return f.xp * (f.tier > d.tier ? 1 + petFoodTierBonus : 1);
    }
    return 0;
  }

  bool petAtCap(PetState p) => p.level >= petCap(p);

  /// The XP that takes [p] to its stage cap.
  double petXpToCap(PetState p) {
    if (petAtCap(p)) return 0;
    var need = petXpToNext(p.level) - p.xp;
    for (var l = p.level + 1; l < petCap(p); l++) {
      need += petXpToNext(l);
    }
    return need;
  }

  /// Units of [food] it takes to reach the next level (F38 "Max"), at least 1, at most what you own.
  int petFeedMaxCount(PetState p, String food) {
    final xp = petFoodXp(p, food);
    if (xp <= 0 || petAtCap(p)) return 0;
    final need = petXpToNext(p.level) - p.xp;
    return math.max(1, math.min(count(food), (need / xp).ceil()));
  }

  /// The level [p] reaches after [xp] more (capped at the stage cap).
  int petLevelAfter(PetState p, double xp) {
    var l = p.level, into = p.xp + xp;
    while (l < petCap(p) && into >= petXpToNext(l)) {
      into -= petXpToNext(l);
      l++;
    }
    return l;
  }

  /// Feeds [n] of [food] to [id]. XP past the stage cap is lost; at the cap the pet must evolve first.
  bool feedPet(String id, String food, int n) {
    final p = ownedPet(id);
    if (p == null || n <= 0 || count(food) < n || petAtCap(p)) return false;
    final xp = petFoodXp(p, food);
    if (xp <= 0) return false;
    removeItem(food, n);
    _petGainXp(p, xp * n);
    emit('petFed', {'id': id, 'food': food, 'n': n, 'level': p.level});
    return true;
  }

  void _petGainXp(PetState p, double xp) {
    var into = p.xp + xp;
    while (p.level < petCap(p) && into >= petXpToNext(p.level)) {
      into -= petXpToNext(p.level);
      p.level++;
      emit('petLevelUp', {'id': p.id, 'level': p.level});
    }
    p.xp = p.level >= petCap(p) ? 0 : into;
  }

  // ------------------------------------------------------------------ evolution
  String petCoreFor(PetState p) {
    final d = petDef(p.id)!;
    return 'beast_core_t${math.min(petMaxCoreTier, d.tier + p.stage)}';
  }

  /// The F38 Evolve card: level, Beast Cores (tier + 1) ×20 and Spirit Stones (Stage 1 -> 2), or level,
  /// Beast Cores (tier + 2) ×40 and the signature material ×5 (Stage 2 -> 3). Empty at Stage 3.
  List<EvolveReq> petEvolveReqs(PetState p) {
    if (p.stage >= 3) return const [];
    final d = petDef(p.id)!;
    final core = petCoreFor(p);
    final reqs = [EvolveReq('level', p.level.toDouble(), petCap(p).toDouble()),
      EvolveReq('item', count(core).toDouble(), petEvolveCores[p.stage - 1].toDouble(), item: core)];
    if (p.stage == 1) {
      reqs.add(EvolveReq('stones', s.stones, petEvolveStones(d.tier)));
    } else {
      reqs.add(EvolveReq('item', count(d.sigItem).toDouble(), petSigCount.toDouble(), item: d.sigItem));
    }
    return reqs;
  }

  bool canEvolvePet(PetState p) => p.stage < 3 && petEvolveReqs(p).every((r) => r.ok);

  bool evolvePet(String id) {
    final p = ownedPet(id);
    if (p == null || !canEvolvePet(p)) return false;
    for (final r in petEvolveReqs(p)) {
      if (r.kind == 'item') removeItem(r.item!, r.need.round());
      if (r.kind == 'stones') s.stones -= r.need;
    }
    p.stage++;
    p.xp = 0;
    emit('petEvolved', {'id': id, 'stage': p.stage, 'name': petDef(id)!.name(p.stage)});
    notice('petEvolved', ct('n.petEvolved', '{pet} evolved', {'pet': petDef(id)!.name(p.stage)}),
        {'detail': ct('n.petEvolvedDetail', '{from} evolved into {to}', {'from': petDef(id)!.name(p.stage - 1), 'to': petDef(id)!.name(p.stage)})});
    return true;
  }

  // ------------------------------------------------------------------ getting pets
  /// A new pet (Stage 1, level 1) or a duplicate: +1 Bond (max 5), then 10 Beast Cores of its tier.
  /// Returns 'new' | 'bond' | 'cores'.
  String grantPet(String id) {
    final d = petDef(id)!;
    final have = ownedPet(id);
    String r;
    if (have == null) {
      s.pets.owned.add(PetState(id));
      if (s.pets.active == null && petsUnlocked) s.pets.active = id;
      r = 'new';
    } else if (have.bond < petBondMax) {
      have.bond++;
      r = 'bond';
    } else {
      final core = 'beast_core_t${d.tier}';
      if (items.containsKey(core)) addItem(core, count: petDuplicateCores);
      r = 'cores';
    }
    emit('petGained', {'id': id, 'how': r});
    notice('pet', r == 'new' ? ct('n.newPet', 'New pet: {pet}', {'pet': d.name(1)}) : r == 'bond' ? ct('n.petBond', '{pet} · Bond {n}', {'pet': d.name(1), 'n': have!.bond}) : '', {
      if (r == 'cores' && items.containsKey('beast_core_t${d.tier}')) 'gains': {'beast_core_t${d.tier}': petDuplicateCores},
      if (r == 'cores') 'detail': ct('n.petCores', '{pet} · +{n} Beast Cores', {'pet': d.name(1), 'n': petDuplicateCores}),
    });
    return r;
  }

  /// The F37 Evolve! tag: at the stage cap with every requirement met.
  bool petEvolveReady(PetState p) => canEvolvePet(p);

  // ------------------------------------------------------------------ eggs and the incubator
  /// Eggs in the bag, by tier.
  int eggsOwned() {
    var n = 0;
    for (var t = 1; t <= 9; t++) {
      n += count(eggId(t));
    }
    return n;
  }

  bool get incubatorFree => s.pets.incubator.length < incubatorSlots;

  /// Puts an egg of [tier] (the highest owned when null) in the Incubator: 1 h × tier, real time.
  bool incubate([int? tier]) {
    if (!petsUnlocked || !incubatorFree) return false;
    var t = tier;
    if (t == null) {
      for (var i = 9; i >= 1; i--) {
        if (count(eggId(i)) > 0) {
          t = i;
          break;
        }
      }
    }
    if (t == null || count(eggId(t)) <= 0) return false;
    removeItem(eggId(t), 1);
    s.pets.incubator.add(IncubatingEgg(t, petHatchSecondsPerTier * t));
    emit('eggIncubating', {'tier': t});
    return true;
  }

  /// The egg pool of a tier (09-Pets: Spirit Fox, Jade Rabbit, Iron-Back Turtle, Thunder Sparrow, Void
  /// Moth; Azure Dragon Hatchling only from D6 eggs): pets of that tier or lower, weighted by rarity.
  List<PetDef> eggPool(int tier) => [for (final p in pets) if (p.source == 'egg' && p.tier <= tier && p.m2) p];

  String _hatch(int tier) {
    final pool = eggPool(tier);
    final i = s.frng.weighted([for (final p in pool) petEggRarityWeight[p.rarity] ?? 1]);
    return pool[i].id;
  }

  /// Real time on the Incubator (online, offline and beyond the offline cap).
  void _incubatorTick(double dt) {
    final inc = s.pets.incubator;
    if (inc.isEmpty || dt <= 0) return;
    for (final e in inc) {
      e.left -= dt;
    }
    while (inc.isNotEmpty && inc.first.left <= 0) {
      final e = inc.removeAt(0);
      final id = _hatch(e.tier);
      emit('eggHatched', {'tier': e.tier, 'pet': id});
      grantPet(id);
    }
  }

  /// Speed-up on the Incubator: −30 min (rewarded ad, shared daily cap, or 10 Jade).
  bool speedUpIncubator({bool ad = false}) {
    if (s.pets.incubator.isEmpty) return false;
    if (!_paySpeedup(ad, 'incubator')) return false;
    _incubatorTick(fieldSpeedupSeconds);
    return true;
  }

  /// Pays a −30 min timer speed-up: an ad counts against the 'speedup' daily cap, Jade costs 10.
  bool _paySpeedup(bool ad, String why) {
    if (ad) {
      final left = adLeftToday('speedup');
      if (left != null && left <= 0) return false;
      _dinc('ad.speedup');
      emit('adGranted', {'placement': 'speedup', 'left': adLeftToday('speedup')});
      return true;
    }
    return spendJade(speedupJade, why);
  }

  // ------------------------------------------------------------------ capture (03-Combat-Maps A10)
  /// After each kill of a boss with a capture pet (pets unlocked): base chance, ×2 after the rarity's
  /// threshold, guaranteed at its cap. The counter is per pet (its boss), kept through Rebirth.
  void _petCapture(String bossId, List<Map<String, dynamic>> loot) {
    if (!petsUnlocked) return;
    final d = petOfBoss(bossId);
    if (d == null || !d.m2) return;
    final rule = captureRules[d.rarity]!;
    final n = (s.pets.pity[d.id] ?? 0) + 1;
    final chance = rule.chance * (n > rule.doubleAfter ? 2 : 1);
    if (n >= rule.guaranteedBy || s.frng.chance(chance)) {
      s.pets.pity[d.id] = 0;
      emit('petCaptured', {'id': d.id, 'boss': bossId});
      grantPet(d.id);
    } else {
      s.pets.pity[d.id] = n;
    }
  }

  /// The pity strip of F37: the capture pet whose counter is furthest along (current map's boss first).
  ({PetDef pet, int kills, CaptureRule rule})? get capturePityShown {
    PetDef? best;
    var bestShare = -1.0;
    final cur = petOfBoss(curMap.boss);
    for (final p in pets) {
      if (p.source != 'capture' || !p.m2) continue;
      final n = s.pets.pity[p.id] ?? 0;
      final share = n / captureRules[p.rarity]!.guaranteedBy + (identical(p, cur) ? 1e-6 : 0);
      if (n > 0 && share > bestShare) {
        bestShare = share;
        best = p;
      }
    }
    best ??= cur;
    if (best == null) return null;
    return (pet: best, kills: s.pets.pity[best.id] ?? 0, rule: captureRules[best.rarity]!);
  }
}

/// Test hooks for the private capture roll and the assist tick (test/core/pets_fields_test.dart).
extension SimPetsDebug on Sim {
  void debugPetCapture(String bossId, List<Map<String, dynamic>> loot) => _petCapture(bossId, loot);
  void debugPetTick(Enemy e, double dt) => _petTick(e, dt);
}
