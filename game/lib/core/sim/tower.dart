// The Trial Tower (content/04-Dungeons "Trial Tower", board F19): endless floors resolved on the shared
// fight step (sim/combat.dart) with your current pools, no heal between floors but base regen, 30% HP
// and Qi back after every 10th floor, an Internal Injury on a loss. Challenge = one floor; Climb =
// floor after floor until the first loss. Active play only: never simulated offline. Weekly reset on
// Monday (weekIndex) to the checkpoint, paying the weekly chest of the week's highest floor.
part of '../sim.dart';

class TowerResult {
  final int from; // the floor you stood on
  final int cleared; // floors cleared in this attempt
  final int? lostOn; // the floor that beat you (null = stopped without a loss)
  final double stones;
  final int jade;
  final Map<String, int> items;
  const TowerResult(this.from, this.cleared, this.lostOn, this.stones, this.jade, this.items);
  int get reached => from + cleared;
}

class TowerChestGrant {
  final int week, floor, jade;
  final Map<String, int> items;
  const TowerChestGrant(this.week, this.floor, this.jade, this.items);
}

/// Reference combat power at power point [g] (sim/gear.dart combatPower for the reference cultivator).
double refCombatPower(double g) => 4 * math.sqrt(refAtk(g) * refHp(g));

extension SimTower on Sim {
  bool get towerUnlocked => s.bestLadder >= ladderPos(towerRealm, towerLevel);

  /// The floor you stand on (cleared this week; a new life starts again from the week's checkpoint).
  int get towerFloorNow => math.max(s.towerFloor, s.tw.checkpoint);
  int get towerNext => towerFloorNow + 1;

  /// Recommended combat power for floor [f]: the reference cultivator of floor 1 × 1.08 per floor
  /// (HP and damage both grow ×1.08, power = 4·√(DPS × HP) grows ×1.08).
  double towerRecommended(int f) => refCombatPower(towerBasePower) * towerScale(f);

  /// Seconds until the weekly reset (Monday 00:00 UTC).
  double get towerResetIn {
    final now = clock();
    final next = (weekIndex(now) + 1) * 7 * 86400000 - 3 * 86400000;
    return math.max(0, (next - now) / 1000.0);
  }

  /// The weekly chest earned by [floor] (null below floor 10).
  TowerChest? towerChestFor(int floor) {
    TowerChest? best;
    for (final c in towerChests) {
      if (floor >= c.floor) best = c;
    }
    return best;
  }

  /// Applies the weekly reset if a new week began: pays last week's chest and returns to the checkpoint.
  TowerChestGrant? towerSync() {
    final w = weekIndex(clock());
    final t = s.tw;
    if (t.week == w) return null;
    if (t.week < 0) {
      t.week = w;
      return null;
    }
    final chest = towerChestFor(t.weekBest);
    TowerChestGrant? g;
    if (chest != null) {
      final items = <String, int>{
        if (chest.fragments > 0) 'manual_fragment': chest.fragments,
        if (chest.egg && towerEggId != null) towerEggId!: 1,
      };
      grantJade(chest.jade, 'Trial Tower weekly chest');
      items.forEach((id, n) => addItem(id, count: n));
      g = TowerChestGrant(t.week, chest.floor, chest.jade, items);
      notice('towerChest', '', {'gains': {'jade': chest.jade, ...items}, 'detail': ct('n.towerChest', 'Weekly chest · floor {floor} · +{n} Jade', {'floor': chest.floor, 'n': chest.jade})});
    }
    t.checkpoint = towerCheckpointFor(t.weekBest);
    t.weekBest = t.checkpoint;
    t.week = w;
    s.towerFloor = t.checkpoint;
    return g;
  }

  /// The Spirit Beast Egg of the floor-100 chest, once the pet items exist.
  String? get towerEggId => items.containsKey('spirit_beast_egg') ? 'spirit_beast_egg' : items.containsKey('beast_egg') ? 'beast_egg' : null;

