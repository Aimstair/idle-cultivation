// Alchemy (content/07-Alchemy, board F42): recipes by Alchemy level, the success roll, pill quality
// grades 0-3 (stored in the pill's stats['grade'], which breakthroughs read), furnaces, optional
// fuel, batches, the guaranteed first Foundation Pill, and the timed pill buffs (Qi buff pills,
// combat pills). Runs on a worker slot; failures give 50% XP and return rare boss drops.
part of '../sim.dart';

/// F42 quality panel: odds per grade (Low, Mid, High, Perfect), summing to 1.
class QualityOdds {
  final List<double> odds;
  const QualityOdds(this.odds);
}

/// F42 success line: "61% success · 55 base +1 lvl +5 furnace (+fuel)".
class AlchemyQuote {
  final double chance, base, level, furnace, fuel;
  final QualityOdds quality;
  final double seconds;
  final int batchMax;
  /// Missing ingredients for one craft × batch: {item: how many more}.
  final Map<String, int> missing;
  const AlchemyQuote(this.chance, this.base, this.level, this.furnace, this.fuel, this.quality, this.seconds, this.batchMax, this.missing);
}

extension SimAlchemy on Sim {
  FurnaceDef get furnaceDef => furnaces[s.furnace.clamp(0, furnaces.length - 1)];
  FurnaceDef? get nextFurnace => s.furnace + 1 < furnaces.length ? furnaces[s.furnace + 1] : null;

  /// Why the next furnace can't be built ('Needs Alchemy 15', 'Not enough Spirit Stones', ...), or null.
  String? furnaceUpgradeBlock() {
    final f = nextFurnace;
    if (f == null) return ct('why.bestFurnace', 'The best furnace in this version');
    if (skillLevel('alchemy') < f.level) return ct('why.needsAlchemy', 'Needs Alchemy {lv}', {'lv': f.level});
    if (s.stones < f.stones) return ct('why.noStones', 'Not enough Spirit Stones');
    for (final e in f.materials.entries) {
      if (count(e.key) < e.value) return ct('why.needsItem', 'Needs {item} ×{n}', {'item': items[e.key]!.name, 'n': e.value});
    }
    return null;
  }

  /// Builds the next furnace (a permanent upgrade, kept through Rebirth).
  bool upgradeFurnace() {
    if (furnaceUpgradeBlock() != null) return false;
    final f = nextFurnace!;
    s.stones -= f.stones;
    f.materials.forEach(removeItem);
    s.furnace++;
    emit('furnaceUp', {'id': f.id});
    return true;
  }

  void setAutoFuel(bool on) => s.autoFuel = on;

  String? _fuelWoodOfTier(int tier) => fuelWood.entries.where((e) => e.value == tier).firstOrNull?.key;

  /// Auto-fuel: the best wood in stock up to the recipe's tier (0 = no fuel).
  int _fuelTierFor(AlchemyRecipe r) {
    if (!s.autoFuel) return 0;
    for (var t = r.tier; t >= 1; t--) {
      final w = _fuelWoodOfTier(t);
      if (w != null && count(w) >= fuelPerCraft) return t;
    }
    return 0;
  }

  /// Success: base + 1%/level over the recipe + furnace + fuel + honours; cap 95% (100% at 30+ levels over).
  double alchemySuccess(AlchemyRecipe r, {int fuelTier = 0}) {
    final over = skillLevel('alchemy') - r.level;
    final c = r.success + alchemyLevelStep * over + furnaceDef.success + fuelSuccessStep * math.min(fuelTier, r.tier) +
        (fuelTier > 0 ? seasonedWoodBonus : 0) + // Seasoned Wood (Woodcutting 50, sim/gathering.dart)
        honourBonus('pillSuccess'); // Alchemist I-IV (+2-5 points), the Master Alchemist title (+3)
    return c.clamp(0.0, over >= alchemyFullCapLevels ? 1.0 : alchemySuccessCap);
  }

  /// Quality shift in points (0.01 = 1%): levels over the recipe, furnace, fuel, Alchemy 25 perk.
  double alchemyShift(AlchemyRecipe r, {int fuelTier = 0}) {
    final over = math.max(0, skillLevel('alchemy') - r.level);
    var sh = alchemyLevelShift * over + furnaceDef.shift + fuelShiftStep * math.min(fuelTier, r.tier);
    if (skillLevel('alchemy') >= alchemyQualityLevel) sh += alchemyQualityBonus;
    return sh;
  }

