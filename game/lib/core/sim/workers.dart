// Worker slots, life-skill levels and the job engine (content/08-Life-Skills "Shared Framework",
// 02-Systems §9; boards F40-F45). Each slot runs its first queued job continuously, online and
// offline (100% efficiency, 08-Life-Skills "Offline"). Jobs advance action by action with their own
// RNG (GameState.wrng), so a bulk offline advance gives exactly what the fine replay gives.
// Skill rules per job type: sim/mining.dart, sim/alchemy.dart, sim/forge.dart, sim/gathering.dart
// (Woodcutting, Fishing), sim/cooking.dart.
part of '../sim.dart';

/// S3 runtime (not saved).
class S3Rt {
  /// Life-skill output since the last reset: skill -> item id (or 'stones', 'xp') -> amount (F61 line).
  final Map<String, Map<String, double>> lifeOut = {};
  /// The Routine is changing the activity itself (so setActivity doesn't pause it).
  bool driving = false;
}

/// One worker row of F40.
class WorkerView {
  final int slot;
  final bool open;
  /// Why a closed slot is closed ("Reach Nascent Soul 1", "Reach Mahayana 1 or Immortal Cave").
  final String? lockReason;
  final Job? job;
  final List<Job> queue;
  /// Seconds left on the current action/craft (the countdown chip), null when idle.
  final double? actionLeft;
  final double? actionSeconds;
  const WorkerView(this.slot, this.open, this.lockReason, this.job, this.queue, this.actionLeft, this.actionSeconds);
}

/// Expected output of a job per hour (F40, F41, F42 readouts).
class JobRates {
  final double actionSeconds;
  final double perHour; // main output per hour (ore, pills, crafted items)
  final double xpPerHour;
  final double xpPerAction;
  final double? success; // processing jobs
  final String? output; // item id of the main output
  const JobRates(this.actionSeconds, this.perHour, this.xpPerHour, this.xpPerAction, this.success, this.output);
}

extension SimWorkers on Sim {
  // ------------------------------------------------------------------ skills
  int skillLevel(String id) => math.max(1, s.skillLv[id] ?? 1);
  double skillXpInto(String id) => s.skillXp[id] ?? 0;
  double skillXpToNext(String id) => lifeXpToNext(skillLevel(id));

  /// Unlocked by the deepest realm ever reached (12-Rebirth: life skills, recipes and worker slots are
  /// kept, so a new life doesn't lock them again).
  bool skillUnlocked(String id) {
    final k = lifeSkills.where((x) => x.id == id).firstOrNull;
    if (k == null || k.m2) return false;
    final u = unlockById(k.unlock);
    return u.shipped && s.bestLadder >= ladderPos(u.realm, u.level);
  }

  String? skillLockReason(String id) {
    final k = lifeSkill(id);
    if (k.m2) return ct('why.opensLater', 'Opens in v1.0');
    if (skillUnlocked(id)) return null;
    final u = unlockById(k.unlock);
    return ct('why.reach', 'Reach {realm} {lv}', {'realm': realms[u.realm].name, 'lv': u.level});
  }

  void _gainSkillXp(String id, double xp) {
    if (xp <= 0) return;
    var lvl = skillLevel(id);
    if (lvl >= lifeSkillMaxLevel) return;
    var into = skillXpInto(id) + xp * gearLifeXpMult * Tunables.get('life_xp_mult').toDouble();
    while (lvl < lifeSkillMaxLevel && into >= lifeXpToNext(lvl)) {
      into -= lifeXpToNext(lvl);
      lvl++;
      emit('skillUp', {'skill': id, 'level': lvl});
      if (lvl == lifeSkillMaxLevel) {
        final t = lifeSkill(id).title;
        if (t != null && !s.titles.contains(t)) s.titles.add(t);
      }
    }
    s.skillLv[id] = lvl;
    s.skillXp[id] = lvl >= lifeSkillMaxLevel ? 0 : into;
    _logOut(id, 'xp', xp);
  }

