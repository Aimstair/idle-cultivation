// Achievements (Honours, board F55) and titles (11-Quests §4-5, board F31 title row). An achievement
// completes once (it is never lost, even if the condition later stops holding) and its bonus applies
// once claimed (14-UI-Tutorial decision). Bonuses are additive and kept through Rebirth (eternal).
// One title is equipped at a time; its small bonus adds to the achievements'. Every system reads its
// key through honourBonus() (the applied keys are listed in content/quests.dart honourAppliedKeys; only
// the Sect Merit key waits, for the Sect, which is not in v1.0).
part of '../sim.dart';

extension SimHonours on Sim {
  // ------------------------------------------------------------------ progress
  /// (value, target) of an achievement now.
  (double, double) achProgress(AchDef a) {
    double c(String k) => q.c[k] ?? 0;
    final best = questBestPos;
    (double, double) reach(int r) => best >= ladderPos(r, 1) ? (1, 1) : (0, 1);
    (double, double) n(double v, double t) => (math.min(v, t), t);
    int bodyBest() => math.max(s.bodyStage, c('bodyBest').toInt());
    int skill(String id) => s.skillLv[id] ?? (id == 'mining' || id == 'alchemy' || id == 'forging' ? 1 : 0);
    switch (a.id) {
      case 'first_breath':
        return reach(1);
      case 'boundless_sea':
        return reach(2);
      case 'foundation_laid':
        return reach(3);
      case 'golden_core':
        return reach(4);
      case 'nascent_soul':
        return reach(5);
      case 'soul_forged':
        return reach(6);
      case 'beyond_void':
        return reach(7);
      case 'mahayana':
        return reach(8);
      case 'on_the_brink':
        return reach(9);
      case 'stubborn_heart':
        return n(c('btFail'), 10);
      case 'heaven_defying':
        return n(c('heavenDefying'), 1);
      case 'endless_meditation':
        return n(c('medTaps'), 1000);
      case 'bitter_lesson':
        return n(c('injuriesSurvived'), 1);
      case 'razors_edge':
        return n(c('razor'), 1);
      case 'brimming_vessel':
        return n(c('brimming'), 50);
      case 'closed_door_hermit':
        return n(c('medSec') / 3600, 24);
      case 'iron_discipline':
        return n(c('trainSec') / 3600, 24);
      case 'copper_skin':
        return n(bodyBest().toDouble(), 1);
      case 'iron_bone':
        return (bodyBest() >= 2 ? 1 : 0, 1);
      case 'silver_marrow':
        return (bodyBest() >= 3 ? 1 : 0, 1);
      case 'jade_flesh':
        return (bodyBest() >= 4 ? 1 : 0, 1);
      case 'golden_body':
        return (bodyBest() >= 5 ? 1 : 0, 1);
      case 'diamond_vajra':
        return (bodyBest() >= 6 ? 1 : 0, 1);
      case 'well_rounded':
        return n(exercises.keys.where((e) => (s.mastery[e] ?? 0) >= 25).length.toDouble(), exercises.length.toDouble());
      case 'grandmaster_body':
        return n(exercises.keys.fold<int>(0, (m, e) => math.max(m, s.mastery[e] ?? 0)).toDouble(), 99);
      case 'bath_lover':
        return n(c('baths'), 100);
      case 'unbroken_body':
        return n(c('unbroken'), 1);
      case 'perfect_routine':
        return n(c('perfectRoutine'), 1);
      case 'a_new_life':
        return n(s.rebirths.toDouble(), 1);
      case 'old_soul':
        return n(s.rebirths.toDouble(), 5);
      case 'eternal_wanderer':
        return n(s.rebirths.toDouble(), 20);
      case 'prodigy_reborn':
        return n(c('prodigy'), 1);
      case 'deep_root':
        return n(c('deepRoot'), 1);
      case 'first_blood':
        return n(s.kills.toDouble(), 100);
      case 'slayer':
        return n(s.kills.toDouble(), 10000);
      case 'calamity':
        return n(s.kills.toDouble(), 1e6);
      case 'boss_hunter':
        return n(maps.take(8).where((m) => s.firstClears.contains(m.id)).length.toDouble(), 8);
      // maps 9-17 (v1.0) and 18-26 (M3): only maps in this build count, so the row finishes once all nine
      // exist and their bosses have fallen
      case 'bane_of_beasts':
        return n(maps.skip(8).take(9).where((m) => s.firstClears.contains(m.id)).length.toDouble(), 9);
      case 'heavens_executioner':
        return n(maps.skip(17).take(9).where((m) => s.firstClears.contains(m.id)).length.toDouble(), 9);
      case 'vipers_bane':
        return n(c('boss.map01'), 100);
      case 'five_phases':
        final els = {for (final m in maps) if (s.firstClears.contains(m.id)) m.element};
        return n(els.length.toDouble(), 5);
      case 'untouchable':
        return n(c('untouchable'), 1);
      case 'thunder_walker':
        return n(c('tribFirstTry'), 3);
      case 'tower_climber':
        return n(c('towerBest'), 50);
      case 'tower_master':
        return n(c('towerBest'), 200);
      case 'lucky_find':
        return (c('heavenItem') > 0 || s.bag.any((i) => i.rarity.index >= Rarity.heaven.index) ? 1 : 0, 1);
      case 'immortals_favor':
        return (c('immortalItem') > 0 || s.bag.any((i) => i.rarity == Rarity.immortal) ? 1 : 0, 1);
      case 'master_smith':
        return (c('enh15') > 0 || s.bag.any((i) => i.enh >= 15) ? 1 : 0, 1);
      case 'hoarders_regret':
        return n(s.manualSalvages.toDouble(), 200);
      case 'recycler':
        return n(c('salvaged'), 1000);
      case 'dungeon_diver':
        return n(c('dungeonWon'), 100);
      case 'secret_realm':
        return n(dungeons.take(5).where((d) => (s.dungeonStars[d.id]?.lastOrNull ?? 0) > 0).length.toDouble(), 5);
      case 'jack_of_all':
        return n(const ['mining', 'woodcutting', 'fishing', 'farming', 'alchemy', 'cooking', 'forging'].where((k) => skill(k) >= 50).length.toDouble(), 7);
      case 'beast_tamer':
        return n(s.pets.owned.length.toDouble(), 5);
      case 'menagerie':
        return n(s.pets.owned.length.toDouble(), pets.length.toDouble());
      case 'scholar':
        return n((s.knownArts.length + s.knownMethods.length).toDouble(), 10);
      case 'library_dao':
        return n((s.knownArts.length + s.knownMethods.length).toDouble(), (artsInGame + methodsInGame).toDouble());
      case 'pill_encyclopedia':
        final pills = alchemyRecipes.keys.toList();
        return n(pills.where((p) => c('brew.$p') > 0).length.toDouble(), pills.length.toDouble());
      case 'gourmet':
        return n(meals.where((m) => c('meal.${m.id}') > 0).length.toDouble(), meals.length.toDouble()); // sim/cooking.dart
      case 'sword_collector':
        final types = {for (final i in s.bag) if (i.def.kind == ItemKind.sword) i.def.swordType};
        return n(const ['jian', 'saber', 'great', 'twin', 'flying'].where(types.contains).length.toDouble(), 5);
      case 'hundred_blades':
        return n({for (final i in s.bag) if (i.def.kind == ItemKind.sword) i.defId}.length.toDouble(), 30);
      case 'legend_bearer':
        return (s.bag.any((i) => i.def.swordType == 'legendary') ? 1 : 0, 1);
      case 'sword_saint':
        // by name: a legendary that scales with its source tier (Sword Saint's Last Intent) is one sword
        final all = {for (final d in items.values) if (d.swordType == 'legendary') d.name};
        return n(all.where((nm) => s.bag.any((i) => i.def.swordType == 'legendary' && i.def.name == nm)).length.toDouble(), all.length.toDouble());
      case 'wanderer_grounds':
        return n(s.unlockedGrounds.length.toDouble(), 5);
      case 'master_grounds':
        return n(s.unlockedGrounds.length.toDouble(), 13);
      case 'heaven_earth_home':
        return n(s.unlockedGrounds.length.toDouble(), grounds.length.toDouble());
      case 'in_harmony':
        return n(c('harmony') > 0 ? 1 : 0, 1);
      case 'sect_disciple' || 'pillar_sect':
        return (0, 1);
      case 'faithful':
        return n(q.loginDays.toDouble(), 30);
      case 'patient_cultivator':
        return n(c('patient'), 1);
    }
    // life skills: miner_1 .. smith_4, chef_1 .. chef_4
    final m = RegExp(r'^(miner|woodcutter|angler|farmer|alchemist|chef|smith)_(\d)$').firstMatch(a.id);
    if (m != null) {
      const skillOf = {'miner': 'mining', 'woodcutter': 'woodcutting', 'angler': 'fishing', 'farmer': 'farming', 'alchemist': 'alchemy',
        'chef': 'cooking', 'smith': 'forging'};
      final lv = const [25, 50, 75, 99][int.parse(m.group(2)!) - 1];
      return n(skill(skillOf[m.group(1)]!).toDouble(), lv.toDouble());
    }
    return (0, 1);
  }