  QualityOdds alchemyQuality(AlchemyRecipe r, {int fuelTier = 0}) {
    final sh = alchemyShift(r, fuelTier: fuelTier);
    final sage = skillLevel('alchemy') >= alchemySageLevel ? alchemySagePerfect : 0.0;
    var low = pillGradeOdds[0], mid = pillGradeOdds[1];
    var taken = sh;
    final fromLow = math.min(low, taken);
    low -= fromLow;
    taken -= fromLow;
    final fromMid = math.min(mid, taken);
    mid -= fromMid;
    final moved = fromLow + fromMid;
    var perfect = pillGradeOdds[3] + moved * qualityShiftToPerfect + sage;
    final cap = perfectCap + sage;
    var high = pillGradeOdds[2] + moved * (1 - qualityShiftToPerfect);
    if (perfect > cap) {
      high += perfect - cap;
      perfect = cap;
    }
    return QualityOdds([low, mid, high, perfect]);
  }

  /// Craft time: recipe × furnace, −20% at Alchemy 75 (before the Pendant's × Life-skill speed).
  double alchemyCraftSeconds(AlchemyRecipe r) {
    var t = r.seconds * furnaceDef.timeMult;
    if (skillLevel('alchemy') >= alchemyFastLevel) t *= alchemyFastMult;
    return t;
  }

  /// Crafts the bag can pay for right now (ingredients × batch).
  int alchemyCraftsPossible(Job j) {
    final r = alchemyRecipes[j.id]!;
    var n = 1 << 30;
    r.inputs.forEach((k, v) => n = math.min(n, count(k) ~/ (v * j.batch)));
    return n;
  }

  AlchemyQuote alchemyQuote(String id, {int batch = 1}) {
    final r = alchemyRecipes[id]!;
    final fuel = _fuelTierFor(r);
    final missing = <String, int>{};
    r.inputs.forEach((k, v) {
      final need = v * batch - count(k);
      if (need > 0) missing[k] = need;
    });
    return AlchemyQuote(alchemySuccess(r, fuelTier: fuel), r.success, alchemyLevelStep * (skillLevel('alchemy') - r.level),
        furnaceDef.success, fuelSuccessStep * math.min(fuel, r.tier), alchemyQuality(r, fuelTier: fuel),
        alchemyCraftSeconds(r) / math.max(0.01, gearLifeMult), furnaceDef.batch, missing);
  }

  /// Brew on [slot]: [count] crafts (null = repeat until the ingredients run out), [batch] up to the furnace.
  bool startAlchemy(int slot, String recipeId, {int? count, int batch = 1, bool queue = false}) {
    final j = Job('alchemy', recipeId, target: count, batch: batch.clamp(1, furnaceDef.batch));
    return queue ? queueJob(slot, j) : setJob(slot, j);
  }

  void _alchemyFinish(int slot, WorkerSlot w, Job j) {
    final r = alchemyRecipes[j.id]!;
    final rng = s.wrng;
    final guaranteed = r.id == 'foundation_pill' && !s.firstFoundationCrafted;
    final ok = guaranteed || rng.chance(alchemySuccess(r, fuelTier: w.fuelTier));
    if (!ok) {
      // ingredients are spent; rare boss drops come back (07-Alchemy "Success rate")
      for (final e in r.inputs.entries) {
        if (_isBossDrop(e.key)) addItem(e.key, count: e.value * j.batch);
      }
      _gainSkillXp('alchemy', r.xp * j.batch * alchemyFailXp);
      // Pill Residue, the Spirit Field fertilizer: 1 per failed pill, ×2 for gate pills (07-Alchemy)
      addItem('pill_residue', count: j.batch * (r.kind == 'gate' ? 2 : 1));
      emit('brewFailed', {'slot': slot, 'id': r.id});
      return;
    }
    var made = 0;
    final grades = <int>[];
    for (var b = 0; b < j.batch; b++) {
      final g = guaranteed ? 1 : rng.weighted(alchemyQuality(r, fuelTier: w.fuelTier).odds);
      var n = 1;
      if (skillLevel('alchemy') >= alchemyExtraLevel && rng.chance(alchemyExtraChance)) n++;
      addItem(r.id, count: n, stats: {'grade': g.toDouble()});
      made += n;
      grades.add(g);
    }
    if (guaranteed) s.firstFoundationCrafted = true;
    _logOut('alchemy', r.id, made.toDouble());
    _gainSkillXp('alchemy', r.xp * j.batch);
    emit('brewed', {'slot': slot, 'id': r.id, 'n': made, 'grades': grades});
  }

  bool _isBossDrop(String id) => maps.any((m) => m.bossSig.containsKey(id));

