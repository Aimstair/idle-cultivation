// Daily and weekly quests, the Daily Merit chests, the Weekly Chest and the Path of Cultivation
// (content/11-Quests-Achievements §1-3, 14-UI-Tutorial §1.2 / §2.5; boards F54, F01 Next Goal, F71
// "Quest complete"). Progress is fed by the sim's own events (`_questEvent`, hooked into Sim.emit
// before the offline guard so offline play counts too), the life-skill output log (`_questOut`) and a
// per-step tick (`_questTick`: time counters, kills by delta, resets, periodic checks).
// Daily reset 00:00 UTC (content/shop.dart dayIndex), weekly on Monday (weekIndex).
part of '../sim.dart';

/// Runtime of the quest system (not saved): throttles and the honour multiplier cache.
class _QuestRt {
  double lastPath = -1e9, lastAch = -1e9;
  Map<String, double>? honour; // bonus key -> summed share (achievements claimed + equipped title)
  int honourRealm = -1; // the best realm the cache was built for (the default title follows it)
  bool bossHit = false; // the current boss fight hit the player (Untouchable)
  double battleStreak = 0, routineStreak = 0, harmony = 0;
}

final _questRt = Expando<_QuestRt>('quests');

/// A reward granted by a claim (for toasts and tests).
class QuestGrant {
  final Map<String, double> items;
  final List<int> gear;
  const QuestGrant(this.items, [this.gear = const []]);
  static const none = QuestGrant({});
  bool get isEmpty => items.isEmpty && gear.isEmpty;
}

extension SimQuests on Sim {
  QuestState get q => s.qst;
  _QuestRt get _qrt => _questRt[this] ??= _QuestRt();

  // ------------------------------------------------------------------ unlocks
  bool get dailyQuestsUnlocked => isUnlocked('daily_quests');
  bool get achievementsUnlocked => isUnlocked('achievements');

  /// A quest/step whose system is in this build and reached ([req] = unlock id, 'level9', or null).
  bool questReqMet(String? req) {
    if (req == null) return true;
    if (req == 'level9') return s.level >= 9;
    return isUnlocked(req);
  }

  /// A system that exists in this build (shipped), reached or not (Path steps on a missing system are skipped).
  bool questSystemLive(String? req) {
    if (req == null) return true;
    final u = unlocks.where((x) => x.id == req).firstOrNull;
    return u == null || u.shipped;
  }

  // ------------------------------------------------------------------ resets
  /// Rolls the day and the week over when the clock has passed the reset; draws today's quests.
  void questRoll() {
    final now = clock();
    final d = dayIndex(now), w = weekIndex(now);
    if (q.killsSeen < 0) q.killsSeen = s.kills;
    final newDay = q.day != d;
    if (newDay && q.day >= 0) _dailyLeftovers();
    if (q.week != w) {
      if (q.week >= 0) _weeklyLeftovers();
      q.week = w;
      q.weekPts = 0;
      q.weekClaimed = [];
      q.weekly = [];
    }
    if (newDay) {
      q.day = d;
      q.daily = [];
      q.rerolls = 0;
      q.adRerolls = 0;
      q.merit3 = false;
      q.merit5 = false;
      q.seed = (d * 2654435761) & 0x7FFFFFFF;
      if (q.lastLoginDay != d) {
        q.lastLoginDay = d;
        q.loginDays++;
      }
      q.rank0 = {'realm': ladderPos(s.realm, s.level).toDouble(), 'power': combatPower};
    }
    if (q.daily.isEmpty && dailyQuestsUnlocked) _drawDaily();
    if (q.weekly.isEmpty && dailyQuestsUnlocked) {
      q.weekly = [for (final d in weeklyQuests) QuestSlot(d.id, d.target, _resolve(d.reward))];
    }
    if (!q.welcomed) {
      q.welcomed = true;
      sendMail('welcome', gifts: _resolve(welcomeMailGifts));
    }
  }

