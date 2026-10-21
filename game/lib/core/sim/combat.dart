// Action-gauge combat, loot, defeat and retreat (03-Combat-Maps A1-A12).
part of '../sim.dart';

extension SimCombat on Sim {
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
}
