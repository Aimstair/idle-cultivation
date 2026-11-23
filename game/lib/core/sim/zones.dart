// Maps, zones and bosses: unlock chain, travel ("Battle here"), Auto-Advance / Farm, boss challenge and
// respawn, Power Check, combat settings, and the readout estimates (kills/min, stones/h, drops/h,
// retreat ETA). Rules: 03-Combat-Maps A8-A11, 00-Registry §3/§3b, boards F10-F15.
part of '../sim.dart';

/// Simulated readouts for a zone or boss (A11): the game re-simulates headless fights.
class CombatEstimate {
  final double winRate, fightTime, dmgPerFight, killsPerMin, stonesPerHour, dropsPerHour;
  /// Seconds of Battle from the resume point to the retreat point (infinite if fights cost no HP).
  final double retreatSeconds;
  const CombatEstimate(this.winRate, this.fightTime, this.dmgPerFight, this.killsPerMin, this.stonesPerHour, this.dropsPerHour, this.retreatSeconds);
}

extension SimZones on Sim {
  // ------------------------------------------------------------------ unlocks and progress
  /// Map 1 opens with combat (MO 5); every later map opens when the previous map's boss falls.
  bool mapUnlocked(int i) {
    if (i < 0 || i >= maps.length) return false;
    if (i == 0) return battleUnlocked;
    return s.bossesCleared.contains(maps[i - 1].id);
  }

  String? mapLockReason(int i) {
    if (mapUnlocked(i)) return null;
    if (i == 0) return ct('why.reach', 'Reach {realm} {lv}', {'realm': realmNameOf(0), 'lv': 5});
    return ct('why.defeat', 'Defeat {boss}', {'boss': monsters[maps[i - 1].boss]!.name});
  }

  List<int> winsOn(int i) => s.winsOf(maps[i].id);
  bool zoneCleared(int i, int z) => winsOn(i)[z] >= winsToClear;
  int zonesCleared(int i) => winsOn(i).where((w) => w >= winsToClear).length;
  bool zoneOpen(int i, int z) => mapUnlocked(i) && z >= 0 && z <= 2 && (z == 0 || zoneCleared(i, z - 1));
  bool bossUnlockedOn(int i) => zoneCleared(i, 2);
  bool bossClearedOn(int i) => s.bossesCleared.contains(maps[i].id);
  /// The first uncleared zone (where Auto-Advance sends you), or zone 3 when all are cleared.
  int frontierZone(int i) {
    final w = winsOn(i);
    for (var z = 0; z < 3; z++) {
      if (w[z] < winsToClear) return z;
    }
    return 2;
  }

  /// Seconds until map [i]'s boss respawns (0 = ready, or not yet beaten).
  double bossRespawnOn(int i) => s.bossTimers[maps[i].id] ?? 0;

  /// Current map (M0 names kept for the app).
  bool get bossUnlocked => bossUnlockedOn(s.mapIdx);
  bool get bossReady => bossUnlocked && (!s.bossCleared || s.bossRespawn <= 0) && cr.bossCd <= 0;

  /// The region of map [i] (index into [regions]).
  int regionOf(int i) => regions.indexWhere((r) => r.mapIdx.contains(i));
  /// A region opens at its first realm (00-Registry §3b; the first map's range starts there too).
  bool regionUnlocked(int r) => r == 0 || s.realm >= regions[r].minRealm || regions[r].mapIdx.any(mapUnlocked);
  bool regionCleared(int r) => regions[r].mapIdx.every(bossClearedOn);

  // ------------------------------------------------------------------ moving around
  /// "Battle here" (F15): go to map [i], zone [zone] (default: its frontier). [farm] sets Farm mode
  /// (stay in the zone) or Auto-Advance; null keeps the current mode. Starts the Battle activity.
  bool travel(int i, {int? zone, bool? farm}) {
    if (!mapUnlocked(i) || cr.run != null) return false;
    final z = zone ?? frontierZone(i);
    if (!zoneOpen(i, z)) return false;
    s.mapIdx = i;
    s.zone = z;
    if (farm != null) s.farmMode = farm;
    s.consecutiveLosses = 0;
    cr.fightsHere = 0;
    cr.winsHere = 0;
    enemy = null;
    respawnTimer = 0.4;
    if (s.activity != Activity.battle) setActivity(Activity.battle);
    emit('travel', {'map': maps[i].id, 'zone': z, 'farm': s.farmMode});
    return true;
  }

