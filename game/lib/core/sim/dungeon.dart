// Dungeon runs (content/04-Dungeons "Shared Rules" + D1-D5, boards F17/F18): daily entries with ad and
// Jade extras (05-Monetization caps), 10 waves + boss on the shared fight step, current pools in and
// out, no retreat point, a loss pays 50% of the waves cleared, stars, first-clear bonus and Sweep.
// D5 Void Labyrinth forks after waves 3 and 6 (Treasure, Rest, Shortcut: auto-picked, or chosen when the
// Combat settings ask for it).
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
  /// D5: the fork waiting for a path (the three paths), the seconds it has waited, the paths taken, the
  /// run's loot factor (Treasure ×1.3, Shortcut ×0.85) and the wave Treasure made harder.
  List<String>? fork;
  double forkWait = 0;
  final List<String> paths = [];
  double lootMult = 1;
  int hardWave = 0;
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
  final List<String> paths; // D5: the paths the run took
  const DungeonResult({required this.id, required this.tier, required this.won, required this.firstClear, required this.sweep,
      required this.waves, required this.stars, required this.seconds, required this.hpShare, required this.qiShare,
      required this.items, required this.stones, required this.jade, required this.gear, this.paths = const []});
}

extension SimDungeon on Sim {
  // ------------------------------------------------------------------ daily counters
  /// Resets the daily counters at the daily reset (00:00 UTC): entries, ad/Jade extras, Pavilion refreshes.
  Map<String, dynamic> get daily {
    final day = dayIndex(clock());
    if (s.daily['day'] != day) {
      final old = s.daily;
      s.daily = {'day': day};
      _storeDungeonEntries(old);
    }
    return s.daily;
  }

  /// Dungeon Diver (+1 entry stored): at the daily reset, up to that many entries left unused yesterday
  /// (per dungeon) carry over into today as stored entries. Without it unused entries don't stack.
  void _storeDungeonEntries(Map<String, dynamic> old) {
    final cap = honourBonus('entryCap').round();
    if (cap <= 0 || old['day'] == null) return;
    int o(String k) => (old[k] as num? ?? 0).toInt();
    for (final d in dungeons) {
      if (!dungeonUnlocked(d.id)) continue;
      final left = dungeonFreeEntries + o('dun.${d.id}.bonus') + o('dun.${d.id}.stored') - o('dun.${d.id}.used');
      final keep = math.min(cap, left);
      if (keep > 0) s.daily['dun.${d.id}.stored'] = keep;
    }
  }

  int _dn(String k) => (daily[k] as num? ?? 0).toInt();
  void _dinc(String k) => daily[k] = _dn(k) + 1;

  // ------------------------------------------------------------------ entries
  /// A dungeon opens at its realm once the gating tier of the dungeon before it is cleared (D2: GC 1 and D1
  /// Tier II; D3: NS 1 and D2 Tier II; D4: SF 1 and D3 Tier II; D5: VB 1 and D4 Tier II). False for ids with
  /// no dungeon (D6+ are M3).
  bool dungeonUnlocked(String id) {
    final d = dungeons.where((d) => d.id == id).firstOrNull;
    if (d == null || s.realm < d.unlockRealm) return false;
    final gate = d.gateDungeon;
    return gate == null || dungeonGateCleared(d);
  }

  /// The gate tier of the dungeon before [d] is cleared (it stays sweepable after a Rebirth only with stars).
  bool dungeonGateCleared(DungeonDef d) {
    final gate = d.gateDungeon;
    if (gate == null) return true;
    final st = dungeonStars(gate);
    return d.gateTier < st.length && st[d.gateTier] > 0;
  }

  /// What still seals a built dungeon ("Reach Nascent Soul 1", "Clear Tier II of Ancient Tomb of Sword Saints").
  String? dungeonLockReason(String id) {
    final d = dungeons.where((d) => d.id == id).firstOrNull;
    if (d == null || dungeonUnlocked(id)) return null;
    if (s.realm < d.unlockRealm) return ct('why.reach', 'Reach {realm} {lv}', {'realm': realmNameOf(d.unlockRealm), 'lv': 1});
    return ct('why.clearTier', 'Clear Tier {tier} of {dungeon}', {'tier': d.tiers[d.gateTier].roman, 'dungeon': dungeonById(d.gateDungeon!).name});
  }

