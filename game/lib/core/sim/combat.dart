// Action-gauge combat (03-Combat-Maps A1-A8): damage, crits, dodge, pierce, Wu Xing, combat arts,
// status effects (A6), boss mechanics (Part B), Healing Pill auto-use (F11), map loot (A12) and the
// win / loss / retreat outcomes. Dungeon runs reuse the same fight step (sim/dungeon.dart).
part of '../sim.dart';

/// Combat runtime that is not saved (a reload starts a fresh fight).
class CombatRt {
  // gear totals cache (sim/gear.dart)
  int gearVersion = 0, gearTotalsKey = 0;
  GearTotals? gearTotals;
  // player statuses besides Sim.poison: stun, freeze, slow, armorBreak, defBuff, shield, storm (seconds left)
  final Map<String, double> pst = {};
  double shield = 0, defBuff = 0;
  double poisonPct = 0.02, burnPct = 0.03, stormPct = 0; // per-stack % of Max HP per second of the active source
  final List<double> burn = [], bleed = [];
  double bleedDps = 0;
  int chill = 0;
  double pillCd = 0;
  double bossCd = 0; // A8: 10 s between boss attempts after a loss
  double power = 0; // power point of the current enemy
  /// Seconds of the respawn gap owed to the next enemy's refill-boost compensation (Enemy.compOwed).
  double gapOwed = 0;
  int fightsHere = 0, winsHere = 0; // A9 auto-advance window (fights since arriving in the zone)
  DungeonRun? run;
  DungeonResult? lastRun;
  final Map<String, CombatEstimate> est = {};
  // recent readouts: damage taken in the last fights, for the retreat ETA
  double lastFightDmg = 0, lastFightTime = 0;
  /// Tuning hook for test/core/calibrate_test.dart: scales boss damage in estimates (1 = as shipped).
  double calibBossDmg = 1;
  /// Tuning hook for test/core/calibrate_m2_test.dart: estimates fight at this power point instead of the
  /// zone's or boss's own (the reference fights are scale-free, so M2 bosses calibrate at GC 9).
  double? calibPower;
  /// The current foe's cut to your healing (Demon General's Demonic Aura, BossMech.healCut).
  double healCut = 0;
  /// Heart Demon duel odds already simulated (sim/tribulation.dart _mirrorDuelOdds), by situation.
  final Map<String, double> duelOdds = {};
  /// The active pet's HP in this fight (09-Pets: 30% of yours, refilled at each fight; content/pets.dart).
  double petHp = 0;
}

enum FightResult { none, won, lost, timeout }

extension SimCombat on Sim {
  MapDef get curMap => maps[s.mapIdx.clamp(0, maps.length - 1)];

  // ------------------------------------------------------------------ enemies
  /// [field]: a zone monster of a map (Tempering-scaled damage, content/maps.dart monFieldK).
  Enemy makeEnemy(String id, double power, {double hpF = 1, double dmgF = 1, DungeonModifier? mod, Elem? surge, bool field = false}) {
    final m = monsters[id]!;
    final st = monsterStats(m, power, hpF: hpF, dmgF: dmgF, field: field);
    var atk = st.atk, def = st.def, spd = st.spd;
    if (mod != null) {
      if (mod.id != 'surge' || surge == m.element) atk *= mod.atk;
      def *= mod.def;
      spd *= mod.spd;
    }
    final e = Enemy(m, m.isBoss, st.hp, atk, def, spd)
      ..hitScale = st.hitScale
      ..regenComp = regenCompFor(m, power); // flat, not scaled by dungeon factors or modifiers
    final mech = m.mech;
    if (mech != null && mech.shieldStartPct > 0) e.shield = mech.shieldStartPct * e.hpMax;
    if (mech != null && mech.startAddsCount > 0) {
      // Kraken Matriarch's tentacles: they stand from the start and each blocks a share of the damage
      e.v['addHp1'] = mech.startAddsPct * e.hpMax;
      e.v['adds'] = e.v['addHp1']! * mech.startAddsCount;
    }
    return e;
  }

  /// Adds still standing (Kraken tentacles: pool HP ÷ one tentacle's HP).
  int _addsAlive(Enemy e) {
    final one = e.v['addHp1'] ?? 0, hp = e.v['adds'] ?? 0;
    return one > 0 && hp > 0 ? (hp / one).ceil() : (hp > 0 ? 1 : 0);
  }

  /// Summons still standing (Skeleton Disciples, Hopping Corpses, Ape Warriors, cubs).
  int _summonsAlive(Enemy e) => (e.v['sum'] ?? 0) > 0 ? (e.v['sum']! / (e.v['sumHp1'] ?? 1)).ceil() : 0;

  /// True once [e] is down; a boss with a revive (Corpse King) gets back up once at its revive share.
  bool _dead(Enemy e) {
    if (e.hp > 0) return false;
    final m = e.def.mech;
    if (m != null && m.reviveAt > 0 && e.v['revived'] == null) {
      e.v['revived'] = 1;
      e.hp = m.reviveAt * e.hpMax;
      emit('bossSkill', {'name': 'Revive'});
      return false;
    }
    return true;
  }

  void _clearFightStatus() {
    poison.clear();
    cr.burn.clear();
    cr.bleed.clear();
    cr.pst.clear();
    cr.shield = 0;
    cr.chill = 0;
    cr.healCut = 0;
  }

  void _startFight(Enemy e, double power) {
    enemy = e;
    cr.power = power;
    cr.healCut = e.def.mech?.healCut ?? 0;
    fightTime = 0;
    enraged = false;
    cr.lastFightDmg = 0;
    playerGauge = s.rng.range(0, 300);
    e.gauge = s.rng.range(0, 200);
    e.compOwed = cr.gapOwed; // the boosted regen of the gap before this fight is owed too
    cr.petHp = activePet == null ? 0 : petHpShare * hpMaxEff; // the pet returns at each fight
    cr.gapOwed = 0;
    emit('spawn', {'enemy': e});
  }

  void _spawn() {
    final m = curMap;
    if (s.zone > 3 || s.zone < 0) s.zone = 0;
    final wins = s.zoneWins;
    final bossOpen = wins[2] >= winsToClear;
    final farmBoss = s.zone == 2 && s.bossCleared && s.bossRespawn <= 0; // A10: Boss Farm auto-fights the respawn
    final autoFirst = !s.farmMode && s.zone == 2 && bossOpen && !s.bossCleared && cr.bossCd <= 0 && powerCheck(s.mapIdx) >= powerGreen;
    _clearFightStatus();
    if (s.zone == 3 || farmBoss || autoFirst) {
      if (!bossOpen) {
        s.zone = 2;
      } else {
        s.zone = 3;
        _startFight(makeEnemy(m.boss, m.bossPower), m.bossPower);
        return;
      }
    }
    final z = m.zones[s.zone];
    _startFight(makeEnemy(s.rng.pick(z.roster), z.power, field: true), z.power);
  }