  /// Finished but unclaimed dailies (and the Merit chests they earned) go to Mail at the reset;
  /// all five done earns the Weekly point even when the gold chest was not opened.
  void _dailyLeftovers() {
    final gifts = <String, double>{};
    void add(Map<String, double> m) => m.forEach((k, v) => gifts[k] = (gifts[k] ?? 0) + v);
    for (final x in q.daily) {
      if (x.claimable) add(x.reward);
    }
    final n = dailyDoneCount;
    if (n >= meritChestAt && !q.merit3) add(_resolve(meritChest3));
    if (n >= dailyQuestCount && !q.merit5) {
      add({'jade': meritChest5Jade.toDouble()});
      q.weekPts = math.min(weeklyChestMax, q.weekPts + 1);
    }
    if (gifts.isNotEmpty) sendMail('daily_left', gifts: gifts);
  }

  /// Weekly Chest tiers reached but not opened, and finished weekly quests, go to Mail at the reset (F68
  /// "Weekly Chest · 7 / 7 merit").
  void _weeklyLeftovers() {
    final gifts = <String, double>{};
    void add(Map<String, double> m) => m.forEach((k, v) => gifts[k] = (gifts[k] ?? 0) + v);
    for (final t in weeklyChestTiers) {
      if (q.weekPts >= t.points && !q.weekClaimed.contains(t.points)) add(_resolve(t.reward));
    }
    for (final x in q.weekly) {
      if (x.claimable) add(x.reward);
    }
    if (gifts.isNotEmpty) sendMail('weekly_chest', gifts: gifts, title: ct('mail.weeklyChestTitle', 'Weekly Chest · {pts} / {max} merit', {'pts': q.weekPts, 'max': weeklyChestMax}));
  }

  List<DailyQuestDef> get _dailyPool => [for (final d in dailyQuests) if (questReqMet(d.requires) && questSystemLive(d.requires)) d];

  void _drawDaily() {
    final pool = List.of(_dailyPool);
    final r = Rng(q.seed + 1);
    q.daily = [];
    while (q.daily.length < dailyQuestCount && pool.isNotEmpty) {
      final d = pool.removeAt(r.nextInt() % pool.length);
      q.daily.add(QuestSlot(d.id, d.target, _resolve(d.reward)));
    }
  }

  // ------------------------------------------------------------------ rewards
  /// Resolves reward lines for the player now (S by realm, T# items by tier).
  Map<String, double> _resolve(List<QReward> rs) {
    final tier = tierOfRealm(s.realm);
    final out = <String, double>{};
    void put(String k, double v) => out[k] = (out[k] ?? 0) + v;
    for (final r in rs) {
      switch (r.id) {
        case 'S':
          put('stones', r.n * questS(s.realm));
        case 'core':
          put(beastCoreByTier[tier], r.n);
        case 'ore':
          put(questOreByTier[tier], r.n);
        case 'wood':
          put('spirit_wood', r.n);
        case 'fish':
          put(fishByTier[tier], r.n); // the fish of the player's tier (content/life_skills.dart)
        case 'egg':
          put(s.realm >= 7 || !items.containsKey('beast_egg_t$tier') ? 'dao_pattern_stone' : 'beast_egg_t$tier', r.n);
        case 'temper10m':
          put('temper10m', 600 * r.n);
        default:
          if (r.id == 'seed' || r.id == 'sect_merit') {
            put(r.id, r.n); // systems not in this build: kept as a line, granted when they exist
          } else {
            put(r.id, r.n);
          }
      }
    }
    return out;
  }

  /// A reward resolved for the player now (fixtures, previews).
  Map<String, double> resolveReward(List<QReward> rs) => _resolve(rs);

