// The Forge (content/08-Life-Skills "Forging", 05-Equipment "Enhancement", "Reforging", "Salvage";
// boards F43 Enhance, F45 Craft, F46 Reforge, F47 Salvage). Crafting runs on a worker slot; enhance
// (sim/gear.dart), reforge and salvage are instant actions that also give Forging XP.
part of '../sim.dart';

/// F47 "You get back": the pile's guaranteed returns plus the chances.
class SalvagePreview {
  final int items;
  final double stones;
  final int refining;
  final Map<String, int> ores;
  final double refiningChances; // expected extra Refining Stones (Mortal 30% each)
  final double daoExpected; // expected Dao Pattern Stones (Heaven 10%, Immortal 1)
  final double xp;
  /// Earth or better in the pile ("Confirm Earth+").
  final bool hasEarthPlus;
  const SalvagePreview(this.items, this.stones, this.refining, this.ores, this.refiningChances, this.daoExpected, this.xp, this.hasEarthPlus);
}

/// F46 reforge quote for one affix / accessory stat.
class ReforgeQuote {
  final String key;
  final double value;
  final List<double> range; // the roll range of its rarity band
  final int dao;
  final double stones;
  final double xp;
  final String? blocked;
  const ReforgeQuote(this.key, this.value, this.range, this.dao, this.stones, this.xp, this.blocked);
}

extension SimForge on Sim {
  bool get forgeUnlocked => skillUnlocked('forging');

  // ------------------------------------------------------------------ crafting (F45)
  /// Recipes of a tab (swords | armor | accessories | tools), M1 rows only.
  List<ForgeRecipe> forgeTab(String tab) => [for (final r in forgeRecipes) if (r.tab == tab) r];

  /// 'open' | 'locked' (Forging level) | 'owned' (a tool you have) | 'm2'.
  String forgeRecipeState(ForgeRecipe r) {
    if (r.m2) return 'm2';
    if (r.isTool && toolById(r.id)!.tier <= toolTier(toolById(r.id)!.skill)) return 'owned';
    return skillLevel('forging') >= r.level ? 'open' : 'locked';
  }

  /// Crafted rarity odds (Mortal, Spirit, Earth, Heaven): base + per Forging level over the recipe
  /// (board F45 at Forging 28 on a T2 recipe: 37 / 41.5 / 17.5 / 4). Smith I-IV (+2-5% forge quality)
  /// weigh the Spirit, Earth and Heaven bands up by that share before the odds are normalised.
  List<double> forgeRarityOdds(ForgeRecipe r) {
    final over = math.max(0, skillLevel('forging') - r.level);
    final q = 1 + honourBonus('forgeQuality');
    final o = [for (var i = 0; i < 4; i++) math.max(0.0, forgeRarityBase[i] + forgeRarityStep[i] * over) * (i > 0 ? q : 1)];
    final sum = o.fold<double>(0, (a, b) => a + b);
    return [for (final x in o) x / sum];
  }

  /// The signature drop a Robe recipe would take now (the one you hold most of), or null.
  String? _forgeSigPick(ForgeRecipe r) {
    if (r.anyOf.isEmpty) return null;
    String? best;
    for (final id in r.anyOf) {
      if (best == null || count(id) > count(best)) best = id;
    }
    return best;
  }

  /// What one craft needs that you don't have: {item or 'stones': how many more}.
  Map<String, double> forgeMissing(ForgeRecipe r) {
    final out = <String, double>{};
    r.inputs.forEach((k, v) {
      if (count(k) < v) out[k] = (v - count(k)).toDouble();
    });
    if (s.stones < r.stones) out['stones'] = r.stones - s.stones;
    if (r.anyOf.isNotEmpty && r.anyOf.every((id) => count(id) == 0)) out[r.anyOf.first] = 1;
    return out;
  }

  int forgeCraftsPossible(Job j) {
    final r = forgeRecipe(j.id)!;
    var n = r.stones > 0 ? (s.stones / r.stones).floor() : 1 << 30;
    r.inputs.forEach((k, v) => n = math.min(n, count(k) ~/ v));
    if (r.anyOf.isNotEmpty) n = math.min(n, r.anyOf.fold<int>(0, (a, id) => a + count(id)));
    return n;
  }

  /// Forge on [slot]: [count] crafts (null = repeat while the materials last).
  bool startForging(int slot, String recipeId, {int? count = 1, bool queue = false}) {
    final j = Job('forging', recipeId, target: count);
    return queue ? queueJob(slot, j) : setJob(slot, j);
  }