  /// Why you can't climb now (null = you can).
  String? get towerBlocked {
    if (!towerUnlocked) return ct('why.reach', 'Reach {realm} {lv}', {'realm': realmNames[towerRealm], 'lv': towerLevel});
    if (trib != null) return ct('why.heavensStriking', 'The Heavens are striking');
    if (cr.run != null) return ct('why.leaveDungeon', 'Leave the dungeon first');
    if (s.hp <= hpLeftOnFail) return ct('why.trainFirst', 'Train first');
    return null;
  }

  /// Challenge: one floor (one fight).
  TowerResult? challengeTower() => _climb(1);

  /// Climb: floor after floor until the first loss (at most [towerClimbMax] per tap).
  TowerResult? climbTower() => _climb(towerClimbMax);

  TowerResult? _climb(int maxFloors) {
    towerSync();
    if (towerBlocked != null) return null;
    final from = towerFloorNow;
    var cleared = 0;
    int? lost;
    var stones = 0.0;
    var jade = 0;
    final got = <String, int>{};
    final wasOffline = offline;
    offline = true; // resolve silently (no hit / spawn events): the screen shows the result
    try {
      while (cleared < maxFloors) {
        final f = from + cleared + 1;
        if (!_towerFloor(f)) {
          lost = f;
          break;
        }
        cleared++;
        s.towerFloor = f;
        if (f > s.tw.weekBest) s.tw.weekBest = f;
        if (f % towerBossEvery == 0) {
          s.hp = math.min(hpMaxEff, s.hp + towerRestore * hpMaxEff);
          s.qi = math.min(s.qiMax, s.qi + towerRestore * s.qiMax);
        }
        if (f > s.tw.bestEver) {
          s.tw.bestEver = f;
          final st = tierStones[3] * towerFoes(f).length * towerScale(f) * gearStonesMult;
          stones += st;
          s.stones += st;
          if (f % towerBossEvery == 0) {
            jade += towerTenthJade;
            got['refining_stone'] = (got['refining_stone'] ?? 0) + towerTenthRefining;
          }
          if (f % 50 == 0) got['dao_pattern_stone'] = (got['dao_pattern_stone'] ?? 0) + towerFiftiethDao;
        }
      }
    } finally {
      offline = wasOffline;
      _clearFightStatus();
      enemy = null; // a map fight in progress starts over
      respawnTimer = 0.6;
    }
    if (jade > 0) grantJade(jade, 'Trial Tower first clears');
    got.forEach((id, n) => addItem(id, count: n));
    if (lost != null) {
      s.hp = math.max(0, s.hp);
      s.injuries.add(Injury(InjuryType.internalInjury, injurySeconds));
    }
    final r = TowerResult(from, cleared, lost, stones, jade, got);
    emit('towerEnd', {'from': from, 'cleared': cleared, 'lost': lost, 'stones': stones, 'jade': jade});
    return r;
  }

  /// One floor: its foes one after another, from the pools you have. True when all fall.
  bool _towerFloor(int f) {
    final scale = towerScale(f);
    for (final id in towerFoes(f)) {
      final m = monsters[id]!;
      final e = makeEnemy(id, towerBasePower, hpF: scale, dmgF: scale, field: !m.isBoss);
      _clearFightStatus();
      _startFight(e, towerBasePower);
      var r = FightResult.none;
      while (r == FightResult.none) {
        if (fightTime >= bossTimeoutSeconds) {
          r = FightResult.timeout;
          break;
        }
        _vesselHp(temperNow * baseRegenNow, false, combatTick); // base regen, boosted while below Max
        _vesselQi(qiRateNow * baseRegenNow, false, combatTick);
        for (final k in s.artCd.keys.toList()) {
          s.artCd[k] = math.max(0, s.artCd[k]! - combatTick);
        }
        r = _fightTick(e, combatTick);
      }
      if (r != FightResult.won) return false;
    }
    return true;
  }
}