  /// The Pendant's × Life-skill speed doesn't touch XP per action; kept as a hook (×1).
  double get gearLifeXpMult => 1.0;

  void _logOut(String skill, String key, double n) {
    final m = rt3.lifeOut.putIfAbsent(skill, () => {});
    m[key] = (m[key] ?? 0) + n;
    _questOut(skill, key, n); // quests: ore mined, pills brewed, items forged (sim/quests.dart)
  }

  // ------------------------------------------------------------------ slots
  /// Open worker slots: 1, +1 at FE 1 (deepest realm ever), +1 with the Immortal Cave.
  int get workerSlots {
    var n = 0;
    for (final d in workerSlotDefs) {
      if (!d.m2 && s.bestLadder >= ladderPos(d.realm, d.level)) n++;
    }
    return n + (s.immortalCave ? 1 : 0) + perkWorkerSlots + honourBonus('workerSlot').round(); // Extra Hands (sim/karma.dart), Jack of All Trades
  }

  List<WorkerSlot> get _slots {
    while (s.workers.length < workerSlots) {
      s.workers.add(WorkerSlot());
    }
    return s.workers;
  }

  /// The four F40 rows (open ones first; the Immortal Cave fills the next locked row).
  List<WorkerView> get workerViews {
    final open = workerSlots;
    final out = <WorkerView>[];
    for (var i = 0; i < math.max(open, workerSlotDefs.length); i++) {
      if (i < open) {
        final w = _slots[i];
        final j = w.job;
        final secs = j == null ? null : jobActionSeconds(j);
        out.add(WorkerView(i, true, null, j, List.unmodifiable(w.queue), secs == null ? null : math.max(0, secs - w.p), secs));
      } else {
        final d = workerSlotDefs[i];
        final args = {'realm': realmNameOf(d.realm), 'lv': d.level};
        out.add(WorkerView(i, false, i == workerSlotDefs.length - 1 ? ct('why.reachOrCave', 'Reach {realm} {lv} or Immortal Cave', args) : ct('why.reach', 'Reach {realm} {lv}', args),
            null, const [], null, null));
      }
    }
    return out;
  }

  /// Slots running a job of [skill] (F40 "Mining Lv 42 · Worker 1").
  List<int> slotsOf(String skill) =>
      [for (var i = 0; i < workerSlots; i++) if (_slots[i].job?.skill == skill) i];

  // ------------------------------------------------------------------ jobs
  /// Why a job can't run now (skill locked, level too low, v1.0 content), or null.
  String? jobBlockReason(Job j) {
    final lock = skillUnlocked(j.skill) ? null : skillLockReason(j.skill);
    if (lock != null) return lock;
    switch (j.skill) {
      case 'mining':
        final n = miningNodes.where((x) => x.id == j.id).firstOrNull;
        if (n == null) return ct('why.unknownNode', 'Unknown node');
        if (n.m2) return ct('why.opensLater', 'Opens in v1.0');
        if (skillLevel('mining') < n.level) return ct('why.needsSkill', 'Needs {skill} {lv}', {'skill': lifeSkill('mining').name, 'lv': n.level});
      case 'alchemy':
        final r = alchemyRecipes[j.id];
        if (r == null) return ct('why.unknownRecipe', 'Unknown recipe');
        if (skillLevel('alchemy') < r.level) return ct('why.needsSkill', 'Needs {skill} {lv}', {'skill': lifeSkill('alchemy').name, 'lv': r.level});
      case 'forging':
        final r = forgeRecipe(j.id);
        if (r == null) return ct('why.unknownRecipe', 'Unknown recipe');
        if (r.m2) return ct('why.opensLater', 'Opens in v1.0');
        if (skillLevel('forging') < r.level) return ct('why.needsSkill', 'Needs {skill} {lv}', {'skill': lifeSkill('forging').name, 'lv': r.level});
        if (r.isTool && toolById(r.id)!.tier <= toolTier(toolById(r.id)!.skill)) return ct('why.alreadyOwned', 'Already owned');
      case 'woodcutting' || 'fishing':
        final n = gatherNode(j.id);
        if (n == null || n.skill != j.skill) return ct('why.unknownNode', 'Unknown node');
        if (skillLevel(j.skill) < n.level) return ct('why.needsSkill', 'Needs {skill} {lv}', {'skill': lifeSkill(j.skill).name, 'lv': n.level});
      case 'cooking':
        final r = cookRecipes[j.id];
        if (r == null) return ct('why.unknownRecipe', 'Unknown recipe');
        if (cookSealed(r)) return ct('why.opensLaterShort', 'Opens later');
        if (skillLevel('cooking') < r.level) return ct('why.needsSkill', 'Needs {skill} {lv}', {'skill': lifeSkill('cooking').name, 'lv': r.level});
      default:
        return ct('why.unknownSkill', 'Unknown skill');
    }
    return null;
  }