  /// Grants a resolved reward. [why] goes to the Jade ledger.
  QuestGrant _grant(Map<String, double> m, String why) {
    final gear = <int>[];
    m.forEach((k, v) {
      switch (k) {
        case 'stones':
          s.stones += v;
        case 'jade':
          grantJade(v.round(), why);
        case 'insight':
          s.insight += v.round();
        case 'temper10m':
          _addHp(temperNow * v, bodyUnlocked);
        case 'karma':
          // Karma straight to the Past-Life ledger (Path chapter 6, Deep Root, the Reincarnation Journey)
          s.km.karma += v.round();
          s.km.earned += v.round();
        case 'gear_earth':
          final kinds = [ItemKind.sword, ItemKind.robe, ItemKind.bracers, ItemKind.boots];
          final k = kinds[s.rng.nextInt() % kinds.length];
          final tier = tierOfRealm(s.realm);
          final id = k == ItemKind.sword ? jianByTier[tier - 1] : armorByTier[k]![tier - 1];
          final it = addGear(id, Rarity.earth, src: ct('src.weeklyChest', 'Weekly Chest'));
          if (it != null) gear.add(it.uid);
        case 'weapon_spirit':
          final it = addGear(jianByTier[tierOfRealm(s.realm) - 1], Rarity.spirit, src: ct('src.path', 'Path of Cultivation'));
          if (it != null) gear.add(it.uid);
        case 'gear_heaven':
          // 11-Quests §3 chapter 5: a Heaven-rarity item in a random slot of your tier
          final kinds = [ItemKind.sword, ItemKind.robe, ItemKind.bracers, ItemKind.boots];
          final k = kinds[s.rng.nextInt() % kinds.length];
          final tier = tierOfRealm(s.realm);
          final id = k == ItemKind.sword ? jianByTier[tier - 1] : armorByTier[k]![tier - 1];
          final it = addGear(id, Rarity.heaven, src: ct('src.path', 'Path of Cultivation'));
          if (it != null) gear.add(it.uid);
        case 'boots_spirit': // login Newcomer day 5 (content/login.dart)
          final it = addGear(armorByTier[ItemKind.boots]![tierOfRealm(s.realm) - 1], Rarity.spirit, src: ct('src.login', 'Login reward'));
          if (it != null) gear.add(it.uid);
        case 'jian_earth': // login Newcomer day 7
          final it = addGear(jianByTier[tierOfRealm(s.realm) - 1], Rarity.earth, src: ct('src.login', 'Login reward'));
          if (it != null) gear.add(it.uid);
        case 'talisman_earth':
          final it = addGear(armorByTier[ItemKind.talisman]![tierOfRealm(s.realm) - 1], Rarity.earth, src: ct('src.path', 'Path of Cultivation'));
          if (it != null) gear.add(it.uid);
        default:
          if (k.startsWith('cos_')) {
            _grantCosmetic(k.substring(4), 'login'); // the login Monthly day-28 robe (sim/login.dart)
            return;
          }
          final def = items[k];
          if (def == null) return; // a system not in this build (fish, seeds, Sect Merit)
          addItem(k, count: v.round(), stats: def.kind == ItemKind.pill ? {'grade': 1} : null);
      }
    });
    return QuestGrant(m, gear);
  }

  // ------------------------------------------------------------------ daily
  int get dailyDoneCount => q.daily.where((x) => x.done).length;
  int get rerollsLeft => math.max(0, dailyFreeRerolls - q.rerolls);
  bool get adRerollLeft => q.adRerolls < dailyAdRerolls;

  /// Seconds to the next daily reset (F54 "Resets in 6h 12m").
  double get secondsToDailyReset {
    final now = clock();
    final next = (dayIndex(now) + 1) * 86400000 + dailyResetHourUtc * 3600000;
    return math.max(0, (next - now) / 1000);
  }

  double get secondsToWeeklyReset {
    final now = clock();
    final next = ((weekIndex(now) + 1) * 7 - 3) * 86400000 + dailyResetHourUtc * 3600000;
    return math.max(0, (next - now) / 1000);
  }

  /// Rerolls daily quest [i] (not finished): the free reroll first, then [ad] (after a rewarded ad).
  bool rerollDaily(int i, {bool ad = false}) {
    questRoll();
    if (i < 0 || i >= q.daily.length || q.daily[i].done) return false;
    if (ad ? !adRerollLeft : rerollsLeft <= 0) return false;
    final have = {for (final x in q.daily) x.id};
    final pool = [for (final d in _dailyPool) if (!have.contains(d.id)) d];
    if (pool.isEmpty) return false;
    final r = Rng(q.seed + 101 + q.rerolls * 7 + q.adRerolls * 13);
    final d = pool[r.nextInt() % pool.length];
    q.daily[i] = QuestSlot(d.id, d.target, _resolve(d.reward));
    ad ? q.adRerolls++ : q.rerolls++;
    emit('questRerolled', {'slot': i, 'id': d.id});
    return true;
  }