  // ------------------------------------------------------------------ damage
  double _damage(double atk, double mult, double def, double elem, bool crit, double critMul, {double pierce = 0}) {
    final mitig = atk / (atk + def * (1 - pierce));
    final v = s.rng.range(0.95, 1.05);
    return math.max(minDamage, atk * mult * mitig * elem * (crit ? critMul : 1) * v);
  }

  double get _playerDefNow {
    var d = def * (1 + cr.defBuff * ((cr.pst['defBuff'] ?? 0) > 0 ? 1 : 0));
    if ((cr.pst['armorBreak'] ?? 0) > 0) d *= 0.7; // A6 Armor Break −30% DEF
    return d;
  }

  bool _paused(Map<String, double> st) => (st['stun'] ?? 0) > 0 || (st['freeze'] ?? 0) > 0;

  // ------------------------------------------------------------------ the map fight loop
  void _combat(double dt) {
    cr.pillCd = math.max(0, cr.pillCd - dt);
    cr.bossCd = math.max(0, cr.bossCd - dt);
    if (cr.run != null) {
      _dungeonTick(dt);
      return;
    }
    _bossTimerTick(dt);
    final e = enemy;
    if (e == null) {
      if (s.hp < hpMaxEff) cr.gapOwed += dt;
      respawnTimer -= dt;
      if (respawnTimer <= 0) _spawn();
      return;
    }
    switch (_fightTick(e, dt)) {
      case FightResult.won:
        _onMapWin(e);
      case FightResult.lost:
        _lose(e.boss ? ct('why.defeatedBy', '{name} defeated you', {'name': e.def.name}) : ct('why.defeated', 'You were defeated'));
      case FightResult.timeout:
        _lose(ct('why.outlasted', '{name} outlasted you', {'name': e.def.name}));
      case FightResult.none:
        if (s.hp < s.retreatPct * hpMaxEff) _retreat();
    }
  }

  /// One combat tick of the current fight. Pure fight logic: no zone, loot or retreat handling.
  FightResult _fightTick(Enemy e, double dt) {
    fightTime += dt;
    if (s.hp < hpMaxEff) e.compOwed += dt; // refill-boost compensation (content/maps.dart regenCompPerSecond)
    final mech = e.def.mech;
    if (e.boss && !enraged && fightTime >= bossEnrageSeconds) _enrage(e);
    if (e.boss && fightTime >= bossTimeoutSeconds) return FightResult.timeout;

    // damage over time on both sides
    _playerDots(dt);
    _enemyDots(e, dt);
    if (_dead(e)) return FightResult.won;
    if (s.hp <= 0) return FightResult.lost;
    _tickStatus(e, dt);
    if (mech != null) _bossTick(e, mech, dt);
    if (s.hp <= 0) return FightResult.lost;
    _autoPill();
    if (trib == null && (cr.pst['petGone'] ?? 0) <= 0 && (cr.pst['petKO'] ?? 0) <= 0) _petTick(e, dt); // the pet's assist (knocked out: none) (sim/pets.dart); never in a tribulation; the Leviathan can swallow it
    if (_dead(e)) return FightResult.won;

    // A1 gauges: Stun/Freeze pause, Slow halves, Root −25%
    if (!_paused(cr.pst)) playerGauge += spd * ((cr.pst['slow'] ?? 0) > 0 ? 0.5 : 1);
    final busy = (e.v['chan'] ?? 0) > 0 || (e.v['sub'] ?? 0) > 0;
    if (!_paused(e.st) && !busy) e.gauge += e.spd * ((e.st['root'] ?? 0) > 0 ? 0.75 : 1) * (enraged ? 1.3 : 1);

    if (playerGauge >= gaugeFull) {
      playerGauge -= gaugeFull;
      _playerAct(e);
      if (_dead(e)) return FightResult.won;
    }
    if (e.gauge >= gaugeFull) {
      e.gauge -= gaugeFull;
      _enemyAct(e);
    }
    if (s.hp <= 0) return FightResult.lost;
    return FightResult.none;
  }

  void _enrage(Enemy e) {
    enraged = true; // A6 Enrage: +50% ATK (in _enemyAct) and +30% SPD (in the gauge)
    emit('enrage');
  }

  void _playerDots(double dt) {
    final mx = hpMaxEff;
    var dmg = 0.0;
    if (poison.isNotEmpty) {
      dmg += cr.poisonPct * mx * poison.length * dt;
      for (var i = 0; i < poison.length; i++) {
        poison[i] -= dt;
      }
      poison.removeWhere((p) => p <= 0);
    }
    if (cr.burn.isNotEmpty) {
      dmg += cr.burnPct * mx * cr.burn.length * dt;
      for (var i = 0; i < cr.burn.length; i++) {
        cr.burn[i] -= dt;
      }
      cr.burn.removeWhere((p) => p <= 0);
    }
    if (cr.bleed.isNotEmpty) {
      dmg += cr.bleedDps * cr.bleed.length * dt;
      for (var i = 0; i < cr.bleed.length; i++) {
        cr.bleed[i] -= dt;
      }
      cr.bleed.removeWhere((p) => p <= 0);
    }
    if ((cr.pst['storm'] ?? 0) > 0) dmg += cr.stormPct * mx * dt;
    if (dmg > 0) {
      s.hp -= dmg;
      cr.lastFightDmg += dmg;
    }
  }

  void _enemyDots(Enemy e, double dt) {
    var dmg = 0.0;
    if ((e.st['burn'] ?? 0) > 0) dmg += 0.03 * e.hpMax * (e.v['burnN'] ?? 0) * dt; // A6 Burn: 3% max HP/s per stack
    if ((e.st['pmist'] ?? 0) > 0) dmg += (e.v['pmistDps'] ?? 0) * dt; // Poison Mist: 4% ATK/s
    if ((e.st['bleed'] ?? 0) > 0) dmg += (e.v['bleedDps'] ?? 0) * dt; // Thorn Storm: Bleed 4% ATK/s
    if (dmg > 0) e.hp -= dmg;
  }

  void _tickStatus(Enemy e, double dt) {
    for (final k in e.st.keys.toList()) {
      e.st[k] = math.max(0, e.st[k]! - dt);
    }
    if ((e.st['burn'] ?? 0) <= 0) e.v['burnN'] = 0;
    for (final k in cr.pst.keys.toList()) {
      cr.pst[k] = math.max(0, cr.pst[k]! - dt);
    }
    if ((cr.pst['shield'] ?? 0) <= 0) cr.shield = 0;
  }

