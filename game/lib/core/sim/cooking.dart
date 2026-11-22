// Cooking (content/08-Life-Skills "Cooking"; screen follows F41, 14-UI-Tutorial "Skill detail"): meals
// and pet food cooked on a worker slot (fuel-free), the burn chance, the perks, and the meals themselves:
// one meal active at a time, a real-time buff kept in GameState.buffs as 'meal:<id>' (so it ticks
// online and offline with the pill buffs, and Rebirth leaves it behind). Meal buffs stack with pills.
part of '../sim.dart';

extension SimCooking on Sim {
  // ------------------------------------------------------------------ recipes
  /// A recipe whose ingredients this build doesn't have yet (Beast Cores T5-T6 come with later maps).
  bool cookSealed(CookRecipe r) => r.inputs.keys.any((k) => !items.containsKey(k));

  /// 'open' | 'locked' (Cooking level) | 'sealed'.
  String cookRecipeState(CookRecipe r) => cookSealed(r) ? 'sealed' : skillLevel('cooking') >= r.level ? 'open' : 'locked';

  /// Burn chance: 20% at the recipe's level, −1% per level above it, 0% at +20 (× the remote tunable).
  double cookBurnChance(CookRecipe r) {
    final over = math.max(0, skillLevel('cooking') - r.level);
    return (math.max(0.0, cookBurnBase - cookBurnStep * over) * Tunables.get('cook_burn_mult').toDouble()).clamp(0.0, 1.0);
  }

  /// Cook time with the Cooking 75 perk (before speed multipliers).
  double cookSeconds(CookRecipe r) => r.seconds * (skillLevel('cooking') >= cookFastLevel ? cookFastMult : 1);

  /// Expected dishes per cook (Cooking 25: 10% chance of 2) before burns.
  double get cookPerCraft => 1 + (skillLevel('cooking') >= cookTwoLevel ? cookTwoChance : 0);

  /// How many cooks the stock pays for.
  int cookCraftsPossible(Job j) {
    final r = cookRecipes[j.id]!;
    var n = 1 << 30;
    r.inputs.forEach((k, v) => n = math.min(n, count(k) ~/ v));
    return n;
  }

  /// What one cook needs that you don't have: {item: how many more}.
  Map<String, int> cookMissing(CookRecipe r) => {
        for (final e in r.inputs.entries)
          if (count(e.key) < e.value) e.key: e.value - count(e.key),
      };

  /// Cook [recipeId] on [slot]: [count] cooks (null = while the ingredients last).
  bool startCooking(int slot, String recipeId, {int? count, bool queue = false}) {
    final j = Job('cooking', recipeId, target: count);
    return queue ? queueJob(slot, j) : setJob(slot, j);
  }

  void _cookFinish(int slot, WorkerSlot w, Job j) {
    final r = cookRecipes[j.id]!;
    final rng = s.wrng;
    final burnt = rng.chance(cookBurnChance(r));
    if (burnt) {
      _gainSkillXp('cooking', r.xp * cookBurnXp);
      emit('cookBurnt', {'slot': slot, 'id': r.id});
      return;
    }
    var n = 1;
    if (skillLevel('cooking') >= cookTwoLevel && rng.chance(cookTwoChance)) n = 2;
    addItem(r.id, count: n);
    _logOut('cooking', r.id, n.toDouble());
    if (r.isMeal) _ctr('meal.${r.id}', n.toDouble()); // the Gourmet achievement (sim/honours.dart)
    _gainSkillXp('cooking', r.xp);
    emit('cooked', {'slot': slot, 'id': r.id, 'n': n});
  }

  // ------------------------------------------------------------------ meals
  /// The active meal's recipe, or null.
  CookRecipe? get activeMeal {
    for (final e in s.buffs.entries) {
      if (e.key.startsWith(mealBuffPrefix) && e.value > 0) return cookRecipes[e.key.substring(mealBuffPrefix.length)];
    }
    return null;
  }

  /// Seconds left on the active meal (0 when none).
  double get mealLeft {
    final m = activeMeal;
    return m == null ? 0 : s.buffs['$mealBuffPrefix${m.id}'] ?? 0;
  }

  /// Effect scale of meals: Imperial Chef (Cooking 99) +10%, the Gourmet achievement +5%.
  double get mealEffectMult => (1 + (skillLevel('cooking') >= cookChefLevel ? cookChefEffect : 0)) * (1 + honourBonus('mealEffect'));

  /// Duration of a meal: Cooking 50 +25%, the Chef achievements, the remote tunable.
  double mealSeconds(CookRecipe r) =>
      r.buffSeconds * (1 + (skillLevel('cooking') >= cookLongLevel ? cookLongBonus : 0) + honourBonus('mealTime')) *
      Tunables.get('meal_duration_mult').toDouble();

  /// The active meal's bonus on [stat] (hp | qi | atk | def | spd | critDmg | gather | fire); 'all' counts
  /// for HP, ATK, DEF and SPD. +0.15 = +15%.
  double mealBonus(String stat) {
    if (s.buffs.isEmpty) return 0;
    final m = activeMeal;
    if (m == null) return 0;
    final pow = s.buffPow['$mealBuffPrefix${m.id}'] ?? 1;
    final all = const {'atk', 'def', 'spd', 'hp'}.contains(stat) ? m.buff['all'] ?? 0 : 0.0;
    return ((m.buff[stat] ?? 0) + all) * pow;
  }

  bool isMeal(String id) => cookRecipes[id]?.isMeal ?? false;

  /// Eats a meal from the bag: one meal at a time (another meal replaces it; the same one adds its time).
  bool eatMeal(String id) {
    final r = cookRecipes[id];
    if (r == null || !r.isMeal || count(id) == 0) return false;
    final key = '$mealBuffPrefix$id';
    final same = (s.buffs[key] ?? 0) > 0;
    s.buffs.removeWhere((k, v) => k.startsWith(mealBuffPrefix) && k != key);
    s.buffPow.removeWhere((k, v) => k.startsWith(mealBuffPrefix) && k != key);
    s.buffs[key] = (same ? s.buffs[key]! : 0) + mealSeconds(r);
    s.buffPow[key] = mealEffectMult;
    s.hp = math.min(s.hp, hpMaxEff); // a replaced Max HP meal
    removeItem(id, 1);
    emit('mealEaten', {'id': id, 'seconds': s.buffs[key]});
    return true;
  }

  /// The meal the Cooking screen's Eat button eats: the best one in the bag (highest level).
  String? get bestMealInBag {
    CookRecipe? best;
    for (final r in meals) {
      if (count(r.id) > 0 && (best == null || r.level > best.level)) best = r;
    }
    return best?.id;
  }
}