  QuestGrant claimDaily(int i) {
    if (i < 0 || i >= q.daily.length || !q.daily[i].claimable) return QuestGrant.none;
    final x = q.daily[i];
    x.claimed = true;
    final g = _grant(x.reward, 'daily_quest');
    emit('questClaimed', {'kind': 'daily', 'id': x.id});
    return g;
  }

  bool get merit3Ready => dailyDoneCount >= meritChestAt && !q.merit3;
  bool get merit5Ready => q.daily.length >= dailyQuestCount && dailyDoneCount >= dailyQuestCount && !q.merit5;

  /// Opens the Daily Merit chest at 3/5 ([at] = 3) or 5/5 (+20 Jade, +1 Weekly point).
  QuestGrant openMerit(int at) {
    if (at == meritChestAt && merit3Ready) {
      q.merit3 = true;
      final g = _grant(_resolve(meritChest3), 'daily_merit');
      emit('questClaimed', {'kind': 'merit', 'at': at});
      return g;
    }
    if (at == dailyQuestCount && merit5Ready) {
      q.merit5 = true;
      q.weekPts = math.min(weeklyChestMax, q.weekPts + 1);
      final g = _grant({'jade': meritChest5Jade.toDouble()}, 'daily_merit');
      emit('questClaimed', {'kind': 'merit', 'at': at});
      emit('dailyAllDone', {'points': q.weekPts}); // events (Lanterns: all five +50) listen here
      return g;
    }
    return QuestGrant.none;
  }

  // ------------------------------------------------------------------ weekly
  QuestGrant claimWeekly(int i) {
    if (i < 0 || i >= q.weekly.length || !q.weekly[i].claimable) return QuestGrant.none;
    final x = q.weekly[i];
    x.claimed = true;
    final g = _grant(x.reward, 'weekly_quest');
    emit('questClaimed', {'kind': 'weekly', 'id': x.id});
    return g;
  }

  /// The next Weekly Chest tier not reached yet (F54 "Next at 6 pts: ..."), or null at 7/7.
  WeeklyChestTier? get nextWeeklyTier => weeklyChestTiers.where((t) => t.points > q.weekPts).firstOrNull;
  List<WeeklyChestTier> get weeklyTiersReady =>
      [for (final t in weeklyChestTiers) if (q.weekPts >= t.points && !q.weekClaimed.contains(t.points)) t];

  Map<String, double> weeklyTierReward(WeeklyChestTier t) => _resolve(t.reward);

  QuestGrant claimWeeklyChest(int points) {
    final t = weeklyChestTiers.where((x) => x.points == points).firstOrNull;
    if (t == null || q.weekPts < points || q.weekClaimed.contains(points)) return QuestGrant.none;
    q.weekClaimed.add(points);
    final g = _grant(_resolve(t.reward), 'weekly_chest');
    emit('questClaimed', {'kind': 'weeklyChest', 'at': points});
    return g;
  }

  // ------------------------------------------------------------------ the Path
  /// The live steps of chapter [c] (steps on a system missing from this build are skipped).
  List<(String, PathStep)> pathSteps(PathChapter c) => [
        for (final (i, st) in c.steps.indexed)
          if (questSystemLive(st.requires) && _pathStepInBuild(st)) ('c${c.n}.${i + 1}', st),
      ];

  /// Boss and dungeon steps need their map or dungeon in this build (v1.0 world content: maps 9-17, D2-D5).
  bool _pathStepInBuild(PathStep st) => switch (st.kind) {
        'boss' => maps.any((m) => m.id == st.arg),
        'dungeon' => dungeons.any((d) => d.id == st.arg),
        _ => true,
      };

  /// The chapter in progress: the first with a live step not done (null when every chapter is done).
  PathChapter? get pathChapter {
    for (final c in pathChapters) {
      if (pathSteps(c).any((e) => !q.pathDone.contains(e.$1))) return c;
    }
    return null;
  }

  /// The current step (key, def), or null when the chain in this build is done.
  (String, PathStep)? get pathCurrent {
    final c = pathChapter;
    if (c == null) return null;
    return pathSteps(c).firstWhere((e) => !q.pathDone.contains(e.$1));
  }