  /// Healing Pill auto-use in battle below the F11 threshold (default 40% HP), one per second.
  void _autoPill() {
    if (cr.pillCd > 0 || s.hp >= s.healPillPct * hpMaxEff) return;
    for (final id in const ['healing_pill', 'greater_healing_pill']) {
      if (count(id) > 0 && usePill(id)) {
        cr.pillCd = 1.0;
        return;
      }
    }
  }

  // ------------------------------------------------------------------ the player's turn
  ArtDef? _pickArt(Enemy e) {
    final mx = s.qiMax;
    for (var i = 0; i < openArtSlots; i++) {
      final id = s.artSlots[i];
      if (id == null) continue;
      final mode = i < s.artModes.length ? s.artModes[i] : artModeAuto;
      if (mode == artModeOff || (mode == artModeBoss && !e.boss && e.def.rank != 'miniboss')) continue;
      final a = arts[id];
      if (a == null || (s.artCd[id] ?? 0) > 0) continue;
      final cost = artCost(a) * mx;
      if (s.qi < cost || (mx > 0 && (s.qi - cost) / mx < s.qiFloor - 1e-9)) continue; // A5 Qi floor
      if (a.effect == 'heal' && s.hp > 0.8 * hpMaxEff) continue; // heals wait for missing HP
      if (a.effect == 'shield' && cr.shield > 0) continue;
      if (a.effect == 'defBuff' && (cr.pst['defBuff'] ?? 0) > 0) continue;
      if (a.effect == 'poison' && (e.st['pmist'] ?? 0) > 0) continue;
      s.qi -= cost;
      s.artCd[id] = artCooldown(a);
      return a;
    }
    return null;
  }

  void _playerAct(Enemy e) {
    final art = _pickArt(e);
    final t = gearTotals;
    if (art != null && art.effect == 'hpCost') s.hp = math.max(1.0, s.hp * (1 - art.value)); // Demon Flame: 10% of current HP
    if (art != null && art.support) {
      final p = artPower(art);
      switch (art.effect) {
        case 'heal':
          s.hp = math.min(hpMaxEff, s.hp + art.value * p * hpMaxEff * healFactor);
        case 'shield':
          cr.shield = art.value * p * hpMaxEff;
          cr.pst['shield'] = art.duration;
          if (tauntArts.contains(art.id)) cr.pst['taunt'] = tauntSeconds; // Earth Wall: enemies must strike you
        case 'defBuff':
          cr.defBuff = art.value * p;
          cr.pst['defBuff'] = art.duration;
      }
      emit('hit', {'byPlayer': true, 'amount': 0.0, 'crit': false, 'art': art.id, 'elem': 1.0, 'support': art.effect});
      return;
    }
    if (art != null && art.effect == 'poison') {
      e.st['pmist'] = art.duration;
      e.v['pmistDps'] = art.value * artPower(art) * atk;
      emit('hit', {'byPlayer': true, 'amount': 0.0, 'crit': false, 'art': art.id, 'elem': 1.0, 'status': 'poison'});
      return;
    }
    if ((e.v['sub'] ?? 0) > 0 || (art == null && (e.v['fly'] ?? 0) > 0)) {
      // Lake Serpent submerged / Sand Wyrm burrowed: untargetable; Golden Roc in flight: only arts reach it
      emit('hit', {'byPlayer': true, 'amount': 0.0, 'miss': true, 'art': art?.id});
      return;
    }
    final mech = e.def.mech;
    if (mech != null && mech.p2Images > 0 && (e.v['img'] ?? 0) > 0 && s.rng.chance(1 - 1 / mech.p2Images)) {
      // Void Weaver's images (phase 2): the blow strikes an image until auto-targeting finds the real one
      emit('hit', {'byPlayer': true, 'amount': 0.0, 'miss': true, 'art': art?.id});
      return;
    }
    final eDodge = mech == null ? 0.0 : mech.dodge + (e.phase2 ? mech.p2Dodge : 0); // Sand Wyrm's sandstorm in phase 2
    if (eDodge > 0 && (e.st['root'] ?? 0) <= 0 && s.rng.chance(eDodge)) {
      emit('hit', {'byPlayer': true, 'amount': 0.0, 'dodged': true, 'art': art?.id});
      return;
    }
    final element = art?.element ?? methodElement;
    var mult = (art == null ? 1.0 : art.mult * art.hits * artPower(art)) * damageMult; // multi-hit arts as one blow
    if (art?.id == 'flying_sword' && t.swordType == 'flying') mult *= 1 + flyingArtBonus; // 05-Equipment: Flying Sword art +30%
    var elem = elementMod(element, e.def.element) + (t.elemPct[element] ?? 0) + (element == Elem.fire ? mealBonus('fire') : 0); // Lava Crab Hotpot
    if (element != Elem.none) elem += honourBonus('elemDmg'); // Five Phases: +2% damage of an elemental blow (achievement)
    if (art != null && (generates(methodElement, art.element) || generates(petElement, art.element))) mult *= 1 + generateBonus; // A4: method or active pet
    mult *= petAtkMult; // War Roar (sim/pets.dart)
    if (schoolActive) mult *= 1 + schoolBonus;
    if (e.boss) mult *= 1 + honourBonus('bossDmg'); // Boss Hunter / Bane of Beasts / Heaven's Executioner
    final frozen = (e.st['freeze'] ?? 0) > 0;
    if (frozen) mult *= 1.2 * (t.legendary == 'frost_qilin_horn_blade' ? 1.2 : 1); // A6 Freeze: next hit +20%
    final isCrit = s.rng.chance(crit);
    final defNow = e.def_ * (e.phase2 ? (mech?.p2DefMult ?? 1) : 1) * petDefMult(e); // Void Dust
    final pierce = math.min(0.8, gearPierce + (e.shield > 0 ? (mech?.shieldPierce ?? 0) : 0) + (art?.effect == 'pierce' ? art!.value : 0)); // Void Collapse
    var dmg = _damage(atk, mult, defNow, elem, isCrit, critDmg, pierce: pierce);
    if (t.swordType == 'twin' && s.rng.chance(0.25)) dmg *= 1.5; // Twin Swords: extra hit for 50%
    if (t.swordType == 'flying') dmg += math.min(flyingQiShare * s.qiMax, flyingBonusCap * dmg); // Flying Sword: +2% Max Qi (capped)
    _hurtEnemy(e, dmg);
    if (art != null && isSwordSaintsIntent(t.legendary) && e.hp > 0) {
      // Sword Saint's Last Intent: every combat art cast also fires a sword strike for 100% ATK
      final strike = _damage(atk, damageMult, defNow, elem, false, 1.0, pierce: pierce);
      _hurtEnemy(e, strike);
      dmg += strike;
    }
    String? status;
    if (art != null && art.effect != null && s.rng.chance(art.chance)) status = _applyArtStatus(e, art);
    if (art != null && art.effect == 'refund') s.qi = math.min(s.qiMax, s.qi + art.value * s.qiMax); // Star Sea Torrent
    if (t.legendary == 'frost_qilin_horn_blade' && s.rng.chance(0.10)) {
      e.st['freeze'] = 1.5;
      status ??= 'freeze';
    }
    emit('hit', {'byPlayer': true, 'amount': dmg, 'crit': isCrit, 'art': art?.id, 'elem': elem, 'root': status == 'root', 'status': status});
    if (mech != null) _bossHpTriggers(e, mech);
  }