  bool achComplete(AchDef a) => q.achDone.contains(a.id);
  bool achClaimed(AchDef a) => q.achClaimed.contains(a.id);
  List<AchDef> get achClaimable => [for (final a in achievements) if (q.achDone.contains(a.id) && !q.achClaimed.contains(a.id)) a];

  /// Marks newly met achievements done (once). Before Achievements unlock (GC 1) they are still recorded,
  /// so nothing earned early is lost; the toast only shows once the Honours tab is open to the player.
  void _achCheck() {
    for (final a in achievements) {
      if (q.achDone.contains(a.id)) continue;
      final (v, t) = achProgress(a);
      if (v >= t - 1e-9) {
        q.achDone.add(a.id);
        if (achievementsUnlocked) emit('achievementDone', {'id': a.id});
      }
    }
    _titleCheck();
  }

  /// Claims an achievement: its bonus applies from now on (and one-time grants are paid).
  QuestGrant claimAchievement(String id) {
    final a = achievements.where((x) => x.id == id).firstOrNull;
    if (a == null || !q.achDone.contains(id) || q.achClaimed.contains(id)) return QuestGrant.none;
    q.achClaimed.add(id);
    _qrt.honour = null;
    invalidateGear();
    final g = a.grant.isEmpty ? QuestGrant.none : _grant(_resolve(a.grant), 'achievement');
    emit('questClaimed', {'kind': 'achievement', 'id': id});
    return g;
  }