  /// The deepest ladder position ever reached (this life or a past one).
  int get questBestPos => math.max(s.bestLadder, ladderPos(s.realm, s.level));

  /// Progress of a step: (value, target).
  (double, double) pathProgress(PathStep st) {
    double c(String k) => q.c[k] ?? 0;
    // past the chapter's realms: its one-off steps are behind you (saves from before the quest system)
    final ch = pathChapters.where((x) => x.steps.any((y) => identical(y, st))).firstOrNull;
    if (ch != null && st.kind != 'tower' && st.kind != 'viewRebirth' && questBestPos >= ladderPos(ch.topRealm + 1, 1)) return (1, 1);
    switch (st.kind) {
      case 'reach':
        final r = int.parse(st.arg);
        final best = questBestPos;
        final target = ladderPos(r, st.n);
        if (best >= target) return (1, 1);
        if (s.realm == r) return (s.level.toDouble(), st.n.toDouble());
        if (s.realm < r) return (s.level.toDouble(), 9); // across a realm gate: this realm's levels first
        return (1, 1);
      case 'killsOn':
        return (math.min(c('kill.${st.arg}'), st.n.toDouble()), st.n.toDouble());
      case 'equipSword':
        return (equippedItem(ItemKind.sword) != null ? 1 : 0, 1);
      case 'exercise':
        return (c('ex.${st.arg}') > 0 ? 1 : 0, 1);
      case 'mine':
        return (math.min(c('mined.${st.arg}'), st.n.toDouble()), st.n.toDouble());
      case 'boss':
        final i = maps.indexWhere((m) => m.id == st.arg);
        if (s.firstClears.contains(st.arg) || s.bossesCleared.contains(st.arg) || c('boss.${st.arg}') > 0) return (3, 3);
        if (i < 0 || !mapUnlocked(i)) return (0, 3);
        final k = zonesCleared(i);
        final w = winsOn(i);
        return (k + (k < 3 ? w[k] / winsToClear : 0.0), 3);
      case 'craft':
        final done = c('brew.${st.arg}') > 0 || (st.arg == 'foundation_pill' && s.firstFoundationCrafted);
        return (done ? 1 : 0, 1);
      case 'forge':
        return (c('forged') > 0 ? 1 : 0, 1);
      case 'dungeon':
        // any win counts for D1 (saves older than the stars per dungeon); a later dungeon needs a clear of its own
        return (s.dungeonStars[st.arg]?.any((x) => x > 0) == true || (st.arg == 'd1' && c('dungeonWon') > 0) ? 1 : 0, 1);
      case 'body':
        final best = math.max(s.bodyStage, c('bodyBest').toInt());
        return (math.min(best, st.n).toDouble(), st.n.toDouble());
      case 'trib':
        final into = tribulations[st.arg]?.intoRealm ?? 99;
        return (s.tribCleared.contains(st.arg) || questBestPos >= ladderPos(into, 1) ? 1 : 0, 1);
      case 'skill':
        return (math.min(skillLevel(st.arg), st.n).toDouble(), st.n.toDouble());
      case 'tower':
        return (math.min(c('towerBest'), st.n.toDouble()), st.n.toDouble());
      case 'viewRebirth':
        return (c('viewRebirth') > 0 ? 1 : 0, 1);
      case 'pet':
        return (s.pets.owned.isNotEmpty || c('petGained') > 0 ? 1 : 0, 1);
      case 'plant':
        return (c('planted') > 0 ? 1 : 0, 1);
      case 'arts':
        final n = [for (var i = 0; i < openArtSlots && i < s.artSlots.length; i++) if (s.artSlots[i] != null) 1].length;
        return (math.min(n, st.n).toDouble(), st.n.toDouble());
    }
    return (0, 1);
  }

  bool _pathStepDone(PathStep st) {
    final (v, t) = pathProgress(st);
    return v >= t - 1e-9;
  }

  /// Marks finished steps done (in order: the chain advances one step at a time, a step already done
  /// on an older save completes at once). The last newly finished step shows the Quest complete toast.
  void _pathCheck() {
    String? told;
    for (var guard = 0; guard < 40; guard++) {
      final cur = pathCurrent;
      if (cur == null || !_pathStepDone(cur.$2)) break;
      q.pathDone.add(cur.$1);
      told = cur.$1;
    }
    if (told != null) emit('questDone', {'kind': 'path', 'id': told});
  }