  /// Player damage goes to the boss's adds/summons first, then its shield, then its HP.
  void _hurtEnemy(Enemy e, double dmg) {
    final mech = e.def.mech;
    for (final pool in const ['adds', 'sum']) {
      final hp = e.v[pool] ?? 0;
      if (hp > 0) {
        // the damage reduction counts the adds standing when the blow lands (Kraken: 25% per tentacle)
        final dr = pool == 'adds' ? math.min(0.9, (mech?.addsDr ?? 0) + (mech?.addsDrEach ?? 0) * _addsAlive(e)) : 0.0;
        final took = math.min(hp, dmg);
        e.v[pool] = hp - took;
        dmg -= took;
        if (e.v[pool]! <= 0) {
          emit(pool == 'adds' ? 'addsDown' : 'summonsDown');
          if (pool == 'sum' && (mech?.stacksClearOnSummonsDown ?? false) && (e.v['stk'] ?? 0) > 0) {
            e.v['stk'] = 0; // Ape Sovereign: killing the Ape Warriors removes the Chest Beat stacks
            emit('bossSkill', {'name': 'Stacks broken'});
          }
        }
        if (pool == 'adds' && dmg > 0) dmg *= 1 - dr;
      }
    }
    if (e.shield > 0) {
      final absorbed = math.min(e.shield, dmg);
      e.shield -= absorbed;
      dmg -= absorbed;
      if (e.shield <= 0) emit('shieldBroken');
    }
    e.hp -= dmg;
  }

  String? _applyArtStatus(Enemy e, ArtDef a) {
    switch (a.effect) {
      case 'root':
        e.st['root'] = a.duration;
        return 'root';
      case 'stun':
        if (e.boss || e.def.rank == 'miniboss') {
          if ((e.st['stunImmune'] ?? 0) > 0) return null;
          e.st['stun'] = 0.5; // bosses: 0.5 s, then 5 s immunity
          e.st['stunImmune'] = 5.5;
        } else {
          e.st['stun'] = a.duration;
        }
        if ((e.v['chan'] ?? 0) > 0) {
          e.v['chan'] = 0; // Frost Qilin's Absolute Zero is interrupted by a Stun
          emit('interrupt', {'skill': 'Absolute Zero'});
        }
        return 'stun';
      case 'freeze':
        e.st['freeze'] = a.duration;
        return 'freeze';
      case 'burn':
        e.st['burn'] = a.duration;
        e.v['burnN'] = math.min(3, (e.v['burnN'] ?? 0) + 1); // A6 Burn stacks up to 3
        return 'burn';
      case 'bleed':
        e.st['bleed'] = a.duration;
        e.v['bleedDps'] = a.value * artPower(a) * atk;
        return 'bleed';
      case 'pushback':
        e.gauge = math.max(0, e.gauge - a.value * gaugeFull); // Tidal Wave: the action bar -20%
        return null;
    }
    return null;
  }

  // ------------------------------------------------------------------ the enemy's turn
  /// M2 boss ATK factors: Chest Beat stacks, Blood Pact growth, Maternal Fury per cub alive (phase 2).
  double _bossAtkMult(Enemy e) {
    final m = e.def.mech;
    if (m == null) return 1;
    var f = 1 + m.stackAtk * (e.v['stk'] ?? 0) + (e.v['grow'] ?? 0);
    if (m.summonAtkEach > 0 && e.phase2) f += m.summonAtkEach * _summonsAlive(e);
    return f;
  }

  double _enemyHit(Enemy e, double mult) {
    final atkNow = e.atk * (enraged ? 1.5 : 1) * _bossAtkMult(e);
    var d = _damage(atkNow, mult, _playerDefNow, 1.0, false, 1.0);
    if (e.hitScale != 1) d = math.max(minDamage, d * e.hitScale); // field monsters (A2: minimum damage 1, x the unit)
    if ((cr.pst['freeze'] ?? 0) > 0) d *= 1.2; // frozen: next hit taken +20%
    // Golden Body element resist, Golden Bell Cover (sim/body.dart), Viper's Bane +1% Wood resist (sim/honours.dart)
    return d * (1 - bodyElemResist) * (1 - honourElemResist(e.def.element)) * damageTakenMult;
  }

  void _takeDamage(double d) {
    if (cr.shield > 0) {
      final a = math.min(cr.shield, d);
      cr.shield -= a;
      d -= a;
    }
    s.hp -= d;
    cr.lastFightDmg += d;
  }

  void _enemyAct(Enemy e) {
    final mech = e.def.mech;
    final dodgeChance = e.boss ? dodge * 0.5 : dodge; // A3: bosses ignore 50% of your Dodge
    if (!_paused(cr.pst) && s.rng.chance(dodgeChance)) {
      emit('hit', {'byPlayer': false, 'amount': 0.0, 'dodged': true});
      return;
    }
    // the active pet can be struck instead (09-Pets), unless you taunt (Earth Wall) or it is out of the fight
    if (trib == null && cr.petHp > 0 && activePet != null && (cr.pst['petGone'] ?? 0) <= 0 && (cr.pst['taunt'] ?? 0) <= 0 &&
        s.rng.chance(petTargetChance)) {
      final pd = _enemyHit(e, 1.0);
      cr.petHp -= pd;
      e.hits++;
      if (cr.petHp <= 0) cr.pst['petKO'] = 1e9; // out until the next fight
      emit('petHit', {'amount': pd, 'ko': cr.petHp <= 0});
      return;
    }
    // the refill-boost compensation owed since its last landed hit, flat (after DEF and the minimum)
    var dmg = _enemyHit(e, 1.0) + e.regenComp * e.compOwed;
    e.compOwed = 0;
    // Fallen Elder's Skeleton Disciples strike alongside him
    final sumN = _summonsAlive(e);
    if (sumN > 0) dmg += sumN * (e.v['sumDmg'] ?? 0);
    // Void Golem split: the second golem strikes alongside while it stands
    if (mech != null && mech.p2SplitHp > 0 && (e.v['adds'] ?? 0) > 0) dmg += _enemyHit(e, 1.0);
    _takeDamage(dmg);
    e.hits++;
    String? status;
    var poisoned = false;
    if (mech != null) {
      if (mech.openingArmorBreak && e.hits == 1) {
        cr.pst['armorBreak'] = 4;
        status = 'armorBreak';
      }
      if (mech.poisonEveryHits > 0 && e.hits % mech.poisonEveryHits == 0 && poison.length < mech.dotMaxStacks) {
        cr.poisonPct = mech.dotPct;
        poison.add(mech.dotSeconds);
        poisoned = true;
      }
      if (mech.p2BurnOnHit && e.phase2 && cr.burn.length < mech.dotMaxStacks) {
        cr.burnPct = mech.dotPct;
        cr.burn.add(mech.dotSeconds);
        status = 'burn';
      }
      if (mech.chillFreezeAt > 0) {
        cr.chill++;
        if (cr.chill >= mech.chillFreezeAt) {
          cr.chill = 0;
          cr.pst['freeze'] = 1.5;
          status = 'freeze';
        }
      }
      if (mech.p2LifeDrain && e.phase2 && (e.v['sum'] ?? 0) > 0) e.hp = math.min(e.hpMax, e.hp + 0.5 * dmg);
    }
    emit('hit', {'byPlayer': false, 'amount': dmg, 'poison': poisoned, 'status': status});
  }