  void _forgeFinish(int slot, WorkerSlot w, Job j) {
    final r = forgeRecipe(j.id)!;
    final rng = s.wrng;
    if (r.isTool) {
      final p = toolById(r.id)!;
      if (p.tier > toolTier(p.skill)) _setToolTier(p.skill, p.tier); // pickaxe, axe or rod (sim/gathering.dart)
      _logOut('forging', r.id, 1);
      _gainSkillXp('forging', r.xp);
      emit('forged', {'slot': slot, 'id': r.id, 'tool': true});
      return;
    }
    var ri = rng.weighted(forgeRarityOdds(r));
    if (skillLevel('forging') >= forgeUpgradeLevel && ri < 3 && rng.chance(forgeUpgradeChance)) ri++;
    final rarity = Rarity.values[ri];
    // roll with the worker RNG so offline crafting replays exactly
    final main = s.rng;
    s.rng = Rng(rng.nextInt());
    final g = makeGear(r.id, rarity, ilvl: forgeItemLevel, src: ct('src.forged', 'Forged'));
    if (skillLevel('forging') >= forgeSmithLevel && !items[r.id]!.isAccessory && rng.chance(forgeSmithAffixChance)) {
      final extra = rollAffixes(items[r.id]!, Rarity.values[math.min(4, ri + 1)]);
      for (final e in extra.entries) {
        if (!g.affixes.containsKey(e.key) && g.affixes.length < 5) {
          g.affixes[e.key] = e.value;
          break;
        }
      }
    }
    s.rng = main;
    final it = addItem(r.id, rarity: rarity, stats: g.stats, affixes: g.affixes, ilvl: forgeItemLevel, src: ct('src.forged', 'Forged'));
    _logOut('forging', r.id, 1);
    _gainSkillXp('forging', r.xp);
    emit('forged', {'slot': slot, 'id': r.id, 'uid': it?.uid, 'r': ri});
  }

  // ------------------------------------------------------------------ enhance (F43; rules in sim/gear.dart)
  /// One strike at the Forge: sim/gear.dart's enhance + 10 × tier Forging XP.
  String forgeEnhance(int uid) {
    final it = itemByUid(uid);
    final r = enhance(uid);
    if (it != null && (r == 'success' || r == 'fail')) _gainSkillXp('forging', forgeXpEnhance * math.max(1, it.def.tier));
    return r;
  }

  /// "To +10": strikes until [target], the realm cap or out of materials. Returns the strikes made.
  int forgeEnhanceTo(int uid, int target) {
    var n = 0;
    while (n < 200) {
      final it = itemByUid(uid);
      if (it == null || it.enh >= target) break;
      final r = forgeEnhance(uid);
      if (r == 'blocked' || r == 'short') break;
      n++;
    }
    return n;
  }

  // ------------------------------------------------------------------ reforge (F46)
  /// Reforge I opens with Forging (FE); Reforge II (lock affixes, pick of 3) is VB 1 / v1.0.
  bool get reforgeUnlocked => forgeUnlocked && s.realm >= 3;

  /// The roll range of [key] on [it] for its rarity band (gear affix or accessory stat).
  List<double> reforgeRange(Item it, String key) {
    final d = it.def, t = math.max(1, d.tier), r = it.rarity.index;
    if (d.isAccessory) {
      final st = accessoryPools[d.kind]!.firstWhere((a) => a.id == key);
      final rg = accessoryRanges[st.kind]![r];
      if (st.kind == StatKind.mult) return [rg[0] + accMultTierShift * (t - 1), rg[1] + accMultTierShift * (t - 1)];
      return [rg[0] * (1 + accPctTierShift * (t - 1)), rg[1] * (1 + accPctTierShift * (t - 1))];
    }
    final rg = affixById(key).range(t);
    final floor = affixRollFloor[r];
    return [rg[0] + (rg[1] - rg[0]) * floor, rg[1]];
  }

  /// Spirit Stones of one Reforge I on [it]: half its last enhancement strike, at least the +5 strike, at
  /// its tier (a T3 piece: +0..+6 20.6K-39K, +10 627K).
  double reforgeStones(Item it) {
    final last = it.enh > 0 ? reforgeLastStrikeShare * enhanceStones[math.min(it.enh, enhanceStones.length) - 1] : 0.0;
    return math.max(enhanceStones[reforgeEnhanceIndex], last) * math.pow(tierCostGrowth, math.max(1, it.def.tier) - 1).toDouble();
  }

  ReforgeQuote reforgeQuote(int uid, String key) {
    final it = itemByUid(uid);
    if (it == null || !it.isGear) return ReforgeQuote(key, 0, const [0, 0], 0, 0, 0, ct('why.notGear', 'Not gear'));
    final t = math.max(1, it.def.tier);
    final stones = reforgeStones(it);
    final xp = forgeXpReforge * t;
    final has = it.def.isAccessory ? it.stats.containsKey(key) : it.affixes.containsKey(key);
    String? blocked;
    if (!reforgeUnlocked) {
      blocked = ct('why.forgeOpens', 'The Forge opens at {realm} {lv}', {'realm': realmNameOf(3), 'lv': 1});
    } else if (!has) {
      blocked = ct('why.noSuchStat', 'No such stat');
    } else if (count('dao_pattern_stone') < reforgeDao) {
      blocked = ct('why.needsDaoStone', 'Needs a Dao Pattern Stone');
    } else if (s.stones < stones) {
      blocked = ct('why.noStones', 'Not enough Spirit Stones');
    }
    final v = (it.def.isAccessory ? it.stats[key] : it.affixes[key]) ?? 0;
    return ReforgeQuote(key, v, has ? reforgeRange(it, key.split('.').first) : const [0, 0], reforgeDao, stones.toDouble(), xp, blocked);
  }