  PathStep? pathStepByKey(String key) {
    final m = RegExp(r'^c(\d+)\.(\d+)$').firstMatch(key);
    if (m == null) return null;
    final c = pathChapters.where((x) => x.n == int.parse(m.group(1)!)).firstOrNull;
    final i = int.parse(m.group(2)!) - 1;
    return c == null || i < 0 || i >= c.steps.length ? null : c.steps[i];
  }

  List<String> get pathClaimable => [for (final k in q.pathDone) if (!q.pathClaimed.contains(k)) k];

  QuestGrant claimPathStep(String key) {
    if (!q.pathDone.contains(key) || q.pathClaimed.contains(key)) return QuestGrant.none;
    q.pathClaimed.add(key);
    final g = _grant({'jade': pathStepJade.toDouble()}, 'path_step');
    emit('questClaimed', {'kind': 'path', 'id': key});
    return g;
  }

  /// A chapter's reward as it would be granted now.
  Map<String, double> chapterRewardPreview(PathChapter c) => _resolve(c.reward);

  /// A chapter's reward is ready once all its live steps are done.
  bool chapterReady(PathChapter c) => !q.chapClaimed.contains(c.n) && pathSteps(c).every((e) => q.pathDone.contains(e.$1));

  QuestGrant claimChapter(int n) {
    final c = pathChapters.where((x) => x.n == n).firstOrNull;
    if (c == null || !chapterReady(c)) return QuestGrant.none;
    q.chapClaimed.add(n);
    final g = _grant(_resolve(c.reward), 'path_chapter');
    emit('questClaimed', {'kind': 'chapter', 'n': n});
    return g;
  }

  /// The app marks screens the Path asks you to visit (Chapter 3 "View the Rebirth screen").
  void questMark(String what) {
    q.c[what] = (q.c[what] ?? 0) + 1;
    _pathCheck();
  }

  // ------------------------------------------------------------------ claim all (F54)
  /// Everything claimable on the Quests tabs (dailies, Merit chests, weekly, Weekly Chest, Path).
  int get questClaimableCount =>
      q.daily.where((x) => x.claimable).length +
      (merit3Ready ? 1 : 0) +
      (merit5Ready ? 1 : 0) +
      q.weekly.where((x) => x.claimable).length +
      weeklyTiersReady.length +
      pathClaimable.length +
      pathChapters.where(chapterReady).length;

  /// The red badge on the Hub's Quests rail and the Rebirth warning: everything claimable, achievements included.
  int get unclaimedRewards => questClaimableCount + (achievementsUnlocked ? achClaimable.length : 0);

  QuestGrant claimAllQuests() {
    final all = <String, double>{};
    final gear = <int>[];
    void add(QuestGrant g) {
      g.items.forEach((k, v) => all[k] = (all[k] ?? 0) + v);
      gear.addAll(g.gear);
    }
    for (var i = 0; i < q.daily.length; i++) {
      if (q.daily[i].claimable) add(claimDaily(i));
    }
    if (merit3Ready) add(openMerit(meritChestAt));
    if (merit5Ready) add(openMerit(dailyQuestCount));
    for (var i = 0; i < q.weekly.length; i++) {
      if (q.weekly[i].claimable) add(claimWeekly(i));
    }
    for (final t in weeklyTiersReady) {
      add(claimWeeklyChest(t.points));
    }
    for (final k in pathClaimable) {
      add(claimPathStep(k));
    }
    for (final c in pathChapters) {
      if (chapterReady(c)) add(claimChapter(c.n));
    }
    return QuestGrant(all, gear);
  }

  // ------------------------------------------------------------------ tracking
  void _qCount(String track, double n) {
    if (n <= 0) return;
    for (final list in [q.daily, q.weekly]) {
      for (final x in list) {
        if (x.done || x.claimed) continue;
        final d = list == q.daily ? dailyQuestById(x.id) : weeklyQuests.firstWhere((w) => w.id == x.id);
        if (d.track != track) continue;
        x.p = math.min(x.target.toDouble(), x.p + n);
        if (x.done && !x.told) {
          x.told = true;
          emit('questDone', {'kind': list == q.daily ? 'daily' : 'weekly', 'id': x.id});
          // the running event pays Lanterns per daily done, more for all five (sim/cosmetics.dart)
          if (list == q.daily) eventOnDailyQuest(allFive: q.daily.length >= dailyQuestCount && dailyDoneCount >= dailyQuestCount);
        }
      }
    }
  }