  /// Replaces slot [slot]'s queue with [j] ("Tap to reassign"). Returns false if the slot is closed or the job blocked.
  bool setJob(int slot, Job j) {
    if (slot < 0 || slot >= workerSlots || jobBlockReason(j) != null) return false;
    final w = _slots[slot];
    _refundStarted(w);
    w.queue
      ..clear()
      ..add(j);
    w.p = 0;
    w.carry = 0;
    emit('jobSet', {'slot': slot, 'skill': j.skill, 'id': j.id});
    return true;
  }

  /// Adds [j] to the end of slot [slot]'s queue (max 3).
  bool queueJob(int slot, Job j) {
    if (slot < 0 || slot >= workerSlots || jobBlockReason(j) != null) return false;
    final w = _slots[slot];
    if (w.queue.length >= jobQueueMax) return false; // Bigger Queue (sim/karma.dart)
    w.queue.add(j);
    emit('jobQueued', {'slot': slot, 'skill': j.skill, 'id': j.id, 'n': w.queue.length});
    return true;
  }

  /// Removes job [index] of the queue (0 = the running one; its taken ingredients come back).
  bool removeJob(int slot, int index) {
    if (slot < 0 || slot >= s.workers.length) return false;
    final w = s.workers[slot];
    if (index < 0 || index >= w.queue.length) return false;
    if (index == 0) {
      _refundStarted(w);
      w.p = 0;
      w.carry = 0;
    }
    w.queue.removeAt(index);
    return true;
  }

  void clearWorker(int slot) {
    if (slot < 0 || slot >= s.workers.length) return;
    final w = s.workers[slot];
    _refundStarted(w);
    w.queue.clear();
    w.p = 0;
  }

  /// A processing job interrupted mid-craft gives back what it took.
  void _refundStarted(WorkerSlot w) {
    final j = w.job;
    if (j == null || !w.started) return;
    final inputs = _jobInputs(j, w.fuelTier);
    inputs.forEach((k, v) {
      if (k == 'stones') {
        s.stones += v;
      } else {
        addItem(k, count: v.round());
      }
    });
    w.started = false;
    w.fuelTier = 0;
  }

  /// Ingredients one craft takes (× batch for Alchemy, fuel included); 'stones' for Spirit Stones.
  Map<String, double> _jobInputs(Job j, int fuelTier) {
    final out = <String, double>{};
    if (j.skill == 'alchemy') {
      alchemyRecipes[j.id]!.inputs.forEach((k, v) => out[k] = (v * j.batch).toDouble());
      if (fuelTier > 0) out[_fuelWoodOfTier(fuelTier)!] = fuelPerCraft.toDouble();
    } else if (j.skill == 'forging') {
      final r = forgeRecipe(j.id)!;
      r.inputs.forEach((k, v) => out[k] = v.toDouble());
      out['stones'] = r.stones;
      final sig = _forgeSigPick(r);
      if (sig != null) out[sig] = 1;
    } else if (j.skill == 'cooking') {
      cookRecipes[j.id]!.inputs.forEach((k, v) => out[k] = v.toDouble());
    }
    return out;
  }