  /// Reforge I: reroll the value of one affix/accessory stat within its range ([type] false), or its type
  /// (a new one from the slot's pool, [type] true). Never changes rarity, main stat or the stat count.
  /// Returns the new key (same key on a value reroll), or null if blocked.
  String? reforge(int uid, String key, {bool type = false}) {
    final q = reforgeQuote(uid, key);
    if (q.blocked != null) return null;
    final it = itemByUid(uid)!;
    final d = it.def;
    removeItem('dao_pattern_stone', reforgeDao);
    s.stones -= q.stones;
    final target = d.isAccessory ? it.stats : it.affixes;
    final old = target[key]!;
    var newKey = key;
    if (type) {
      if (d.isAccessory) {
        final pool = [for (final a in accessoryPools[d.kind]!) if (!target.containsKey(a.id)) a];
        if (pool.isNotEmpty) newKey = pool[s.rng.nextInt() % pool.length].id;
      } else {
        final present = {for (final k in target.keys) k.split('.').first};
        final pool = [for (final a in gearAffixes) if ((!a.robeOnly || d.kind == ItemKind.robe) && !present.contains(a.id)) a];
        if (pool.isNotEmpty) {
          final a = pool[s.rng.nextInt() % pool.length];
          newKey = a.id == 'elemPct' ? 'elemPct.${Elem.values[1 + s.rng.nextInt() % 5].name}' : a.id;
        }
      }
    }
    final rg = reforgeRange(it, newKey.split('.').first);
    var v = s.rng.range(rg[0], rg[1]);
    final isMult = d.isAccessory && isMultStat(newKey);
    v = newKey == 'spd' ? v.roundToDouble() : isMult ? (v * 100).roundToDouble() / 100 : (v * 1000).roundToDouble() / 1000;
    if (newKey != key) target.remove(key);
    target[newKey] = v;
    final log = s.reforgeLog.putIfAbsent(uid, () => []);
    log.add(v);
    if (log.length > 3) log.removeAt(0);
    invalidateGear();
    _gainSkillXp('forging', q.xp);
    emit('reforge', {'uid': uid, 'from': key, 'to': newKey, 'old': old, 'value': v, 'type': type});
    return newKey;
  }

  // ------------------------------------------------------------------ salvage pile (F47)
  /// Gear you may salvage: not equipped, not locked.
  List<Item> get salvageCandidates => [for (final it in s.bag) if (it.isGear && !it.locked && !isKept(it.uid)) it]; // loadout pieces are kept (sim/loadouts.dart)

  SalvagePreview salvagePreview(List<int> uids) {
    var stones = 0.0, refChance = 0.0, dao = 0.0, xp = 0.0;
    var ref = 0, n = 0;
    var earth = false;
    final ores = <String, int>{};
    final bonus = skillLevel('forging') >= forgeSalvageLevel ? 1 + forgeSalvageBonus : 1.0;
    for (final uid in uids) {
      final it = itemByUid(uid);
      if (it == null || !it.isGear || it.locked || isKept(uid)) continue;
      final v = salvageValue(it);
      n++;
      stones += v.stones * bonus;
      ref += v.refining;
      refChance += v.refiningChance;
      dao += v.daoChance;
      if (v.ore != null) ores[v.ore!] = (ores[v.ore!] ?? 0) + 1;
      if (it.rarity.index >= Rarity.earth.index) earth = true;
      xp += forgeXpSalvage * math.max(1, it.def.tier);
    }
    return SalvagePreview(n, stones, ref, ores, refChance, dao, forgeUnlocked ? xp : 0, earth);
  }

  /// Salvages the pile (sim/gear.dart's rules), +25% stones at Forging 50, 2 × tier Forging XP each.
  /// Returns the number salvaged.
  int salvageMany(List<int> uids) {
    var n = 0;
    final bonus = skillLevel('forging') >= forgeSalvageLevel ? forgeSalvageBonus : 0.0;
    for (final uid in uids) {
      final it = itemByUid(uid);
      if (it == null) continue;
      final v = salvageValue(it);
      if (!salvage(uid)) continue;
      n++;
      if (bonus > 0) s.stones += v.stones * bonus;
      if (forgeUnlocked) _gainSkillXp('forging', forgeXpSalvage * math.max(1, it.def.tier));
    }
    if (n > 0) emit('salvagedPile', {'n': n});
    return n;
  }
}