  void _ctr(String k, [double n = 1]) => q.c[k] = (q.c[k] ?? 0) + n;

  /// Every sim event passes here (Sim.emit, before the offline guard).
  void _questEvent(String type, Map<String, dynamic> d) {
    switch (type) {
      case 'levelUp':
        _qCount('qiLevel', 1);
        if (d['cost'] is num) {
          final cost = (d['cost'] as num).toDouble();
          if (s.qi <= .01 * cost + poolEpsFine) _ctr('razor');
          if (s.qi + cost >= s.qiMax - poolEps) _ctr('brimming');
        }
      case 'realmUp':
        _qCount('qiLevel', 1);
        if (d['trib'] == null) _qCount('gateAttempt', 1);
      case 'btFail':
        _ctr('btFail');
        if (d['kind'] == 'roll') _qCount('gateAttempt', 1);
      case 'tribulationPending':
        _qCount('gateAttempt', 1);
        if ((d['chance'] as num?) != null && (d['chance'] as num) < .3) _ctr('heavenDefying');
      case 'tribStart':
        _qCount('gateAttempt', 1);
      case 'tribulationWon':
        if (q.c['tribLost.${d['id']}'] == null) _ctr('tribFirstTry');
        _ctr('tribWon');
      case 'tribulationLost':
        _ctr('tribLost.${d['id']}');
      case 'tapGained':
        _qCount('tap', 1);
        if (d['kind'] == 'qi') _ctr('medTaps');
      case 'spawn':
        final e = d['enemy'];
        if (e is Enemy && e.boss) _qrt.bossHit = false;
      case 'hit':
        if (d['byPlayer'] == false && ((d['amount'] as num?) ?? 0) > 0) _qrt.bossHit = true;
      case 'kill':
        final e = d['enemy'];
        if (e is Enemy && cr.run == null && s.activity == Activity.battle) _ctr('kill.${s.curMapId}');
      case 'bossDefeated':
        _qCount('boss', 1);
        _ctr('boss.${d['map']}');
        if (!_qrt.bossHit) _ctr('untouchable');
      case 'retreat':
        _qrt.battleStreak = 0;
      case 'bodyUp' || 'bodyStageUp':
        _qCount('bodyOrMastery', 2);
        if (type == 'bodyStageUp') q.c['bodyBest'] = math.max(q.c['bodyBest'] ?? 0, s.bodyStage.toDouble());
      case 'masteryUp':
        _qCount('bodyOrMastery', 1);
      case 'bathStarted':
        _qCount('bath', 1);
        _ctr('baths');
      case 'petGained':
        _ctr('petGained');
      case 'planted':
        _ctr('planted');
      case 'enhance':
        _qCount('enhance', 1);
        if (((d['lvl'] as num?) ?? 0) >= 15) _ctr('enh15');
      case 'salvage':
        _qCount('salvage', 1);
        _ctr('salvaged');
      case 'salvagedPile':
        _qCount('salvage', ((d['n'] as num?) ?? 0).toDouble());
        _ctr('salvaged', ((d['n'] as num?) ?? 0).toDouble());
      case 'autoSalvaged':
        _ctr('salvaged');
      case 'dungeonEnd':
        _qCount('dungeon', 1);
        final r = d['result'];
        if (r is DungeonResult && r.won) _ctr('dungeonWon');
      case 'pillUsed':
        _qCount('restorePill', 1);
      case 'injuryHealed':
        _ctr('injuriesSurvived');
      case 'rebirth':
        if (((d['realm'] as num?) ?? 0) >= 7) _ctr('deepRoot');
        // the Reincarnation Journey (11-Quests §3): reach the realm of the life you left for +1 Karma
        if (d['realm'] is num && d['level'] is num) q.c['journey'] = ladderPos((d['realm'] as num).toInt(), (d['level'] as num).toInt()).toDouble();
      case 'towerEnd':
        final n = ((d['cleared'] as num?) ?? 0).toDouble();
        _qCount('tower', n > 0 ? n : 1);
        final best = ((d['best'] as num?) ?? (d['floor'] as num?) ?? 0).toDouble();
        if (best > (q.c['towerBest'] ?? 0)) q.c['towerBest'] = best;
      case 'petFed':
        _qCount('petFeed', 1);
      case 'harvested':
        _qCount('harvest', 1);
      case 'sectContribute':
        _qCount('sect', 1);
      default:
        return;
    }
    _qrt.lastPath = -1e9; // re-check the Path at the next tick
  }

