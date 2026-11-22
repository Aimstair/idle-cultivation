// Dungeon runs (content/04-Dungeons "Shared Rules" + D1, boards F17/F18): daily entries with ad and
// Jade extras (05-Monetization caps), 10 waves + boss on the shared fight step, current pools in and
// out, no retreat point, a loss pays 50% of the waves cleared, stars, first-clear bonus and Sweep.
part of '../sim.dart';

class DungeonRun {
  final String id;
  final int tier; // 0-based (Tier I = 0)
  final Activity before;
  int wave = 1; // 1-10, 11 = boss
  int cleared = 0; // waves cleared (the boss counts as wave 11)
  double time = 0, gap = 0.6;
  final List<String> queue = [];
  final DungeonModifier mod;
  final Elem surge;
  DungeonRun(this.id, this.tier, this.before, this.mod, this.surge);
}

class DungeonResult {
  final String id;
  final int tier;
  final bool won, firstClear, sweep;
  final int waves, stars;
  final double seconds, hpShare, qiShare;
  final Map<String, int> items;
  final double stones;
  final int jade;
  final List<int> gear; // uids of gear added
  const DungeonResult({required this.id, required this.tier, required this.won, required this.firstClear, required this.sweep,
      required this.waves, required this.stars, required this.seconds, required this.hpShare, required this.qiShare,
      required this.items, required this.stones, required this.jade, required this.gear});
}

extension SimDungeon on Sim {
  // ------------------------------------------------------------------ daily counters
  /// Resets the daily counters at the daily reset (00:00 UTC): entries, ad/Jade extras, Pavilion refreshes.
  Map<String, dynamic> get daily {
    final day = dayIndex(clock());
    if (s.daily['day'] != day) s.daily = {'day': day};
    return s.daily;
  }

  int _dn(String k) => (daily[k] as num? ?? 0).toInt();
  void _dinc(String k) => daily[k] = _dn(k) + 1;

  // ------------------------------------------------------------------ entries
  /// False for ids that are not M1 dungeons (the M2 cards on F17 have no content yet).
  bool dungeonUnlocked(String id) {
    final d = dungeons.where((d) => d.id == id).firstOrNull;
    return d != null && s.realm >= d.unlockRealm;
  }

  /// A tier opens at its realm/level once the previous tier has been cleared.
  bool dungeonTierOpen(String id, int tier) {
    final d = dungeonById(id);
    if (!dungeonUnlocked(id) || tier < 0 || tier >= d.tiers.length) return false;
    final t = d.tiers[tier];
    if (ladderPos(s.realm, s.level) < ladderPos(t.realm, t.level)) return false;
    return tier == 0 || dungeonStars(id)[tier - 1] > 0;
  }

  List<int> dungeonStars(String id) => s.dungeonStars.putIfAbsent(id, () => List.filled(dungeonById(id).tiers.length, 0));
  int highestClearedTier(String id) => dungeonStars(id).lastIndexWhere((x) => x > 0);

  /// Entries left today: 3 free + extras bought with an ad or Jade (unused entries don't stack).
  int dungeonEntriesLeft(String id) => dungeonFreeEntries + _dn('dun.$id.bonus') - _dn('dun.$id.used');
  int get dungeonAdEntriesToday => _dn('dun.ad');
  int dungeonJadeEntriesToday(String id) => _dn('dun.$id.jade');
  bool canAdEntry(String id) => dungeonUnlocked(id) && dungeonAdEntriesToday < dungeonAdEntriesPerDay;
  bool canBuyEntry(String id) => dungeonUnlocked(id) && dungeonJadeEntriesToday(id) < dungeonJadeEntriesPerDay && s.jade >= dungeonEntryJade;

  /// Call after the rewarded ad completes (onUserEarnedReward): +1 entry, max 2 a day across dungeons.
  bool grantAdEntry(String id) {
    if (!canAdEntry(id)) return false;
    _dinc('dun.ad');
    _dinc('dun.$id.bonus');
    emit('dungeonEntry', {'id': id, 'by': 'ad'});
    return true;
  }

  /// +1 entry for 20 Jade, max 2 a day per dungeon.
  bool buyDungeonEntry(String id) {
    if (!canBuyEntry(id)) return false;
    s.jade -= dungeonEntryJade;
    _dinc('dun.$id.jade');
    _dinc('dun.$id.bonus');
    emit('dungeonEntry', {'id': id, 'by': 'jade'});
    return true;
  }

  // ------------------------------------------------------------------ weekly modifier
  DungeonModifier get weeklyModifier => dungeonModifiers[weekIndex(clock()) % dungeonModifiers.length];
  /// The element of this week's Elemental Surge.
  Elem get surgeElement => Elem.values[1 + (weekIndex(clock()) ~/ dungeonModifiers.length) % 5];

  // ------------------------------------------------------------------ runs
  bool get inDungeon => cr.run != null;
  DungeonRun? get dungeonRun => cr.run;
  DungeonResult? get lastDungeonResult => cr.lastRun;