  void setFarmMode(bool on) => s.farmMode = on;

  /// M0 API: pick a zone of the current map (Farm mode).
  void setZone(int z) {
    if (!zoneOpen(s.mapIdx, z)) return;
    s.zone = z;
    s.farmMode = true;
    cr.fightsHere = 0;
    cr.winsHere = 0;
    enemy = null;
    respawnTimer = 0.4;
  }

  /// The boss button (F10): fight the current map's boss now.
  bool challengeBoss() {
    if (!bossReady || s.activity != Activity.battle || cr.run != null) return false;
    s.zone = 3;
    enemy = null;
    respawnTimer = 0.4;
    return true;
  }

  /// A10: after the first clear the boss respawns every 10 min while you battle in that map's zone 3.
  void _bossTimerTick(double dt) {
    if (!s.bossCleared || s.zone != 2) return;
    final t = s.bossRespawn;
    if (t > 0) {
      s.bossRespawn = math.max(0, t - dt);
      if (s.bossRespawn == 0) emit('bossRespawned', {'map': curMap.id});
    }
  }

  // ------------------------------------------------------------------ combat settings (F11)
  /// Retreat 10-90% HP, resume above the retreat point, Qi floor 0-100%, Healing Pill auto-use threshold.
  /// They apply to every map.
  void setCombatSettings({double? retreat, double? resume, double? qiFloor, double? healPill}) {
    if (retreat != null) s.retreatPct = retreat.clamp(0.10, 0.90);
    if (resume != null) s.resumePct = resume.clamp(0.0, 1.0);
    if (s.resumePct <= s.retreatPct) s.resumePct = math.min(1.0, s.retreatPct + 0.05);
    if (qiFloor != null) s.qiFloor = qiFloor.clamp(0.0, 1.0);
    if (healPill != null) s.healPillPct = healPill.clamp(0.0, 0.95);
    cr.est.clear();
  }

  // ------------------------------------------------------------------ estimates (A11)
  String _estKey(int i, int zone) {
    final eq = [for (final k in gearSlots) '${s.equipped[k.name]}:${equippedItem(k)?.enh}'].join(',');
    // pools bucketed in workbook units (÷ the unit), so the cache refreshes at the same points as before the rescale
    return [i, zone, s.realm, s.level, s.bodyStage, s.bodyLayer, (math.log(math.max(1, s.hpMax / Balance.unit)) * 40).round(),
        (math.log(math.max(1, s.qiMax / qiUnit(s.realm, s.level))) * 40).round(), eq, s.artSlots.join(','), s.artModes.join(','), s.qiFloor, s.healPillPct,
        s.equippedMethod, s.injuries.length, cr.calibBossDmg, cr.calibPower].join('|');
  }