  // ------------------------------------------------------------------ bosses
  void _bossTick(Enemy e, BossMech m, double dt) {
    if (m.specialEvery > 0) {
      e.v['spec'] = (e.v['spec'] ?? 0) + dt;
      if (e.v['spec']! >= m.specialEvery && !_paused(e.st)) {
        e.v['spec'] = 0;
        _takeDamage(_enemyHit(e, m.specialMult));
        switch (m.specialStatus) {
          case 'slow':
            cr.pst['slow'] = 3;
          case 'stun':
            cr.pst['stun'] = 1;
          case 'bleed':
            if (cr.bleed.length < 5) cr.bleed.add(5);
            cr.bleedDps = 0.04 * e.atk; // A6 Bleed: 4% of the attacker's ATK per second
          case 'armorBreak':
            cr.pst['armorBreak'] = 4;
          case 'burn':
            if (cr.burn.length < m.dotMaxStacks) {
              cr.burnPct = m.dotPct;
              cr.burn.add(m.dotSeconds);
            }
        }
        if (m.specialHeal > 0) e.hp = math.min(e.hpMax, e.hp + m.specialHeal * e.hpMax); // Leviathan's Devour
        emit('bossSkill', {'name': m.specialNameEn, 'status': m.specialStatus}); // English: the app looks it up (mech.<name>)
      }
    }
    _bossTickM2(e, m, dt);
    if (m.summon != null && m.summonEvery > 0 && (!m.summonP2Only || e.phase2)) {
      e.v['sumT'] = (e.v['sumT'] ?? 0) + dt;
      if (e.v['sumT']! >= m.summonEvery) {
        e.v['sumT'] = 0;
        // summons are lesser copies: half the HP and a quarter of the damage of a zone Skeleton Disciple (derived)
        final sk = monsterStats(monsters[m.summon]!, cr.power, hpF: 0.5);
        e.v['sumHp1'] = sk.hp;
        e.v['sum'] = sk.hp * m.summonCount;
        e.v['sumDmg'] = sk.atk * sk.atk / (sk.atk + _playerDefNow) * 0.25;
        emit('bossSkill', {'name': 'Summon', 'count': m.summonCount});
      }
    }
    if (m.auraEvery > 0) {
      e.v['aura'] = (e.v['aura'] ?? 0) + dt;
      if (e.v['aura']! >= m.auraEvery) {
        e.v['aura'] = 0;
        if (m.auraStatus == 'burn') {
          if (cr.burn.length < m.dotMaxStacks) {
            cr.burnPct = m.dotPct; // Salamander Lord's Burn aura
            cr.burn.add(m.dotSeconds);
          }
        } else if (poison.length < m.dotMaxStacks) {
          cr.poisonPct = m.dotPct;
          poison.add(m.dotSeconds);
        }
      }
    }
    if ((e.v['sub'] ?? 0) > 0) {
      e.v['sub'] = e.v['sub']! - dt;
      if (e.v['sub']! <= 0 && !m.teleport) {
        // emerges with Freeze (Lake Serpent) or an AoE Stun (Sand Wyrm)
        final st = m.emergeStatus ?? 'freeze';
        cr.pst[st] = st == 'stun' ? 1.0 : 1.5;
        emit('bossSkill', {'name': 'Emerge', 'status': st});
      }
    }
    if (m.channelSeconds > 0 && e.phase2) {
      if ((e.v['chan'] ?? 0) > 0) {
        e.v['chan'] = e.v['chan']! - dt;
        if (e.v['chan']! <= 0) {
          _takeDamage(_enemyHit(e, m.channelMult));
          emit('bossSkill', {'name': 'Absolute Zero'});
        }
      } else {
        e.v['chanT'] = (e.v['chanT'] ?? 0) + dt;
        if (e.v['chanT']! >= m.channelEvery) {
          e.v['chanT'] = 0;
          e.v['chan'] = m.channelSeconds;
          emit('bossChannel', {'name': 'Absolute Zero', 'seconds': m.channelSeconds});
        }
      }
    }
  }