  /// Starts a run with your current HP and Qi; the entry is consumed. Returns false if not allowed.
  bool startDungeon(String id, int tier) {
    if (cr.run != null || trib != null || !dungeonTierOpen(id, tier) || dungeonEntriesLeft(id) <= 0) return false;
    _dinc('dun.$id.used');
    final run = DungeonRun(id, tier, s.activity, weeklyModifier, surgeElement);
    cr.run = run;
    s.activity = Activity.battle;
    s.routineReturnToBattle = false;
    enemy = null;
    _clearFightStatus();
    _fillWave(run);
    emit('dungeonStart', {'id': id, 'tier': tier});
    return true;
  }

  void _fillWave(DungeonRun run) {
    final d = dungeonById(run.id);
    run.queue.clear();
    if (run.wave == dungeonEliteWave) {
      run.queue.add(s.rng.pick(d.pool));
    } else if (run.wave == dungeonWaves) {
      run.queue.add(d.miniBoss);
    } else if (run.wave > dungeonWaves) {
      run.queue.add(d.boss);
    } else {
      final n = dungeonWaveMin + s.rng.nextInt() % (dungeonWaveMax - dungeonWaveMin + 1) + run.mod.extraMonsters;
      for (var i = 0; i < n; i++) {
        run.queue.add(s.rng.pick(d.pool));
      }
    }
  }

  void _dungeonTick(double dt) {
    final run = cr.run!;
    final d = dungeonById(run.id);
    final power = d.tiers[run.tier].power;
    run.time += dt;
    if (run.time >= dungeonTimeLimit) {
      _endDungeon(false, 'time');
      return;
    }
    final e = enemy;
    if (e == null) {
      if (s.hp < hpMaxEff) cr.gapOwed += dt; // owed to the next foe (refill-boost compensation)
      run.gap -= dt;
      if (run.gap > 0) return;
      final id = run.queue.removeAt(0);
      final m = monsters[id]!;
      final big = m.rank != 'normal';
      final en = makeEnemy(id, power, hpF: big ? dungeonBossHp : dungeonMonHp, dmgF: big ? dungeonBossDmg : dungeonMonDmg, mod: run.mod, surge: run.surge);
      if (run.wave == dungeonEliteWave) {
        en.elite = true;
        en.hpMax *= dungeonEliteHp;
        en.hp = en.hpMax;
      }
      _startFight(en, power);
      if (run.queue.isEmpty) emit('dungeonWave', {'wave': run.wave, 'kind': run.wave > dungeonWaves ? 'boss' : run.wave == dungeonWaves ? 'miniboss' : run.wave == dungeonEliteWave ? 'elite' : 'wave'});
      return;
    }
    switch (_fightTick(e, dt)) {
      case FightResult.won:
        enemy = null;
        cr.gapOwed += e.compOwed; // unpaid refill-boost compensation passes to the next foe
        s.kills++;
        emit('kill', {'enemy': e, 'stones': 0.0, 'loot': const <Map<String, dynamic>>[]});
        if (run.queue.isEmpty) {
          run.cleared = run.wave;
          if (run.wave > dungeonWaves) {
            _endDungeon(true, 'clear');
            return;
          }
          run.wave++;
          _fillWave(run);
          run.gap = dungeonWaveGapSeconds;
        } else {
          run.gap = dungeonGapSeconds;
        }
      case FightResult.lost || FightResult.timeout:
        _endDungeon(false, 'defeat');
      case FightResult.none:
        break;
    }
  }

  /// Leave a run early: it counts as a loss (cleared waves pay 50%).
  void abandonDungeon() {
    if (cr.run != null) _endDungeon(false, 'abandon');
  }

  /// Rewards of a full clear (×[share]) at [tier]: stones, ores, Spirit Crystal, Refining Stones, the Tier V exclusives.
  (double, Map<String, int>) _dungeonLoot(DungeonDef d, int tier, double share, DungeonModifier mod, bool full) {
    final t = d.tiers[tier];
    final mult = t.rewardMult * share;
    final items = <String, int>{};
    void put(String id, double n) {
      final k = n.floor() + (s.rng.chance(n - n.floor()) ? 1 : 0);
      if (k > 0) items[id] = (items[id] ?? 0) + k;
    }

    final stones = d.stones * mult * mod.stones * gearStonesMult;
    double roll(int a, int b) => (a + s.rng.nextInt() % (b - a + 1)).toDouble();
    put(s.rng.pick(d.ores), roll(d.oreMin, d.oreMax) * mult * mod.materials);
    put('spirit_crystal', roll(d.crystalMin, d.crystalMax) * mult * mod.materials);
    put('refining_stone', roll(d.refiningMin, d.refiningMax) * mult);
    if (full && tier == d.tiers.length - 1) {
      dungeonExclusive.forEach((id, r) => put(id, roll(r[0], r[1]) * mod.materials));
      if (s.rng.chance(dungeonPearlChance)) put('spirit_pearl', 1);
    }
    return (stones, items);
  }