  /// Seconds per action/craft now (tools, furnace, perks, the Pendant's × Life-skill speed).
  double jobActionSeconds(Job j) {
    final speed = math.max(0.01, gearLifeMult * petMult(j.skill)); // pet passives: +Mining / Alchemy / Fishing speed
    switch (j.skill) {
      case 'mining':
        return miningActionSeconds(miningNode(j.id)) / (speed * gatherSpeedMult('mining')); // Miner achievements, Fire Lotus Tea
      case 'alchemy':
        return alchemyCraftSeconds(alchemyRecipes[j.id]!) / speed;
      case 'forging':
        return forgeRecipe(j.id)!.seconds / speed;
      case 'woodcutting' || 'fishing':
        return gatherActionSeconds(gatherNode(j.id)!) / (speed * gatherSpeedMult(j.skill));
      case 'cooking':
        return cookSeconds(cookRecipes[j.id]!) / speed;
    }
    return double.infinity;
  }

  /// Seconds until the queue of [slot] is done (null if a job runs forever or the slot is idle).
  double? queueEtaSeconds(int slot) {
    if (slot < 0 || slot >= s.workers.length) return null;
    final w = s.workers[slot];
    if (w.queue.isEmpty) return null;
    var t = 0.0;
    for (var i = 0; i < w.queue.length; i++) {
      final j = w.queue[i];
      int? left = j.target == null ? null : j.target! - j.done;
      if (left == null && j.skill == 'alchemy') left = alchemyCraftsPossible(j);
      if (left == null && j.skill == 'forging') left = forgeCraftsPossible(j);
      if (left == null && j.skill == 'cooking') left = cookCraftsPossible(j);
      if (left == null) return null;
      t += left * jobActionSeconds(j) - (i == 0 ? w.p : 0);
    }
    return math.max(0, t);
  }

  JobRates jobRates(Job j) {
    final secs = jobActionSeconds(j);
    final per = 3600 / secs;
    switch (j.skill) {
      case 'mining':
        final n = miningNode(j.id);
        return JobRates(secs, per * miningOrePerAction(n, rare: j.rare), per * n.xp, n.xp, null, n.ore);
      case 'alchemy':
        final r = alchemyRecipes[j.id]!;
        final ok = alchemySuccess(r, fuelTier: _fuelTierFor(r));
        final pills = j.batch * (1 + (skillLevel('alchemy') >= alchemyExtraLevel ? alchemyExtraChance : 0));
        final xp = r.xp * j.batch * (ok + (1 - ok) * alchemyFailXp);
        return JobRates(secs, per * ok * pills, per * xp, xp, ok, r.id);
      case 'forging':
        final r = forgeRecipe(j.id)!;
        return JobRates(secs, per, per * r.xp, r.xp, 1, r.id);
      case 'woodcutting' || 'fishing':
        final n = gatherNode(j.id)!;
        return JobRates(secs, per * gatherYieldPerAction(n, rare: j.rare), per * n.xp, n.xp, null, n.out);
      case 'cooking':
        final r = cookRecipes[j.id]!;
        final ok = 1 - cookBurnChance(r);
        final xp = r.xp * (ok + (1 - ok) * cookBurnXp);
        return JobRates(secs, per * ok * cookPerCraft, per * xp, xp, ok, r.id);
    }
    return JobRates(secs, 0, 0, 0, null, null);
  }

  /// Speed-up: −[seconds] on slot [slot]'s job (the ad or 10 Jade, sim/economy.dart): the worker
  /// does that much work at once. Returns false if the slot is idle.
  bool advanceWorker(int slot, double seconds) {
    if (slot < 0 || slot >= workerSlots || _slots[slot].idle) return false;
    _workerAdvance(slot, seconds);
    emit('workerSpedUp', {'slot': slot, 'seconds': seconds});
    return true;
  }