  /// The timed mechanics of the M2 bosses (content/monsters_m2.dart).
  void _bossTickM2(Enemy e, BossMech m, double dt) {
    double tick(String k) => e.v[k] = (e.v[k] ?? 0) + dt;
    if (m.burrowEvery > 0 && (e.v['sub'] ?? 0) <= 0 && tick('bur') >= m.burrowEvery) {
      e.v['bur'] = 0; // Sand Wyrm burrows: untargetable, then surfaces with an AoE Stun (Void Weaver: a blink)
      e.v['sub'] = m.burrowSeconds;
      if (m.teleport && e.phase2 && m.p2Images > 0) e.v['img'] = m.burrowSeconds + m.imageSeek; // the images shuffle
      emit('bossSkill', {'name': m.teleport ? 'Teleport' : 'Burrow'});
    }
    if ((e.v['img'] ?? 0) > 0) e.v['img'] = math.max(0, e.v['img']! - dt);
    if (m.flowerEvery > 0) {
      // Herb King: a flower blooms every 10 s (they take your blows first); he heals while any lives
      if (tick('flwT') >= m.flowerEvery) {
        e.v['flwT'] = 0;
        final one = m.flowerHp * e.hpMax;
        e.v['sumHp1'] = one;
        e.v['sumDmg'] = 0; // flowers don't strike
        e.v['sum'] = math.min((e.v['sum'] ?? 0) + one, one * m.flowerMax);
        emit('bossSkill', {'name': 'Bloom'});
      }
      if ((e.v['sum'] ?? 0) > 0) e.hp = math.min(e.hpMax, e.hp + m.flowerHeal * e.hpMax * dt);
    }
    if (m.p2PoisonStacks > 0 && e.phase2 && tick('spore') >= m.p2PoisonEvery) {
      e.v['spore'] = 0; // the Spore Cloud lingers: Poison topped back up to its stacks
      _sporeCloud(m);
    }
    if (m.swapBuffsAt > 0 && e.v['swapped'] == null && fightTime >= m.swapBuffsAt && !_paused(e.st)) {
      // Void Weaver swaps your buffs for debuffs once: shield and DEF buffs turn into Armor Break and Slow
      e.v['swapped'] = 1;
      final had = cr.shield > 0 || (cr.pst['defBuff'] ?? 0) > 0;
      cr.shield = 0;
      cr.defBuff = 0;
      for (final k in const ['shield', 'defBuff', 'taunt']) {
        cr.pst.remove(k);
      }
      cr.pst['armorBreak'] = had ? 6 : 4;
      cr.pst['slow'] = had ? 4 : 2;
      emit('bossSkill', {'name': 'Void Swap', 'status': 'armorBreak'});
    }
    if ((e.v['fly'] ?? 0) > 0) e.v['fly'] = math.max(0, e.v['fly']! - dt);
    if (m.shieldEvery > 0 && tick('shT') >= m.shieldEvery) {
      e.v['shT'] = 0; // Molten Shell
      e.shield = math.max(e.shield, m.shieldEveryPct * e.hpMax);
      emit('bossSkill', {'name': 'Molten Shell', 'status': 'shield'});
    }
    if (m.stackEvery > 0 && tick('stkT') >= m.stackEvery) {
      e.v['stkT'] = 0; // Chest Beat
      if ((e.v['stk'] ?? 0) < m.stackMax) {
        e.v['stk'] = (e.v['stk'] ?? 0) + 1;
        emit('bossSkill', {'name': 'Chest Beat', 'stacks': e.v['stk']});
      }
    }
    if (m.pulseEvery > 0 && (!m.pulseP2Only || e.phase2) && !_paused(e.st) && tick('pulse') >= m.pulseEvery) {
      e.v['pulse'] = 0; // Starfall / Sword Domain
      _takeDamage(_enemyHit(e, m.pulseMult));
      if (m.pulseStatus == 'bleed') {
        if (cr.bleed.length < 5) cr.bleed.add(5);
        cr.bleedDps = 0.04 * e.atk;
      }
      if (m.pulseEvery >= 3) emit('bossSkill', {'name': m.pulseP2Only ? 'Sword Domain' : 'Starfall', 'status': m.pulseStatus});
    }
    if (m.p2AtkGrowEvery > 0 && e.phase2 && tick('growT') >= m.p2AtkGrowEvery) {
      e.v['growT'] = 0; // Blood Pact: a DPS race
      e.v['grow'] = (e.v['grow'] ?? 0) + m.p2AtkGrowPct;
      emit('bossSkill', {'name': 'Blood Pact'});
    }
    if (m.copyArtAt > 0 && e.v['copied'] == null && fightTime >= m.copyArtAt && !_paused(e.st)) {
      // Sword Saint's Shade copies your highest-damage combat art once
      e.v['copied'] = 1;
      var best = 1.5;
      String? id;
      for (final a in s.artSlots.whereType<String>()) {
        final d = arts[a];
        if (d == null || d.support) continue;
        final v = d.mult * d.hits;
        if (v > best) {
          best = v;
          id = a;
        }
      }
      _takeDamage(_enemyHit(e, best));
      emit('bossSkill', {'name': 'Mirrored Art', 'art': id});
    }
  }

  // ---- test hooks (test/core/dungeon_d4d5_test.dart), like sim/pets.dart's
  void debugStartFight(Enemy e, double power) => _startFight(e, power);
  void debugBossTick(Enemy e, double dt) {
    fightTime += dt;
    _bossTick(e, e.def.mech!, dt);
  }

  void debugHurt(Enemy e, double dmg) => _hurtEnemy(e, dmg);
  void debugHpTriggers(Enemy e) => _bossHpTriggers(e, e.def.mech!);
  void debugPlayerAct(Enemy e) => _playerAct(e);

  /// Herb King's Spore Cloud: Poison up to its stacks.
  void _sporeCloud(BossMech m) {
    cr.poisonPct = m.dotPct;
    while (poison.length < m.p2PoisonStacks) {
      poison.add(m.dotSeconds);
    }
  }

  void _bossHpTriggers(Enemy e, BossMech m) {
    if (e.boss && !e.phase2 && e.hp > 0 && e.hp < e.hpMax * 0.5) {
      e.phase2 = true;
      if (m.p2FlySeconds > 0) e.v['fly'] = m.p2FlySeconds; // Golden Roc takes to the air
      if (m.p2SplitHp > 0) e.v['adds'] = m.p2SplitHp * e.hpMax; // Void Golem splits in two
      if (m.p2PetSwallow > 0) cr.pst['petGone'] = m.p2PetSwallow; // Leviathan swallows your pet
      if (m.p2ShieldPct > 0) e.shield += m.p2ShieldPct * e.hpMax;
      e.spd *= m.p2SpdMult;
      if (m.p2Enrage && !enraged) _enrage(e);
      if (m.p2Adds != null) {
        final g = monsterStats(monsters[m.p2Adds]!, cr.power);
        e.v['adds'] = g.hp * m.p2AddsCount;
      }
      if (m.p2StormPct > 0) {
        cr.stormPct = m.p2StormPct;
        cr.pst['storm'] = m.p2StormSeconds;
      }
      if (m.p2Submerge) e.v['sub'] = 3;
      if (m.p2PoisonStacks > 0) {
        cr.healCut = math.max(cr.healCut, m.p2HealCut); // Spore Cloud: −30% your healing for the rest of the fight
        _sporeCloud(m);
        emit('bossSkill', {'name': 'Spore Cloud', 'status': 'poison'});
      }
      if (m.p2Images > 0) {
        e.v['img'] = m.imageSeek; // Void Weaver splits into images
        emit('bossSkill', {'name': 'Mirror Images'});
      }
      if (m.channelSeconds > 0) {
        e.v['chan'] = m.channelSeconds;
        emit('bossChannel', {'name': 'Absolute Zero', 'seconds': m.channelSeconds});
      }
      emit('phase2', {'boss': e.def.id});
    }
    if (m.burstAt > 0 && e.v['burst'] == null && e.hp > 0 && e.hp < e.hpMax * m.burstAt) {
      e.v['burst'] = 1;
      cr.poisonPct = m.dotPct;
      for (var i = 0; i < m.burstStacks; i++) {
        poison.add(m.dotSeconds);
      }
      emit('bossSkill', {'name': 'Burst', 'status': 'poison'});
    }
  }