  /// Where an ingredient comes from (F42 "Need 1 Frost Qilin Horn: defeat the Frost Qilin · Frozen
  /// Abyss, Region 3 (GC 8)"): the first boss, map or Mining node that yields it.
  String? ingredientSource(String id) {
    final herb = herbDef(id);
    if (herb != null && herb.id == id && fieldsUnlocked) return ct('src.fields', 'Spirit Fields · Farming {lv}', {'lv': herb.level});
    for (final m in maps) {
      if (m.bossSig.containsKey(id)) {
        return ct('src.boss', 'defeat the {boss} · {map}, Region {region} ({realm} {lv})',
            {'boss': monsters[m.boss]!.name, 'map': m.name, 'region': m.region, 'realm': realmAbbr(m.minRealm), 'lv': m.minLevel});
      }
    }
    for (final m in maps) {
      if (m.materials.containsKey(id) || m.rareMaterials.containsKey(id)) {
        return ct('src.mapDrops', '{map} drops ({realm} {lv})', {'map': m.name, 'realm': realmAbbr(m.minRealm), 'lv': m.minLevel});
      }
    }
    final n = miningNodes.where((x) => x.ore == id && !x.m2).firstOrNull;
    if (n != null) return ct('src.mining', 'Mining {lv} · {node}', {'lv': n.level, 'node': n.name});
    if (alchemyRecipes.containsKey(id)) return ct('src.alchemy', 'Alchemy {lv}', {'lv': alchemyRecipes[id]!.level});
    return null;
  }

  // ------------------------------------------------------------------ pills: grades, buffs, use
  /// Effect multiplier of a pill stack: Low ×0.8 · Mid ×1.0 · High ×1.2 · Perfect ×1.5 (ungraded = Mid),
  /// × Pill Encyclopedia's +3% pill effect.
  double pillEffect(Item it) => pillGradeEffect[(it.stats['grade'] ?? 1).round().clamp(0, 3)] * honourPillEffectMult;

  /// Owned count of [id] per grade (0-3; ungraded pills count as Mid for effects, Low for gates).
  List<int> pillGrades(String id) {
    final out = [0, 0, 0, 0];
    for (final it in s.bag) {
      if (it.defId == id && it.count > 0) out[(it.stats['grade'] ?? 0).round().clamp(0, 3)] += it.count;
    }
    return out;
  }

  /// Seconds left on a buff (pill buff id or 'qi_surge'), 0 when off.
  double buffLeft(String id) => s.buffs[id] ?? 0;

  /// Multiplier of the timed buffs on [stat] (qi | atk | def | spd | hp): pill buffs, Qi Surge, the meal
  /// (sim/cooking.dart; meals stack with pills).
  double buffMult(String stat) {
    if (s.buffs.isEmpty) return 1;
    var m = 1 + mealBonus(stat);
    s.buffs.forEach((id, left) {
      if (left <= 0) return;
      final b = pillBuffs[id];
      if (b != null && b.stat == stat) m *= 1 + (s.buffPow[id] ?? b.value);
      if (id == 'qi_surge' && stat == 'qi') m *= qiSurgeMult;
    });
    return m;
  }

  /// Takes a buff pill (best grade first). One Qi buff at a time: a stronger one replaces a weaker one,
  /// the same one extends it; a weaker one is refused. Combat pills each run on their own.
  bool useBuffPill(String id) {
    final b = pillBuffs[id];
    if (b == null || count(id) == 0) return false;
    Item? best;
    for (final it in s.bag) {
      if (it.defId == id && it.count > 0 && (best == null || pillEffect(it) > pillEffect(best))) best = it;
    }
    final pow = b.value * pillEffect(best!);
    if (b.stat == 'qi') {
      for (final other in pillBuffs.values.where((x) => x.stat == 'qi' && x.id != id)) {
        if (buffLeft(other.id) > 0) {
          if ((s.buffPow[other.id] ?? other.value) > pow) return false; // a stronger one is running
          s.buffs.remove(other.id);
          s.buffPow.remove(other.id);
        }
      }
    }
    final same = buffLeft(id) > 0;
    s.buffs[id] = (same ? buffLeft(id) : 0) + b.seconds;
    s.buffPow[id] = same ? math.max(s.buffPow[id] ?? 0, pow) : pow;
    best.count--;
    if (best.count <= 0) s.bag.remove(best);
    emit('buffStarted', {'id': id, 'seconds': s.buffs[id], 'pow': s.buffPow[id]});
    return true;
  }

  /// One entry point for the Bag/pouch "Use" button: buff pills, baths, restoration and injury pills,
  /// the treasure map.
  bool useConsumable(String id) {
    if (pillBuffs.containsKey(id)) return useBuffPill(id);
    if (isMeal(id)) return eatMeal(id); // meals (sim/cooking.dart)
    if (baths.containsKey(id)) return useBath(id);
    return useItem(id);
  }

  /// Real-time buff timers (they run offline too).
  void _buffTick(double dt) {
    if (s.buffs.isEmpty) return;
    String? ended;
    s.buffs.updateAll((k, v) => v - dt);
    s.buffs.removeWhere((k, v) {
      if (v > 0) return false;
      ended = k;
      s.buffPow.remove(k);
      return true;
    });
    if (ended != null && ended!.startsWith(mealBuffPrefix)) s.hp = math.min(s.hp, hpMaxEff); // a Max HP meal ran out (sim/cooking.dart)
    if (ended != null) emit('buffEnded', {'id': ended});
  }
}