  /// Headless fights against zone [zone] (0-2) or the boss (3) of map [i], from full HP.
  CombatEstimate combatEstimate(int i, int zone, {int fights = 0}) {
    final key = _estKey(i, zone);
    final hit = cr.est[key];
    if (hit != null) return hit;
    final m = maps[i];
    final boss = zone >= 3;
    final n = fights > 0 ? fights : (boss ? 12 : 16);
    final c = Sim(GameState.fromJson(s.toJson()))
      ..offline = true
      ..clock = clock;
    c.s.mapIdx = i;
    c.s.rng = Rng(s.rng.s ^ 0x5bd1e995 ^ key.hashCode);
    c.s.qi = c.s.qiMax;
    var wins = 0;
    var time = 0.0, dmg = 0.0;
    for (var f = 0; f < n; f++) {
      final id = boss ? m.boss : m.zones[zone].roster[f % m.zones[zone].roster.length];
      final power = cr.calibPower ?? (boss ? m.bossPower : m.zones[zone].power);
      c.s.hp = c.hpMaxEff;
      if (boss) c.s.qi = c.s.qiMax;
      c._clearFightStatus();
      c.s.artCd.clear();
      final e = c.makeEnemy(id, power, dmgF: boss ? cr.calibBossDmg : 1, field: !boss);
      c._startFight(e, power);
      final hp0 = c.s.hp;
      var r = FightResult.none;
      while (r == FightResult.none && c.fightTime < bossTimeoutSeconds + 1) {
        c._vesselHp(c.temperNow * c.baseRegenNow, false, combatTick); // base regen, boosted while below Max
        c._vesselQi(c.qiRateNow * c.baseRegenNow, false, combatTick);
        for (final k in c.s.artCd.keys.toList()) {
          c.s.artCd[k] = math.max(0, c.s.artCd[k]! - combatTick);
        }
        r = c._fightTick(e, combatTick);
      }
      if (r == FightResult.won) wins++;
      time += c.fightTime;
      // + the refill-boost compensation it still owed, which the next enemy charges (sim/combat.dart)
      dmg += math.max(0, hp0 - math.max(0, c.s.hp)) + (r == FightResult.won ? e.regenComp * e.compOwed : 0);
      c.enemy = null;
    }
    final winRate = wins / n;
    final ft = time / n, dpf = dmg / n;
    final kpm = 60 / (ft + respawnDelay) * winRate;
    final zi = math.min(zone, 2);
    final tier = boss ? m.bossTier : m.zones[zi].tier;
    final spk = tierStones[tier] * m.zones[zi].stones * (boss ? bossStonesMult : 1) * gearStonesMult;
    var drops = dropBeastCore + dropMaterial + dropRefining + (boss ? bossGearChance : dropGear) + m.manualFragmentChance;
    for (final p in m.rareMaterials.values) {
      drops += p;
    }
    if (boss) drops += m.bossSig.values.fold(0.0, (a, b) => a + b);
    final band = (s.resumePct - s.retreatPct) * hpMaxEff;
    // net HP lost per fight cycle: the fight's damage (base regen during it included) minus the base
    // regen of the 1 s respawn gap (boosted x4: HP is below Max in the band), less the refill-boost
    // compensation the next enemy charges for that gap (content/maps.dart regenCompPerSecond); in a zone
    // you over-power it can reach 0 (A11: never retreats)
    final gapRegen = temperNow * baseRegenNow * refillBoost - regenCompFor(monsters[boss ? m.boss : m.zones[zi].roster.first]!, cr.calibPower ?? (boss ? m.bossPower : m.zones[zi].power));
    final net = dpf - gapRegen * respawnDelay;
    final retreat = net <= poolEpsFine ? double.infinity : band / net * (ft + respawnDelay);
    final est = CombatEstimate(winRate, ft, dpf, kpm, kpm * 60 * spk, kpm * 60 * drops, retreat);
    if (cr.est.length > 64) cr.est.clear();
    cr.est[key] = est;
    return est;
  }

  /// Headless win rate against monster [id] at [power] from full HP and Qi (dungeon bosses, tests).
  double duelWinRate(String id, double power, {int fights = 20, double hpF = 1, double dmgF = 1}) {
    final c = Sim(GameState.fromJson(s.toJson()))
      ..offline = true
      ..clock = clock;
    c.s.rng = Rng(s.rng.s ^ 0x2545f491 ^ id.hashCode);
    var wins = 0;
    for (var f = 0; f < fights; f++) {
      c.s.hp = c.hpMaxEff;
      c.s.qi = c.s.qiMax;
      c._clearFightStatus();
      c.s.artCd.clear();
      final e = c.makeEnemy(id, power, hpF: hpF, dmgF: dmgF);
      c._startFight(e, power);
      var r = FightResult.none;
      while (r == FightResult.none && c.fightTime < bossTimeoutSeconds + 1) {
        c._vesselHp(c.temperNow * c.baseRegenNow, false, combatTick);
        c._vesselQi(c.qiRateNow * c.baseRegenNow, false, combatTick);
        r = c._fightTick(e, combatTick);
      }
      if (r == FightResult.won) wins++;
      c.enemy = null;
    }
    return wins / fights;
  }

  /// Power Check (A8): simulated boss win rate of map [i] from full HP.
  double powerCheck(int i) => combatEstimate(i, 3).winRate;

  /// green | yellow | red (green from 60%, red below 30%).
  String powerCheckColor(int i) {
    final w = powerCheck(i);
    return w >= powerGreen ? 'green' : w >= powerRed ? 'yellow' : 'red';
  }

  /// Readouts for where you battle now (F10 2×2: kills/min, stones/h, drops/h, Retreat ~14m).
  CombatEstimate get currentEstimate => combatEstimate(s.mapIdx, s.zone);

  /// "Retreat ~14m": seconds until the retreat point from the current HP at the current zone's pace.
  double get retreatEta {
    final e = currentEstimate;
    if (e.dmgPerFight <= poolEpsFine) return double.infinity;
    final left = s.hp - s.retreatPct * hpMaxEff;
    return math.max(0, left / e.dmgPerFight * (e.fightTime + respawnDelay));
  }
}