  /// Sweep All (from SF): every entry left of every dungeon on its highest cleared tier. Returns the sweeps.
  List<DungeonResult> sweepAll() {
    final out = <DungeonResult>[];
    if (s.realm < sweepAllRealm || cr.run != null) return out;
    for (final d in dungeons) {
      if (!dungeonUnlocked(d.id) || highestClearedTier(d.id) < 0) continue;
      while (dungeonEntriesLeft(d.id) > 0) {
        final r = sweepDungeon(d.id);
        if (r == null) break;
        out.add(r);
      }
    }
    return out;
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

  /// Entries left today: 3 free + extras bought with an ad or Jade + the entry Dungeon Diver stored from
  /// yesterday (otherwise unused entries don't stack).
  int dungeonEntriesLeft(String id) => dungeonFreeEntries + _dn('dun.$id.bonus') + _dn('dun.$id.stored') - _dn('dun.$id.used');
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
      if (run.fork != null) {
        // D5: the run waits at the fork (the clock stops) for a manual pick, then takes the auto pick
        run.time -= dt;
        run.forkWait += dt;
        if (offline || !s.labyrinthManual || run.forkWait >= labyrinthChoiceSeconds) chooseLabyrinthPath(labyrinthAutoPath(run));
        return;
      }
      if (s.hp < hpMaxEff) cr.gapOwed += dt; // owed to the next foe (refill-boost compensation)
      run.gap -= dt;
      if (run.gap > 0) return;
      final id = run.queue.removeAt(0);
      final m = monsters[id]!;
      final big = m.rank != 'normal';
      final hard = run.hardWave == run.wave && !big; // Treasure: a harder wave
      final en = makeEnemy(id, power, hpF: (big ? dungeonBossHp : dungeonMonHp) * (hard ? pathTreasureHp : 1),
          dmgF: (big ? dungeonBossDmg : dungeonMonDmg) * (hard ? pathTreasureDmg : 1), mod: run.mod, surge: run.surge);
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
          if (dungeonById(run.id).paths && labyrinthForks.contains(run.cleared)) {
            run.fork = List.of(labyrinthPaths);
            run.forkWait = 0;
            emit('dungeonFork', {'paths': run.fork, 'manual': s.labyrinthManual && !offline});
          }
        } else {
          run.gap = dungeonGapSeconds;
        }
      case FightResult.lost || FightResult.timeout:
        _endDungeon(false, 'defeat');
      case FightResult.none:
        break;
    }
  }

  /// The path the run takes on its own: Rest when HP or Qi runs low, Shortcut when the clock is tight,
  /// else Treasure.
  String labyrinthAutoPath(DungeonRun run) {
    final hp = hpMaxEff > 0 ? s.hp / hpMaxEff : 0.0, qi = s.qiMax > 0 ? s.qi / s.qiMax : 0.0;
    if (hp < 0.55 || qi < 0.35) return 'rest';
    final left = dungeonTimeLimit - run.time;
    final pace = run.cleared > 0 ? run.time / run.cleared : 10.0;
    // the boss counts as about three waves
    if (pace * (dungeonWaves - run.cleared + 3) > left * 0.85) return 'shortcut';
    return 'treasure';
  }

  /// Takes [path] at the D5 fork the run waits at (Treasure, Rest or Shortcut). False when no fork waits.
  bool chooseLabyrinthPath(String path) {
    final run = cr.run;
    if (run == null || run.fork == null || !run.fork!.contains(path)) return false;
    run.fork = null;
    run.paths.add(path);
    switch (path) {
      case 'treasure':
        run.lootMult *= pathTreasureLoot;
        run.hardWave = run.wave;
        run.queue.add(s.rng.pick(dungeonById(run.id).pool)); // +1 monster
      case 'rest':
        s.hp = math.min(hpMaxEff, s.hp + pathRestShare * hpMaxEff);
        s.qi = math.min(s.qiMax, s.qi + pathRestShare * s.qiMax);
      case 'shortcut':
        run.lootMult *= pathShortcutLoot;
        run.cleared = run.wave; // the next wave is skipped (it counts as cleared)
        run.wave++;
        _fillWave(run);
    }
    emit('dungeonPath', {'path': path});
    notice('path', switch (path) {
      'treasure' => ct('n.pathTreasure', 'Treasure path · harder wave'),
      'rest' => ct('n.pathRest', 'Rest path · +40% HP and Qi'),
      _ => ct('n.pathShortcut', 'Shortcut · a wave skipped'),
    });
    return true;
  }

  /// Choose the Void Labyrinth's paths yourself (Combat settings) or let the run pick them.
  void setLabyrinthManual(bool on) => s.labyrinthManual = on;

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
    if (d.tabled) {
      // D2 / D3 tables (04-Dungeons): a loss pays its share of the stacks; chance lines need a full clear
      final last = tier == d.tiers.length - 1;
      for (final r in d.drops) {
        final p = last ? r.chanceV : r.chance;
        if (tier < r.minTier || p <= 0) continue;
        if (p < 1 && (!full || !s.rng.chance(p))) continue;
        final n = roll(r.min, r.max) * (r.scaled ? mult * mod.materials * (r.id.startsWith('beast_core') ? mod.cores : 1) : 1);
        final id = switch (r.id) {
          '@egg' => dungeonEggId(d, tier),
          '@food' => s.rng.pick(r.pool),
          '@seed' => r.pool[math.min(tier, r.pool.length - 1)],
          _ => r.id,
        };
        put(id, n);
      }
      return (stones, items);
    }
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
    final share = (won ? 1.0 : dungeonLossShare * run.cleared / (dungeonWaves + 1)) * run.lootMult; // D5 paths
    final (stones, items) = _dungeonLoot(d, run.tier, share, run.mod, won);
    final gear = <int>[];
    var stars = 0, jade = 0;
    var first = false;
    if (won) {
      stars = 1 + (hpShare >= dungeonStar2Hp ? 1 : 0) + (run.time < dungeonStar3Seconds ? 1 : 0);
      _dungeonClearGear(d, run.tier, run.mod, items, gear);
      final st = dungeonStars(run.id);
      first = st[run.tier] == 0;
      if (first) {
        jade = d.tiers[run.tier].firstClearJade;
        _dungeonFirstClear(d, run.tier, items, gear); // guaranteed rare from the exclusive table
      }
      st[run.tier] = math.max(st[run.tier], stars);
    }
    s.stones += stones;
    s.jade += jade;
    _grantDungeonItems(items);
    final res = DungeonResult(id: run.id, tier: run.tier, won: won, firstClear: first, sweep: false, waves: run.cleared, stars: stars,
        seconds: run.time, hpShare: hpShare, qiShare: qiShare, items: items, stones: stones, jade: jade, gear: gear, paths: List.of(run.paths));
    cr.lastRun = res;
    s.activity = run.before == Activity.battle ? Activity.train : run.before;
    if (run.before == Activity.battle) s.routineReturnToBattle = s.autoRoutine;
    emit('dungeonEnd', {'result': res, 'why': why});
  }

  /// The gear of a clear (and of a sweep): D1 one roll of its table; D2 its guaranteed sword (50% a
  /// Flying Sword), the legendary roll (0.5%, pity 150) and the random manual; D3 and D4 none; D5 one T6
  /// roll and the Needle (8%, Tier V 15%). Frenzy adds a roll.
  void _dungeonClearGear(DungeonDef d, int tier, DungeonModifier mod, Map<String, int> items, List<int> gear) {
    for (var i = 0; i < 1 + mod.bossRolls; i++) {
      final g = d.swordTiers.isNotEmpty ? _dungeonSword(d, tier) : d.gearTier > 0 ? _dungeonGear(d) : null;
      if (g != null) gear.add(g.uid);
    }
    final gd = d.gearDrop;
    if (gd != null && s.rng.chance(tier == d.tiers.length - 1 ? d.gearDropChanceV : d.gearDropChance)) {
      final g = addGear(gd, Rarity.values[s.rng.weighted(dungeonRarityWeights)], ilvl: 4, src: d.name, drop: true);
      if (g != null) gear.add(g.uid);
    }
    if (d.legendary && _pityRoll('leg:${d.id}', dungeonLegendaryChance, dungeonLegendaryPity)) {
      final t = d.swordTiers[tier];
      final g = addGear(sswLegendaryByTier[t] ?? sswLegendary, Rarity.immortal, ilvl: 4, src: d.name);
      if (g != null) gear.add(g.uid);
      emit('legendary', {'id': g?.defId ?? sswLegendary});
    }
    final pool = d.manuals.where(isTechnique).toList();
    final p = tier == d.tiers.length - 1 ? d.manualChanceV : d.manualChance;
    if (pool.isNotEmpty && s.rng.chance(p)) {
      // Metal-weighted (06-Techniques Sources): Metal ids twice in the draw
      final draw = [for (final id in pool) ...((arts[id]?.element ?? cultivationMethods[id]?.element) == Elem.metal ? [id, id] : [id])];
      final id = s.rng.pick(draw);
      learnTechnique(id);
      items['@manual:$id'] = 1; // shown on F18; never added to the bag (see _grantDungeonItems)
      emit('manual', {'id': id});
    }
  }

  /// A tier's first-clear rare: D1 a Spirit Pearl, D2 the tier's Flying Sword (Earth), D3 an egg (Tier V:
  /// one tier up, the "Rare-rarity egg"), D4 a Star Orchid (Tier V: Nine-Leaf Immortal Grass), D5 a Void Core
  /// (Tier V: Void Weaver's Needle, Earth); D2's Tier V also teaches Thousand Blades.
  void _dungeonFirstClear(DungeonDef d, int tier, Map<String, int> items, List<int> gear) {
    final first = tier == d.tiers.length - 1 ? d.firstClearItemV ?? d.firstClearItem : d.firstClearItem;
    switch (first) {
      case '@flying':
        final id = flyingByTier[math.min(5, d.swordTiers[tier]) - 1] ?? flyingByTier[2]!;
        final g = addGear(id, Rarity.earth, ilvl: 4, src: ct('src.firstClear', '{place} · First clear', {'place': d.name}));
        if (g != null) gear.add(g.uid);
      case '@egg':
        final id = dungeonEggId(d, tier, rare: tier == d.tiers.length - 1);
        items[id] = (items[id] ?? 0) + 1;
      case '@needle':
        // D5 Tier V: Void Weaver's Needle, Earth
        final g = addGear(d.gearDrop!, Rarity.earth, ilvl: 4, src: ct('src.firstClear', '{place} · First clear', {'place': d.name}));
        if (g != null) gear.add(g.uid);
      default:
        items[first] = (items[first] ?? 0) + 1;
    }
    if (tier == d.tiers.length - 1 && d.tierVArt != null && isTechnique(d.tierVArt!)) {
      learnTechnique(d.tierVArt!);
      items['@manual:${d.tierVArt}'] = 1;
    }
  }

  /// The Spirit Beast Egg of a D3 clear: the tier of your realm (00-Registry: NS T4), one up at Tier V.
  String dungeonEggId(DungeonDef d, int tier, {bool rare = false}) {
    final t = (tierOfRealm(math.max(s.realm, d.unlockRealm)) + (rare || tier == d.tiers.length - 1 ? 1 : 0)).clamp(1, 9);
    return 'beast_egg_t$t';
  }

  /// D2's guaranteed sword at its tier's sword tier: half Flying Swords, else a Jian or Saber; Earth+ ×2
  /// weight (dungeon gear rolls at least Spirit).
  Item? _dungeonSword(DungeonDef d, int tier) {
    final r = Rarity.values[s.rng.weighted(dungeonRarityWeights)];
    final t = math.min(maxGearTier, d.swordTiers[tier]);
    final fly = flyingByTier[math.min(5, t) - 1];
    final id = fly != null && s.rng.chance(d.flyingShare) ? fly : (s.rng.chance(0.5) ? jianByTier : saberByTier)[t - 1];
    return addGear(id, r, ilvl: 4, src: d.name, drop: true);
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
    _dungeonClearGear(d, t, mod, items, gear);
    s.stones += stones;
    _grantDungeonItems(items);
    final res = DungeonResult(id: id, tier: t, won: true, firstClear: false, sweep: true, waves: dungeonWaves + 1, stars: dungeonStars(id)[t],
        seconds: 0, hpShare: s.hp / hpMaxEff, qiShare: s.qi / s.qiMax, items: items, stones: stones, jade: 0, gear: gear);
    cr.lastRun = res;
    emit('dungeonEnd', {'result': res, 'why': 'sweep'});
    return res;
  }

  /// Adds a clear's items to the bag ('@manual:' + id marks a technique already learned, shown on F18).
  void _grantDungeonItems(Map<String, int> items) {
    items.forEach((id, n) {
      if (!id.startsWith('@')) addItem(id, count: n);
    });
  }

  /// What a tier of an M2 dungeon pays (F17 loot strip): (item or '@sword'/'@flying'/'@egg', amount text
  /// base, chance) rows, the stones and the multiplier.
  List<({String id, int min, int max, double chance})> dungeonTable(String id, int tier) {
    final d = dungeonById(id);
    final last = tier == d.tiers.length - 1;
    final m = d.tiers[tier].rewardMult;
    return [
      for (final r in d.drops)
        if (tier >= r.minTier && (last ? r.chanceV : r.chance) > 0)
          (id: switch (r.id) { '@egg' => dungeonEggId(d, tier), '@food' => r.pool.first, '@seed' => r.pool[math.min(tier, r.pool.length - 1)], _ => r.id },
              min: r.scaled ? (r.min * m).round() : r.min, max: r.scaled ? (r.max * m).round() : r.max, chance: last ? r.chanceV : r.chance),
    ];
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