  // ------------------------------------------------------------------ bonuses
  Map<String, double> get _honours {
    final cached = _qrt.honour;
    final best = questBestPos ~/ 9;
    if (cached != null && _qrt.honourRealm == best) return cached;
    _qrt.honourRealm = best;
    final m = <String, double>{};
    for (final id in q.achClaimed) {
      final a = achievements.where((x) => x.id == id).firstOrNull;
      a?.fx.forEach((k, v) => m[k] = (m[k] ?? 0) + v);
    }
    equippedTitle?.fx.forEach((k, v) => m[k] = (m[k] ?? 0) + v);
    return _qrt.honour = m;
  }

  /// The summed share of a bonus key from claimed achievements and the equipped title ('qi' -> .31).
  double honourBonus(String key) => _honours[key] ?? 0;

  /// The F55 header "+31% Qi from achievements" (claimed achievements only, no title).
  double get achQiBonus {
    var t = 0.0;
    for (final id in q.achClaimed) {
      t += achievements.where((x) => x.id == id).firstOrNull?.fx['qi'] ?? 0;
    }
    return t;
  }

  double get honourQiMult => 1 + honourBonus('qi');
  double get honourTemperMult => 1 + honourBonus('temper');
  // "+X% all stats" (Tower Climber/Master, Secret Realm Conqueror, the Tower Lord and Immortal titles)
  // counts for Max HP, DEF, ATK and SPD, as the pets' and meals' 'all' does.
  double get honourHpMult => 1 + honourBonus('hp') + honourBonus('all');
  double get honourDefMult => 1 + honourBonus('def') + honourBonus('all');
  double get honourAtkMult => 1 + honourBonus('atk') + honourBonus('all');
  double get honourSpdMult => 1 + honourBonus('all');