  // ------------------------------------------------------------------ outcomes on maps
  void _onMapWin(Enemy e) {
    final m = curMap;
    enemy = null;
    cr.gapOwed += e.compOwed; // compensation the fallen enemy never landed passes to the next one
    respawnTimer = respawnDelay;
    _clearFightStatus();
    s.kills++;
    s.consecutiveLosses = 0;
    cr.fightsHere++;
    cr.winsHere++;
    cr.lastFightTime = fightTime;
    final eff = offline ? offlineCombatEfficiency * (petMult('offline') + honourBonus('offline')) : 1.0; // Void Moth, Patient Cultivator +offline efficiency
    final zi = math.min(s.zone, 2);
    final tier = e.boss ? m.bossTier : m.zones[zi].tier;
    final stones = tierStones[tier] * m.zones[zi].stones * (e.boss ? bossStonesMult : 1) * eff * gearStonesMult * boostStonesMult; // Fortune Charm ×2
    s.stones += stones;
    _eventOnWin(e.boss); // event Lanterns (sim/cosmetics.dart)
    final loot = <Map<String, dynamic>>[];
    void got(String id, int n, [Rarity r = Rarity.mortal]) => loot.add({'id': id, 'n': n, 'r': r.index});
    void give(String id, [int n = 1]) {
      addItem(id, count: n);
      got(id, n);
    }

    if (s.rng.chance(dropBeastCore * eff)) give(beastCoreByTier[m.tier]);
    if (s.rng.chance(dropMaterial * eff)) {
      final mats = m.materials.keys.toList();
      give(mats[s.rng.weighted(m.materials.values.toList())]);
    }
    m.rareMaterials.forEach((id, p) {
      if (s.rng.chance(p * eff * perkRareMult)) give(id); // Lucky Star (sim/karma.dart)
    });
    if (s.rng.chance(dropRefining * eff)) give('refining_stone');
    if (m.manualFragmentChance > 0 && s.rng.chance(m.manualFragmentChance * eff)) give('manual_fragment');
    if (s.rng.chance((e.boss ? bossGearChance : dropGear) * eff)) {
      final g = _dropGear(m, e.boss ? 3 : zi, e.boss);
      if (g != null) got(g.defId, 1, g.rarity);
    }
    emit('kill', {'enemy': e, 'stones': stones, 'loot': loot});

    if (e.boss) {
      _onBossWin(m, e, loot);
      return;
    }
    final z = s.zone;
    final wins = s.zoneWins;
    if (wins[z] < winsToClear) {
      wins[z]++;
      if (wins[z] == winsToClear) {
        emit('zoneCleared', {'map': m.id, 'zone': z});
        if (z < 2) {
          notice('zone', ct('n.zoneCleared', 'Zone cleared'), {'zone': z + 1, 'label': ct('n.zoneNCleared', 'Zone {n} cleared', {'n': z + 1}),
            'detail': ct('n.zoneClearedDetail', '{zone} cleared · onward to {next}', {'zone': m.zones[z].name, 'next': m.zones[z + 1].name})});
          if (!s.farmMode) _moveZone(z + 1);
        } else {
          emit('bossUnlocked', {'map': m.id, 'boss': m.boss});
          notice('bossUnlocked', ct('n.bossAwakens', 'The boss awakens'), {'label': ct('n.bossNameAwakens', '{boss} awakens', {'boss': monsters[m.boss]!.name}),
            'detail': ct('n.bossAwakensDetail', '{zone} cleared · {boss} awakens', {'zone': m.zones[2].name, 'boss': monsters[m.boss]!.name})});
        }
      }
    } else if (!s.farmMode && z < 2 && cr.fightsHere >= winsToClear && cr.winsHere >= autoAdvanceWinRate * cr.fightsHere) {
      // A9 Auto-Advance from a cleared zone (after a fallback or a trip back): 20 fights at >= 90%
      if (zoneOpen(s.mapIdx, z + 1)) _moveZone(z + 1);
    }
  }

  void _moveZone(int z) {
    s.zone = z;
    cr.fightsHere = 0;
    cr.winsHere = 0;
  }

  /// The chance a monster gear drop rolls one rarity step up: the Pendant's "+Drop rarity" affix plus
  /// Lucky Find (+1%) and Immortal's Favor (+2%).
  double get dropRarityUp => gearTotals.dropRarity + honourBonus('dropRarity');

  /// A gear drop: rarity per weights (bosses ×3 Earth+, map 8 Heaven ×2), slot, tier, item level.
  Item? _dropGear(MapDef m, int zoneOrBoss, bool boss) {
    final w = List<double>.of(boss ? bossRarityWeights : dropRarityWeights);
    w[3] *= m.heavenWeight;
    var r = s.rng.weighted(w);
    final up = dropRarityUp;
    if (up > 0 && r < 3 && s.rng.chance(up)) r++; // +Drop rarity: one step up
    final rarity = Rarity.values[r];
    // T4+ drops need Nascent Soul+ (assumption, v1.0): up to Golden Core the cap stays T3 as in M1 (Frozen Abyss zone 3
    // and its boss drop T4 from NS on, 05-Equipment "T3-T4"), so Golden Core farming and salvage stay as tuned
    final tier = math.min(math.min(maxGearTier, math.max(3, tierOfRealm(s.realm))), boss ? m.bossTier : m.zones[zoneOrBoss].tier);
    final ilvl = boss ? 4 : zoneOrBoss + 1;
    final src = boss ? ct('src.mapBoss', '{map} · Boss', {'map': m.name}) : ct('src.mapZone', '{map} · Zone {n}', {'map': m.name, 'n': zoneOrBoss + 1});
    String id;
    if (boss && m.twinSword != null && s.rng.chance(twinShare)) {
      id = m.twinSword!;
    } else if (s.rng.chance(swordShare)) {
      id = (s.rng.chance(0.5) ? jianByTier : saberByTier)[tier - 1];
    } else {
      id = armorByTier[s.rng.pick(armorByTier.keys.toList())]![tier - 1];
    }
    return addGear(id, rarity, ilvl: ilvl, src: src, drop: true);
  }

  bool _pityRoll(String key, double p, int pityAt) {
    final n = (s.pity[key] ?? 0) + 1;
    if (s.rng.chance(p) || n >= pityAt) {
      s.pity[key] = 0;
      return true;
    }
    s.pity[key] = n;
    return false;
  }