  void _endDungeon(bool won, String why) {
    final run = cr.run!;
    final d = dungeonById(run.id);
    cr.run = null;
    enemy = null;
    final hpShare = hpMaxEff > 0 ? math.max(0.0, s.hp) / hpMaxEff : 0.0;
    final qiShare = s.qiMax > 0 ? s.qi / s.qiMax : 0.0;
    if (!won && s.hp <= 0) {
      s.hp = 0;
      s.injuries.add(Injury(InjuryType.internalInjury, injurySeconds)); // 0 HP ends the run with an Internal Injury
    }
    _clearFightStatus();
    final share = won ? 1.0 : dungeonLossShare * run.cleared / (dungeonWaves + 1);
    final (stones, items) = _dungeonLoot(d, run.tier, share, run.mod, won);
    final gear = <int>[];
    var stars = 0, jade = 0;
    var first = false;
    if (won) {
      stars = 1 + (hpShare >= dungeonStar2Hp ? 1 : 0) + (run.time < dungeonStar3Seconds ? 1 : 0);
      for (var i = 0; i < 1 + run.mod.bossRolls; i++) {
        final g = _dungeonGear(d);
        if (g != null) gear.add(g.uid);
      }
      final st = dungeonStars(run.id);
      first = st[run.tier] == 0;
      if (first) {
        jade = d.tiers[run.tier].firstClearJade;
        items['spirit_pearl'] = (items['spirit_pearl'] ?? 0) + 1; // guaranteed rare from the exclusive table
      }
      st[run.tier] = math.max(st[run.tier], stars);
    }
    s.stones += stones;
    s.jade += jade;
    items.forEach((id, n) => addItem(id, count: n));
    final res = DungeonResult(id: run.id, tier: run.tier, won: won, firstClear: first, sweep: false, waves: run.cleared, stars: stars,
        seconds: run.time, hpShare: hpShare, qiShare: qiShare, items: items, stones: stones, jade: jade, gear: gear);
    cr.lastRun = res;
    s.activity = run.before == Activity.battle ? Activity.train : run.before;
    if (run.before == Activity.battle) s.routineReturnToBattle = s.autoRoutine;
    emit('dungeonEnd', {'result': res, 'why': why});
  }

  Item? _dungeonGear(DungeonDef d) {
    final r = Rarity.values[s.rng.weighted(dungeonRarityWeights)];
    final k = s.rng.pick(gearSlots);
    final t = math.min(maxGearTier, d.gearTier);
    final id = k == ItemKind.sword ? (s.rng.chance(0.5) ? jianByTier : saberByTier)[t - 1] : armorByTier[k]![t - 1];
    return addGear(id, r, ilvl: 4, src: d.name, drop: true);
  }

  /// Sweep (after a ★ clear): spends an entry for 100% of the tier's rewards instantly, no first-clear bonus.
  DungeonResult? sweepDungeon(String id, {int? tier}) {
    final t = tier ?? highestClearedTier(id);
    if (cr.run != null || t < 0 || dungeonStars(id)[t] == 0 || dungeonEntriesLeft(id) <= 0) return null;
    final d = dungeonById(id);
    _dinc('dun.$id.used');
    final mod = weeklyModifier;
    final (stones, items) = _dungeonLoot(d, t, 1.0, mod, true);
    final gear = <int>[];
    for (var i = 0; i < 1 + mod.bossRolls; i++) {
      final g = _dungeonGear(d);
      if (g != null) gear.add(g.uid);
    }
    s.stones += stones;
    items.forEach((k, n) => addItem(k, count: n));
    final res = DungeonResult(id: id, tier: t, won: true, firstClear: false, sweep: true, waves: dungeonWaves + 1, stars: dungeonStars(id)[t],
        seconds: 0, hpShare: s.hp / hpMaxEff, qiShare: s.qi / s.qiMax, items: items, stones: stones, jade: 0, gear: gear);
    cr.lastRun = res;
    emit('dungeonEnd', {'result': res, 'why': 'sweep'});
    return res;
  }

  /// Loot preview for the F17 card at [tier] (stones and item ranges, first-clear Jade).
  Map<String, dynamic> dungeonLootPreview(String id, int tier) {
    final d = dungeonById(id);
    final t = d.tiers[tier];
    return {
      'mult': t.rewardMult, 'stones': d.stones * t.rewardMult,
      'ore': [d.oreMin * t.rewardMult, d.oreMax * t.rewardMult],
      'spirit_crystal': [d.crystalMin * t.rewardMult, d.crystalMax * t.rewardMult],
      'refining_stone': [d.refiningMin * t.rewardMult, d.refiningMax * t.rewardMult],
      if (tier == d.tiers.length - 1) 'thunder_crystal': dungeonExclusive['thunder_crystal'],
      if (tier == d.tiers.length - 1) 'spirit_pearl': dungeonPearlChance,
      'firstClearJade': t.firstClearJade, 'gearTier': d.gearTier,
    };
  }
}