  /// Beast Tamer / Menagerie: +2% / +5% pet stats (passives and assists, sim/pets.dart).
  double get honourPetStatsMult => 1 + honourBonus('petStats');

  /// Pill Encyclopedia: +3% pill effect (buff pills, restoration pills; sim/alchemy.dart, sim/gear.dart).
  double get honourPillEffectMult => 1 + honourBonus('pillEffect');

  /// Where a bonus key comes from, by name (claimed achievements, then the equipped title), for the
  /// breakdowns that list their parts (F03 breakthrough chance, F21 lightning resist): 'Stubborn Heart' -> .02.
  Map<String, double> honourParts(String key) {
    final out = <String, double>{};
    for (final a in achievements) {
      final v = a.fx[key];
      if (v != null && v != 0 && q.achClaimed.contains(a.id)) out[a.name] = (out[a.name] ?? 0) + v;
    }
    final t = equippedTitle;
    final tv = t?.fx[key];
    if (t != null && tv != null && tv != 0) out[t.label] = (out[t.label] ?? 0) + tv;
    return out;
  }

  /// Perfect Routine: +5% base regen (the 10% refill of Qi and HP outside their own activity).
  double get baseRegenNow => baseRegen * (1 + honourBonus('regen'));

  /// Bitter Lesson: +10% injury recovery speed, so a new injury lasts 1 / 1.1 as long.
  double injuryLength(double seconds) => seconds / (1 + honourBonus('injuryRecovery'));

  /// Viper's Bane: +1% Wood resist, the share taken off hits from Wood monsters.
  double honourElemResist(Elem e) => e == Elem.wood ? honourBonus('resWood') : 0;

  // ------------------------------------------------------------------ titles
  /// Titles earned: the realm titles reached (best realm ever), the rule titles below, and the titles other
  /// systems grant by name (tribulation first clears, life skills at 99) kept in GameState.titles.
  List<String> get titlesOwned {
    final out = <String>[];
    final bestRealm = questBestPos ~/ 9;
    for (final t in titles) {
      final r = t.realm;
      final earned = r != null
          ? bestRealm >= r
          : switch (t.id) {
              'thunder_tempered' => (q.c['tribWon'] ?? 0) >= 7,
              'diamond_body' => math.max(s.bodyStage, (q.c['bodyBest'] ?? 0).toInt()) >= 6,
              'thousand_life' => s.rebirths >= 20,
              'master_alchemist' => (s.skillLv['alchemy'] ?? 1) >= 99,
              _ => false,
            };
      if (earned) out.add(t.name);
    }
    for (final n in s.titles) {
      if (!out.contains(n)) out.add(n);
    }
    return out;
  }

  /// The equipped title (null = none). You put one on in the F31 title picker; titles are never worn for
  /// you, so a title's bonus is a choice (and the pacing of a player who never opens the picker is the
  /// balance sheet's, test/playthrough).
  TitleDef? get equippedTitle {
    final n = q.title;
    if (n == null || n.isEmpty) return null;
    return titleByName(n) ?? TitleDef(n, n, const {}, '');
  }

  String? get equippedTitleName => equippedTitle?.name;
  /// The worn title as shown (translated; [equippedTitleName] is the English the save keeps).
  String? get equippedTitleLabel => equippedTitleName == null ? null : titleText(equippedTitleName);

  bool equipTitle(String? name) {
    if (name != null && !titlesOwned.contains(name)) return false;
    q.title = name;
    _qrt.honour = null;
    invalidateGear();
    emit('titleEquipped', {'title': name});
    return true;
  }

  /// Announces newly earned titles once ('titleEarned').
  void _titleCheck() {
    for (final n in titlesOwned) {
      if (q.titlesSeen.contains(n)) continue;
      q.titlesSeen.add(n);
      if (titleByName(n)?.realm != 0) emit('titleEarned', {'title': n});
    }
  }
}