  // ------------------------------------------------------------------ the engine
  /// Every step (online and offline): each open slot works for [dt] seconds.
  void _workersTick(double dt) {
    if (dt <= 0 || s.workers.isEmpty) return;
    final n = math.min(workerSlots, s.workers.length);
    for (var i = 0; i < n; i++) {
      if (!s.workers[i].idle) _workerAdvance(i, dt * workerOfflineEfficiency * boostLifeMult); // Artisan's Focus ×2 (sim/cosmetics.dart)
    }
  }

  void _workerAdvance(int slot, double dt) {
    final w = _slots[slot];
    var left = dt;
    var guard = 0;
    while (left > 1e-12 && guard++ < 200000) {
      final j = w.job;
      if (j == null) {
        w.p = 0;
        return;
      }
      if (jobBlockReason(j) != null) {
        _endJob(slot, 'blocked');
        continue;
      }
      if (!isGatherSkill(j.skill) && !w.started) {
        if (!_startCraft(w, j)) {
          _endJob(slot, 'ingredients');
          continue;
        }
      }
      final need = jobActionSeconds(j) - w.p;
      if (left < need - 1e-7) {
        w.p += left;
        return;
      }
      left -= math.max(0, need);
      w.p = 0;
      switch (j.skill) {
        case 'mining':
          _mineAction(w, j);
        case 'alchemy':
          _alchemyFinish(slot, w, j);
        case 'forging':
          _forgeFinish(slot, w, j);
        case 'woodcutting' || 'fishing':
          _gatherAction(w, j);
        case 'cooking':
          _cookFinish(slot, w, j);
      }
      w.started = false;
      w.fuelTier = 0;
      j.done++;
      if (j.finished) _endJob(slot, 'target');
    }
  }

  /// Takes the ingredients of the next craft; false if they are short.
  bool _startCraft(WorkerSlot w, Job j) {
    final fuel = j.skill == 'alchemy' ? _fuelTierFor(alchemyRecipes[j.id]!) : 0;
    final need = _jobInputs(j, fuel);
    for (final e in need.entries) {
      final have = e.key == 'stones' ? s.stones : count(e.key).toDouble();
      if (have < e.value - 1e-9) return false;
    }
    need.forEach((k, v) {
      if (k == 'stones') {
        s.stones -= v;
      } else {
        removeItem(k, v.round());
      }
    });
    w.started = true;
    w.fuelTier = fuel;
    return true;
  }

  void _endJob(int slot, String why) {
    final w = s.workers[slot];
    if (w.queue.isEmpty) return;
    final j = w.queue.removeAt(0);
    w.p = 0;
    w.started = false;
    w.fuelTier = 0;
    w.carry = 0;
    emit('jobDone', {'slot': slot, 'skill': j.skill, 'id': j.id, 'done': j.done, 'why': why});
    if (w.queue.isEmpty) {
      emit('workerIdle', {'slot': slot, 'skill': j.skill});
      notice('workerIdle', ct('n.workerIdle', 'Worker {n} idle', {'n': slot + 1}),
          {'detail': ct('n.workerIdleDetail', 'Worker {n} is idle · {skill}', {'n': slot + 1, 'skill': lifeSkill(j.skill).name})});
    }
  }
}

extension SimSystemsTick on Sim {
  /// Every step, before the activity: real-time buffs, worker jobs, the deepest-realm stat.
  void _systemsTick(double dt) {
    _buffTick(dt);
    _workersTick(dt);
    _realTimeTick(dt); // Spirit Fields and the Incubator (sim/fields.dart, sim/pets.dart)
    _eventTick(); // event login token and end-of-event conversion (sim/cosmetics.dart)
    final p = ladderPos(s.realm, s.level);
    if (p > s.bestLadder) s.bestLadder = p;
  }
}