  /// Life-skill output (sim/workers.dart `_logOut`, online and offline).
  void _questOut(String skill, String key, double n) {
    if (key == 'xp' || key == 'stones' || n <= 0) return;
    switch (skill) {
      case 'mining':
        if (key == 'refining_stone' || key == 'dao_pattern_stone') return;
        _qCount('ore', n);
        _ctr('mined.$key', n);
      case 'alchemy':
        if (!alchemyRecipes.containsKey(key)) return;
        _qCount('brew', n);
        _ctr('brew.$key', n);
      case 'forging':
        _ctr('forged', n);
      case 'woodcutting':
        _qCount('wood', n);
      case 'fishing':
        _qCount('fish', n);
      case 'cooking':
        _qCount('cook', n);
    }
  }

  /// Per sim step: time counters, kills by delta (offline battles extrapolate kills without events), the
  /// day/week rollover, and the periodic Path / achievement checks.
  void _questTick(double dt) {
    final rt = _qrt;
    switch (s.activity) {
      case Activity.meditate:
        _ctr('medSec', dt);
        final g = activeGround('meditate');
        final m = cultivationMethods[s.equippedMethod];
        if (m != null && g.element != Elem.none && g.element == m.element) {
          rt.harmony += dt;
          if (rt.harmony >= 3600) _ctr('harmony');
        } else {
          rt.harmony = 0;
        }
      case Activity.train:
        _ctr('trainSec', dt);
        _ctr('ex.${s.exercise}', dt);
      case Activity.battle:
        rt.battleStreak += dt;
        if (rt.battleStreak >= 3600) _ctr('unbroken');
    }
    if (s.routineOn && (s.routine?.steps.length ?? 0) >= 3 && s.injuries.isEmpty) {
      rt.routineStreak += dt;
      if (rt.routineStreak >= 8 * 3600) _ctr('perfectRoutine');
    } else {
      rt.routineStreak = 0;
    }
    if (q.killsSeen < 0) q.killsSeen = s.kills;
    if (s.kills > q.killsSeen) {
      _qCount('kill', (s.kills - q.killsSeen).toDouble());
      q.killsSeen = s.kills;
    }
    if (s.playSeconds - rt.lastPath >= 2) {
      rt.lastPath = s.playSeconds;
      questRoll();
      _pathCheck();
      _journeyCheck();
    }
    if (s.playSeconds - rt.lastAch >= 10) {
      rt.lastAch = s.playSeconds;
      _achCheck();
    }
  }

  /// The Reincarnation Journey (11-Quests §3, M2): after a Rebirth, reaching the realm and level of the life
  /// you left pays +1 Karma, once per life. The target is set by the 'rebirth' event.
  double get journeyTarget => q.c['journey'] ?? 0;

  void _journeyCheck() {
    final target = journeyTarget;
    if (target <= 0 || ladderPos(s.realm, s.level) < target) return;
    q.c['journey'] = 0;
    _grant({'karma': 1}, 'journey');
    notice('progress', ct('n.journey', 'Journey · +1 Karma'), {'detail': ct('n.journeyDetail', "Reincarnation Journey: your past life's realm regained · +1 Karma")});
  }

  /// The app calls this when the player collects an offline return (Daily quest "Collect offline gains
  /// once", Patient Cultivator: 8 h in one return).
  void questOfflineCollected(double seconds) {
    questRoll();
    _qCount('offline', 1);
    if (seconds >= 8 * 3600 - 1) _ctr('patient');
    _pathCheck();
    _achCheck();
  }
}