  void _onBossWin(MapDef m, Enemy e, List<Map<String, dynamic>> loot) {
    void give(String id, [int n = 1, Rarity r = Rarity.mortal]) {
      addItem(id, count: n);
      loot.add({'id': id, 'n': n, 'r': r.index});
    }

    // signature drops with bad-luck protection: guaranteed by kill ≈ 2 ÷ rate (A10)
    m.bossSig.forEach((id, p) {
      if (_pityRoll(id, p, (2 / p).round())) give(id);
    });
    if (m.legendary != null && _pityRoll('leg:${m.legendary}', legendaryChance, legendaryPity)) {
      final g = addGear(m.legendary!, Rarity.immortal, ilvl: 4, src: ct('src.mapBoss', '{map} · Boss', {'map': m.name}));
      if (g != null) loot.add({'id': g.defId, 'n': 1, 'r': g.rarity.index});
      emit('legendary', {'id': m.legendary});
    }
    if (s.realm >= 3 && s.rng.chance(bossDaoChance)) give('dao_pattern_stone');
    if (s.rng.chance(bossFragmentChance)) give('manual_fragment');
    final first = !s.firstClears.contains(m.id);
    final manuals = m.bossManuals.where(isTechnique).toList(); // M2 techniques not in this build yet are skipped
    if (!first && manuals.isNotEmpty && s.rng.chance(bossManualChance)) {
      final id = s.rng.pick(manuals);
      learnTechnique(id);
      emit('manual', {'id': id});
    }
    s.bossKills[m.id] = (s.bossKills[m.id] ?? 0) + 1;
    _petCapture(m.boss, loot); // pet capture with pity (sim/pets.dart)
    final newlyCleared = !s.bossesCleared.contains(m.id);
    if (newlyCleared) s.bossesCleared.add(m.id);
    Map<String, dynamic>? reward;
    if (first) reward = _grantFirstClear(m);
    if (newlyCleared) {
      // unlocks the next map and the map's Cultivation Ground (also after a Rebirth re-clear)
      unlockGroundForMap(m.n);
      if (m.n < maps.length) emit('mapUnlocked', {'map': maps[m.n].id});
    }
    final boss = monsters[m.boss]!.name;
    final bossDown = ct('n.bossNameDefeated', '{boss} defeated', {'boss': boss});
    notice(first ? 'firstClear' : 'boss', ct('n.bossDefeated', 'Boss defeated'), {'label': bossDown, 'detail': bossDown});
    emit('bossDefeated', {'map': m.id, 'first': first, 'reward': reward, 'loot': loot, 'ground': m.unlockGround,
        'next': m.n < maps.length ? maps[m.n].id : null});
    s.bossRespawn = bossRespawnSeconds;
    s.zone = 2;
  }

  /// One-time first-clear reward (03-Combat-Maps Part B), kept through Rebirth.
  Map<String, dynamic> _grantFirstClear(MapDef m) {
    final f = m.firstClear;
    s.firstClears.add(m.id);
    s.jade += f.jade;
    s.stones += f.stones;
    f.items.forEach((id, n) => addItem(id, count: n));
    String? gear;
    if (f.gear != null) {
      gear = addGear(f.gear!, f.gearRarity, ilvl: 4, src: ct('src.firstClear', '{place} · First clear', {'place': m.name}))?.defId;
    }
    final learned = <String>[];
    var fragments = 0;
    for (final id in f.manuals) {
      if (f.fragmentsIfKnown > 0 && (s.knownArts.contains(id) || s.knownMethods.contains(id))) {
        addItem('manual_fragment', count: f.fragmentsIfKnown);
        fragments += f.fragmentsIfKnown;
      } else if (learnTechnique(id)) {
        learned.add(id);
      }
    }
    final r = {'map': m.id, 'jade': f.jade, 'stones': f.stones, 'items': f.items, 'gear': gear, 'manuals': learned, 'fragments': fragments};
    emit('firstClear', r);
    return r;
  }

  void _lose(String why) {
    final m = curMap;
    enemy = null;
    _clearFightStatus();
    s.hp = math.max(s.hp, 0);
    s.injuries.add(Injury(InjuryType.internalInjury, injurySeconds)); // A8: one Internal Injury stack
    s.consecutiveLosses++;
    cr.fightsHere++;
    if (s.zone == 3) {
      // a lost boss fight sends you back to Zone 3; the boss is tried again from full HP (10 s cooldown)
      s.zone = 2;
      cr.bossCd = bossAttemptCooldown;
      emit('bossLost', {'map': m.id});
      notice('defeat', ct('n.defeatedInjured', 'Defeated · injured'), {'detail': ct('n.defeatedInjuredDetail', '{why} · Internal Injury', {'why': why})});
    } else if (s.zoneWins[s.zone] < winsToClear) {
      // A8 (decided 2026-10-21): a death or lost fight resets the zone to 0/20
      final lost = s.zoneWins[s.zone];
      s.zoneWins[s.zone] = 0;
      emit('zoneReset', {'map': m.id, 'zone': s.zone, 'lost': lost, 'name': m.zones[s.zone].name});
      notice('defeat', ct('n.defeatedReset', 'Defeated · zone reset'),
          {'detail': ct('n.defeatedResetDetail', '{why} · {zone} back to 0/{n}', {'why': why, 'zone': m.zones[s.zone].name, 'n': winsToClear})});
    } else {
      notice('defeat', ct('n.defeatedInjured', 'Defeated · injured'), {'detail': ct('n.defeatedInjuredDetail', '{why} · Internal Injury', {'why': why})});
    }
    if (!s.farmMode && s.consecutiveLosses >= fallbackLosses) {
      // A8: after 3 consecutive losses, back to the previous zone (or zone 1 of the previous map)
      if (s.zone > 0) {
        _moveZone(s.zone - 1);
      } else if (s.mapIdx > 0) {
        s.mapIdx--;
        _moveZone(0);
      }
      s.consecutiveLosses = 0;
      emit('fallback', {'map': curMap.id, 'zone': s.zone});
      notice('fallback', ct('n.fellBack', 'Fell back a zone'),
          {'detail': ct('n.fellBackDetail', 'Your cultivation is insufficient · back to {zone}', {'zone': curMap.zones[s.zone].name})});
    }
    _retreat();
  }

  void _retreat() {
    enemy = null;
    cr.gapOwed = 0;
    _clearFightStatus();
    _retreats++;
    if (s.zone == 3) s.zone = 2;
    // Train (and Body Cultivation) open at QC 1 (00-Registry §1): a Mortal Body retreats to Meditate,
    // where HP still base-regenerates (A7, 10% of the Tempering rate), and the default routine resumes
    // Battle at the resume point from there.
    s.activity = bodyUnlocked ? Activity.train : Activity.meditate;
    s.routineReturnToBattle = s.autoRoutine;
    emit('retreat', {'to': s.activity.name});
  }
}
