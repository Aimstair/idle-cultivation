// A headless "typical player" for the full M1 playthrough (M1-PLAN §3.3 pacing bot, §8 S6 exit:
// "testers enjoy the first week (accelerated), no progression blockers").
//
// The player (03-Economy "Two player profiles", typical): ~12 effective hours a calendar day, 3-6
// check-ins, offline gaps up to the 8 h cap (the analytic offline sim, as the app's F61 return does),
// no taps, no ads, no purchases. At each check-in it does what the screens let a player do:
//   * breaks through (Qi and body) when the core says the pool covers the cost (no affordability
//     indicator is needed: the bot asks the core's status, like tapping the plaque);
//   * faces Tribulation I when the F21 estimate is Good, else "Postpone & refill" first;
//   * runs the default routine before FE 1 (Battle / Train / a stretch of Meditate, driven by hand
//     during the session; Meditate while away) and the Grind & Grow Routine from FE 1;
//   * battles the frontier map (Auto-Advance, the boss when the Power Check is green), farms the map
//     or boss that drops what the next gate needs (the F42 "ingredient source" hint), runs D1;
//   * keeps a Mining worker on the ore it needs and an Alchemy worker on the gate pills (healing pills
//     and XP crafts from the surplus otherwise), builds the next furnace; when the Alchemy worker has
//     nothing to brew it gathers (v1.0: Fishing from GC, Woodcutting from FE) until a brew comes up;
//   * equips the best gear, salvages the rest, spends Spirit Stones about once per check-in: the cheapest
//     enhancement strike among the 7 equipped slots, Reforge I on its weakest affix (Dao Pattern Stones),
//     Comprehension levels, a better Pavilion sword, the next furnace (saved for), keeping ~30% in reserve
//     and spending down before a rebirth (which keeps 10%);
//   * leaves a hopeless Tribulation I pending (under 50% even at full HP) and grows the body first;
//   * rebirths at Golden Core 9 and plays the next life the same way; with [PlayBot.rebirthAt] it follows the
//     recommended route to Void Breaking (12-Rebirth: GC 9 -> NS 5 -> NS 9, then push through SF into VB),
//     claims quest and achievement rewards ([PlayBot.claimRewards]) and faces Tribulations II-IV.
// Realm 6-8 materials whose maps are M2 world content missing from this build (Wyrm Blood, Yin Soul Jade,
// Roc Feather / Blood, Salamander Heart, Soul Lotus, Blood Ginseng) come from a stand-in source: the
// registry map's boss or zone farmed for part of the Battle time once the map's realm is reached
// ([worldStandIns]); the report lists what came from it. With the world maps merged the real drops win.
// Everything it does goes through the public Sim API. It records milestone days and every wait that
// looks like a blocker, for the report printed by full_playthrough_test.dart.
import 'dart:math' as math;

import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

/// 2026-10-22 08:00 UTC: the first check-in.
const botStartMs = 1792656000000;

class TribAttempt {
  final double day, survival, hp, hpMax, def;
  final String body, id;
  final bool won;
  final int pills;
  TribAttempt(this.day, this.survival, this.hp, this.hpMax, this.def, this.body, this.won, this.pills, {this.id = 'trib1'});
  @override
  String toString() => '$id day ${day.toStringAsFixed(2)} · ${won ? 'WON' : 'lost'} · est ${(survival * 100).round()}% · '
      'HP ${hp.round()}/${hpMax.round()} · DEF ${def.toStringAsFixed(1)} · $body · ${pills}x Healing Pill';
}

class PlayBot {
  final Sim sim;
  GameState get s => sim.s;
  int now = botStartMs;
  final Rng rng;
  final bool verbose;

  /// Milestone label -> calendar day (0-based float: 1.5 = the middle of day 2).
  final Map<String, double> mile = {};
  final List<String> log = [];
  final List<TribAttempt> tribs = [];
  /// The body when the FE 9 roll succeeded (Tribulation I pending): {life, day, hp, hpMax, def, body, pills}.
  final List<Map<String, Object>> pendingAt = [];
  /// Seconds simulated per activity, per life.
  final List<Map<Activity, double>> actTime = [{}];
  /// What the bot waited on at a gate: reason -> simulated hours spent waiting (sampled at check-ins).
  final Map<String, double> waits = {};
  /// Daily snapshots: {day, realm, level, body, stones, jade, ...}.
  final List<Map<String, Object>> daily = [];
  double simSeconds = 0;
  /// Spirit Stone ledger per life: source -> amount (+ income, - spend).
  final List<Map<String, double>> stoneLog = [{}];
  void _st(String k, double v) => stoneLog.last[k] = (stoneLog.last[k] ?? 0) + v;
  /// Spirit Stones at each rebirth: [before the last spend, after it (10% is kept), equipped pieces still
  /// below the enhancement cap].
  final List<List<double>> stonesAtRebirth = [];
  /// Kills per life.
  final List<int> killLog = [0];
  int checkIns = 0;
  /// Problems spotted by the bot's invariant checks (offline returns losing progress, ...).
  final List<String> anomalies = [];
  double _lastCheckSim = 0;
  String? _waitReason;
  int _medStart = -1;
  bool _night = false;
  final Map<String, int> _dungeonFails = {};

  /// Switch to the Body Focus preset while the life's Train share is under 30% (else Grind & Grow only).
  final bool bodyPresetMix;

  /// The F11 Qi floor the player sets (default 25% since 2026-10-25: combat arts stop at a quarter of the pool).
  final double qiFloor;

  /// Buy the Jade-shop Auto-Breakthrough (300 Jade, F57) as soon as the free Jade allows it.
  final bool buyAutoBt;
  /// Lives to play: the bot rebirths until this life.
  final int maxLives;
  /// Where each life rebirths (realm, level); the last entry repeats. Default: Golden Core 9 (M1).
  final List<(int, int)> rebirthAt;
  /// Claim finished Path steps, chapters, dailies and achievements at each check-in (their Qi bonuses are
  /// part of the EXT budget from GC on).
  final bool claimRewards;

  PlayBot({int seed = 7, this.verbose = false, this.bodyPresetMix = true, this.qiFloor = qiFloorDefault, this.buyAutoBt = true, this.maxLives = 2,
      this.rebirthAt = const [(4, 9)], this.claimRewards = false})
      : sim = Sim(GameState()),
        rng = Rng(seed) {
    sim.clock = () => now;
    sim.setCombatSettings(qiFloor: qiFloor);
  }

  double get day => (now - botStartMs) / 86400000;
  int get life => s.rebirths + 1;
  String get realmLabel => '${realms[s.realm].id} ${s.level}';
  String get bodyLabel => s.bodyStage < 0 ? 'Mortal' : '${bodyStages[s.bodyStage].name} ${s.bodyLayer}';

  void note(String m) {
    final line = 'd${day.toStringAsFixed(2)} L$life $realmLabel | $bodyLabel | $m';
    log.add(line);
    // ignore: avoid_print
    if (verbose) print(line);
  }

  void _mark(String label) {
    final key = 'L$life $label';
    if (!mile.containsKey(key)) {
      mile[key] = day;
      note('MILESTONE $label');
    }
  }

  // ------------------------------------------------------------------ the calendar
  /// Plays [days] calendar days or until [done] holds at a check-in.
  void play({int days = 14, bool Function()? done}) {
    for (var d = 0; d < days; d++) {
      final dayStart = botStartMs + d * 86400000;
      now = math.max(now, dayStart);
      final n = 3 + rng.nextInt() % 4; // 3-6 check-ins
      final online = <double>[for (var i = 0; i < n; i++) (d == 0 && i == 0) ? 45 * 60.0 : (6 + rng.nextInt() % 10) * 60.0];
      final onlineTotal = online.fold(0.0, (a, b) => a + b);
      final offline = 12 * 3600 - onlineTotal;
      final night = math.min(offlineCapSeconds, offline * 0.45);
      for (var i = 0; i < n; i++) {
        _night = i == n - 1;
        _session(online[i]);
        if (done != null && done()) return;
        final gap = i == n - 1 ? night : (offline - night) / (n - 1);
        _away(gap);
      }
      daily.add({
        'day': d + 1, 'life': life, 'realm': realmLabel, 'body': bodyLabel, 'stones': s.stones.round(), 'jade': s.jade,
        'alch': sim.skillLevel('alchemy'), 'mine': sim.skillLevel('mining'), 'wood': sim.skillLevel('woodcutting'),
        'fish': sim.skillLevel('fishing'), 'maps': s.bossesCleared.length,
        'qiMax': s.qiMax.round(), 'hpMax': sim.hpMaxEff.round(),
      });
      if (done != null && done()) {
        // reached during the night: the next morning's check-in sees it (and spends what the night
        // brought, so the stone check doesn't count a whole night of income as hoarded)
        _checkIn();
        return;
      }
    }
  }

  void _countAct(Activity a, double secs) {
    final m = actTime.last;
    m[a] = (m[a] ?? 0) + secs;
  }

  void _session(double secs) {
    checkIns++;
    _checkIn();
    var t = 0.0;
    var sinceDecide = 0.0;
    while (t < secs) {
      final a = sim.trib != null ? Activity.battle : s.activity;
      final st0 = s.stones, k0 = s.kills;
      sim.advance(1.0);
      _st('online (kills, bosses, workers)', s.stones - st0);
      killLog.last += s.kills - k0;
      now += 1000;
      t += 1;
      sinceDecide += 1;
      simSeconds += 1;
      _countAct(a, 1);
      if (t % 10 == 0) _quick();
      if (sinceDecide >= 300) {
        sinceDecide = 0;
        _checkIn();
      }
    }
    _checkIn(leaving: true);
  }

  void _away(double secs) {
    if (secs <= 0) return;
    // raw Max Qi: a Max Qi % bonus taken off at the check-in (a method or Talisman swap) lowers Max Qi by design
    final qiMax0 = s.qiMax / s.qiMaxMult, hpMax0 = s.hpMax, realm0 = s.realm, level0 = s.level, stage0 = s.bodyStage, layer0 = s.bodyLayer;
    final bosses0 = s.bossesCleared.length;
    final st0 = s.stones, k0 = s.kills;
    final sum = sim.simulateOffline(secs);
    _st('offline (kills, bosses, workers, bag-full salvage)', s.stones - st0);
    killLog.last += s.kills - k0;
    now += (secs * 1000).round();
    simSeconds += sum.seconds;
    sum.activityTime.forEach(_countAct);
    // invariants of an offline return: nothing that only grows may shrink
    if (s.qiMax / s.qiMaxMult < qiMax0 * (1 - 1e-9)) anomalies.add('d${day.toStringAsFixed(2)} offline lowered Max Qi ${qiMax0.round()} -> ${(s.qiMax / s.qiMaxMult).round()}');
    if (s.hpMax < hpMax0 - 1e-6) anomalies.add('d${day.toStringAsFixed(2)} offline lowered Max HP ${hpMax0.round()} -> ${s.hpMax.round()}');
    if (ladderPos(s.realm, s.level) < ladderPos(realm0, level0) || s.bodyStage < stage0 || (s.bodyStage == stage0 && s.bodyLayer < layer0)) {
      anomalies.add('d${day.toStringAsFixed(2)} offline lost levels');
    }
    if (s.bossesCleared.length < bosses0) anomalies.add('d${day.toStringAsFixed(2)} offline lost a boss clear');
    _afterProgress();
  }

  // ------------------------------------------------------------------ milestones
  /// Every item id the player has held (non-gear: stacks; gear: def ids), for the "never obtained" check.
  final Set<String> seen = {};

  void _afterProgress() {
    for (final it in s.bag) {
      seen.add(it.defId);
    }
    for (var r = 1; r <= s.realm; r++) {
      _mark('${realms[r].id} 1');
    }
    if (s.realm >= 4) _mark('${realms[s.realm].id} ${s.level}');
    if (s.realm == 3 && s.level == 9) _mark('FE 9');
    for (var st = 0; st <= s.bodyStage; st++) {
      _mark('${bodyStages[st].name} 1');
      if (st < s.bodyStage) _mark('${bodyStages[st].name} done');
    }
    for (final id in s.bossesCleared) {
      final m = maps[mapIndexById(id)];
      _mark('boss ${m.n} ${monsters[m.boss]!.name}');
    }
  }

  // ------------------------------------------------------------------ every 10 s online
  void _quick() {
    _breakthroughs();
    _manualRoutine();
    _afterProgress();
  }

  /// Before Routines (FE 1) the player drives the default routine by hand while online: Battle until
  /// the retreat point, Train back to full, then Meditate a while (10 min), then Battle again.
  void _manualRoutine() {
    if (sim.routinesUnlocked || sim.trib != null || s.tribPending != null || sim.inDungeon) return;
    s.autoRoutine = false;
    switch (s.activity) {
      case Activity.battle:
        break;
      case Activity.train:
        if (s.hp >= sim.hpMaxEff - 1e-6) {
          sim.setActivity(Activity.meditate);
          _medStart = now;
        }
      case Activity.meditate:
        if (_medStart < 0) _medStart = now;
        if (sim.battleUnlocked && now - _medStart >= 10 * 60000) {
          _medStart = -1;
          _goBattle();
        }
    }
  }

  // ------------------------------------------------------------------ breakthroughs
  void _breakthroughs() {
    if (sim.trib != null || sim.inDungeon) return;
    var n = 0;
    while (n++ < 30 && s.tribPending == null && sim.qiStatus == BtStatus.ready) {
      final lvl0 = ladderPos(s.realm, s.level);
      final r = sim.attemptQi();
      if (r == 'failRoll') note('gate roll failed (insight ${s.insight})');
      if (r == 'tribulation') {
        note('Tribulation ${sim.pendingTribulation?.numeral} pending');
        pendingAt.add({'life': life, 'day': day, 'hp': s.hp, 'hpMax': sim.hpMaxEff, 'def': sim.def, 'body': bodyLabel,
            'pills': sim.count(healingPill), 'resist': sim.bodyLightningResist});
      }
      if (r == 'realm') note('realm up');
      if (r == 'blocked' || r == 'failPool') break;
      if (ladderPos(s.realm, s.level) == lvl0 && r != 'failRoll') break;
      if (r == 'failRoll') break; // refill and retry at the next check
    }
    n = 0;
    // a sane player doesn't spend HP on a body layer while a tribulation waits for full HP (unless the
    // tribulation is deferred until the body grows, see [_tribDeferred])
    while (n++ < 30 && (s.tribPending == null || _tribDeferred) && sim.bodyStatus == BtStatus.ready) {
      final r = sim.attemptBody();
      if (r == 'stage') note('body stage up');
      if (r != 'level' && r != 'stage') break;
    }
    if (s.realm == 4 && s.level == 9) _mark('GC 9');
  }

  // ------------------------------------------------------------------ the check-in
  /// EXT actually reached (Qi rate / (base rate × rebirth ×)) per realm id: [sum, n], sampled at check-ins.
  final Map<String, List<double>> extSeen = {};

  void _checkIn({bool leaving = false}) {
    sim.onLogin();
    final ext = sim.qiRateNow / (qiRate(s.realm, s.level) * s.rebirthQiMult);
    final e = extSeen.putIfAbsent('L$life ${realms[s.realm].id}', () => [0, 0]);
    e[0] += ext;
    e[1] += 1;
    final dt = simSeconds - _lastCheckSim;
    _lastCheckSim = simSeconds;
    if (_waitReason != null) waits[_waitReason!] = (waits[_waitReason!] ?? 0) + dt / 3600;
    if (buyAutoBt && !s.autoBtOwned && s.jade >= autoBreakthroughJade && sim.buyAutoBreakthrough()) {
      note('Jade shop: Auto-Breakthrough');
      _mark('Auto-Breakthrough bought');
    }
    if (claimRewards) _claim();
    _standIn();
    _breakthroughs();
    _rebirthIfDone();
    _tribulation();
    _arts();
    _gear();
    _workers();
    if (!leaving) _dungeon();
    _where();
    _routine(leaving);
    _waitReason = _gateWait();
    _afterProgress();
  }

  void _claim() {
    sim.claimAllQuests();
    for (final k in List.of(sim.pathClaimable)) {
      sim.claimPathStep(k);
    }
    for (final c in pathChapters) {
      if (sim.chapterReady(c)) sim.claimChapter(c.n);
    }
    if (sim.achievementsUnlocked) {
      for (final a in List.of(sim.achClaimable)) {
        sim.claimAchievement(a.id);
      }
    }
  }

  // ------------------------------------------------------------------ stand-in sources (M2 world content)
  /// Material -> (realm, level of its registry map, units per hour of Battle while it is needed).
  static const worldStandIns = <String, (int, int, double)>{
    'wyrm_blood': (5, 1, 1.0), // map 9 Crimson Desert, Sand Wyrm
    'yin_soul_jade': (5, 4, 1.0), // map 10 Ghost Mist Forest, Corpse King
    'soul_lotus': (5, 4, 2.0), // map 10 herb (Farming 55 later)
    'roc_feather': (6, 1, 1.0), // map 12 Sky Bridge Peaks, Golden Roc
    'roc_blood': (6, 1, 1.0),
    'salamander_heart': (6, 4, 1.0), // map 13 Scorched Volcano
    'blood_ginseng': (6, 4, 2.0), // map 13 herb (Farming 60 later)
  };
  final Map<String, double> standInAcc = {}, standInGranted = {};
  double _battleSeen = 0;

  bool _hasSource(String id) => maps.any((m) => m.bossSig.containsKey(id) || m.materials.containsKey(id) || m.rareMaterials.containsKey(id));

  void _standIn() {
    final battle = actTime.fold(0.0, (a, m) => a + (m[Activity.battle] ?? 0));
    final dh = math.max(0.0, battle - _battleSeen) / 3600;
    _battleSeen = battle;
    if (dh <= 0) return;
    final nd = needs;
    worldStandIns.forEach((id, src) {
      if (!nd.containsKey(id) || _hasSource(id) || ladderPos(s.realm, s.level) < ladderPos(src.$1, src.$2)) return;
      final a = (standInAcc[id] ?? 0) + dh * src.$3;
      final n = a.floor();
      standInAcc[id] = a - n;
      if (n > 0) {
        sim.addItem(id, count: n);
        standInGranted[id] = (standInGranted[id] ?? 0) + n;
      }
    });
  }

  void _rebirthIfDone() {
    final at = rebirthAt[math.min(life - 1, rebirthAt.length - 1)];
    if (life < maxLives && ladderPos(s.realm, s.level) >= ladderPos(at.$1, at.$2) && sim.rebirthBlocked == null && s.tribPending == null) {
      final st0 = s.stones;
      _gear(lastCall: true); // the stones a rebirth would take: spend them first
      final below = [for (final k in gearSlots) if ((sim.equippedItem(k)?.enh ?? 99) < enhanceCap(s.realm)) k].length;
      stonesAtRebirth.add([st0, s.stones, below.toDouble()]);
      final p = sim.rebirthPreview;
      note('REBIRTH: Qi x${p.qiNow.toStringAsFixed(2)} -> x${p.qiNew.toStringAsFixed(2)}, Body x${p.bodyNow.toStringAsFixed(2)} -> '
          'x${p.bodyNew.toStringAsFixed(2)} (body $bodyLabel), stones kept ${p.stonesKept.round()}');
      _mark('rebirth');
      final keepRoutine = s.routine;
      sim.rebirth();
      actTime.add({});
      stoneLog.add({});
      killLog.add(0);
      if (keepRoutine != null && s.routine == null) anomalies.add('rebirth dropped the saved Routine');
      _medStart = -1;
    }
  }

  /// Why the next gate is waiting (null if nothing blocks it), for the blocker table.
  String? _gateWait() {
    if (s.level >= 9 && sim.qiStatus == BtStatus.needPill) {
      final pill = sim.nextRealm?.gatePill;
      return 'Qi gate: no ${items[pill]?.name} (${_missingFor(pill!).keys.join(', ')})';
    }
    if (s.tribPending != null && !_tribDeferred) return 'Tribulation pending';
    if (sim.bodyStatus == BtStatus.needPill) return 'Body gate: ${sim.bodyGateMissing}';
    return null;
  }

  // ------------------------------------------------------------------ tribulation (F21)
  /// The tribulation is hopeless even at full HP (under 50%) while the body can still grow: the player
  /// leaves it pending and goes on with the normal loop (Routine, farming the body gate, body layers)
  /// until the body has caught up. A bot that only postponed, refilled and retried never grew the body
  /// or farmed its gate (a deadlock seen at FE 9 with a Copper Skin 9 body in life 2).
  bool get _tribDeferred {
    if (s.tribPending == null || sim.trib != null) return false;
    final p = sim.tribulationPreview();
    // the Heart Demon mirrors the body, so growing it never helps: prepare (Ward Pill, pills, full HP) and face it
    return p != null && !p.def.mirror && p.survivalAtFull < 0.5 && sim.bodyStatus != BtStatus.nextMilestone;
  }

  void _tribulation() {
    if (s.tribPending == null || sim.trib != null) return;
    final p = sim.tribulationPreview()!;
    if (p.cooldown > 0 || _tribDeferred) return;
    final waited = waits['Tribulation pending'] ?? 0;
    final fight = p.survival >= 0.80 || (p.hpFull && (p.survival >= 0.5 || waited > 6));
    if (!fight) {
      if (s.refillPlan == 0 && !p.hpFull) {
        sim.pauseRoutine();
        sim.postponeTribulation();
        note('Tribulation: ${tribRatingNames[p.rating]} ${(p.survival * 100).round()}% at ${p.hp.round()}/${p.maxHp.round()} HP -> Postpone & refill');
      } else if (p.hpFull && s.activity != Activity.train) {
        sim.pauseRoutine();
        sim.setActivity(Activity.train); // grow Max HP before facing it
        note('Tribulation: full HP but only ${(p.survival * 100).round()}% -> Train');
      }
      return;
    }
    final hp = s.hp, hpMax = sim.hpMaxEff, d = sim.def, pills = sim.count(healingPill);
    final id = p.def.id;
    sim.pauseRoutine();
    sim.startTribulation();
    var guard = 0;
    while (sim.trib != null && guard++ < 6000) {
      sim.step(combatTick);
      simSeconds += combatTick;
    }
    final won = s.tribPending == null;
    tribs.add(TribAttempt(day, p.survival, hp, hpMax, d, bodyLabel, won, pills, id: id));
    note('Tribulation ${p.def.numeral} ${won ? 'cleared' : 'LOST'} (est ${(p.survival * 100).round()}%, ${tribRatingNames[p.rating]})');
    if (!won) sim.postponeTribulation();
  }

  // ------------------------------------------------------------------ techniques
  void _arts() {
    for (var i = 0; i < sim.openArtSlots; i++) {
      if (s.artSlots[i] != null) continue;
      final free = s.knownArts.where((a) => !s.artSlots.contains(a)).toList();
      if (free.isNotEmpty) sim.slotArt(i, free.first);
    }
    while (sim.fragments >= fragmentsPerManual) {
      if (sim.combineFragments() == null) break;
    }
  }

  // ------------------------------------------------------------------ gear
  /// [lastCall]: right before a rebirth (which keeps only 10% of the stones), spend without a reserve.
  void _gear({bool lastCall = false}) {
    // the method that cultivates fastest at the chosen ground (F33), then "Prioritise Qi" on F30
    var bestM = s.equippedMethod;
    var bestR = sim.qiRateNow;
    for (final id in s.knownMethods) {
      sim.equipMethod(id);
      if (sim.qiRateNow > bestR + 1e-9) {
        bestR = sim.qiRateNow;
        bestM = id;
      }
    }
    sim.equipMethod(bestM);
    final g = sim.bestGround('meditate');
    sim.selectGround(g.id);
    sim.autoEquipBest('qi');
    // keep the best piece per slot and tier (for the next life), salvage the rest
    final keep = <String, Item>{};
    for (final it in s.bag.where((i) => i.isGear)) {
      final k = '${it.def.kind.name}:${it.def.tier}';
      final cur = keep[k];
      if (cur == null || _gearScore(it) > _gearScore(cur)) keep[k] = it;
    }
    final junk = [
      for (final it in s.bag)
        if (it.isGear && !sim.isEquipped(it.uid) && !it.locked && !keep.values.contains(it)) it.uid
    ];
    if (junk.isNotEmpty) {
      final st0 = s.stones;
      sim.salvageMany(junk);
      _st('salvage (bot)', s.stones - st0);
    }
    // Spirit Stones (03-Economy: about one meaningful purchase per check-in): the next furnace is saved for
    // once only its price is missing; then the cheapest enhancement strike among the 7 equipped slots,
    // Reforge I on the weakest affix, Comprehension levels; 30% of the rest stays for the Pavilion.
    final nf = sim.nextFurnace;
    final furnaceSave =
        nf != null && sim.skillLevel('alchemy') >= nf.level && nf.materials.entries.every((e) => sim.count(e.key) >= e.value) ? nf.stones : 0.0;
    final floor = lastCall ? 0.0 : math.max(furnaceSave, s.stones * 0.3);
    if (enhanceCap(s.realm) > 0) {
      var guard = 0;
      while (guard++ < 200) {
        Item? pick;
        EnhanceQuote? pq;
        for (final k in gearSlots) {
          final it = sim.equippedItem(k);
          if (it == null) continue;
          final q = sim.enhanceQuote(it.uid);
          if (q.blocked != null || sim.count('refining_stone') < q.refining) continue;
          if (pq == null || q.stones < pq.stones) {
            pick = it;
            pq = q;
          }
        }
        if (pick == null || s.stones - pq!.stones < floor) break;
        final st0 = s.stones;
        final r = sim.enhance(pick.uid);
        _st('enhance', s.stones - st0);
        if (r == 'short' || r == 'blocked') break;
      }
    }
    // Reforge I (FE, 1 Dao Pattern Stone): reroll the value of the equipped piece's weakest affix/stat
    var reforges = 0;
    while (sim.reforgeUnlocked && sim.count('dao_pattern_stone') >= reforgeDao && reforges++ < 3) {
      (Item, String)? worst;
      var worstQ = 2.0;
      for (final k in gearSlots) {
        final it = sim.equippedItem(k);
        if (it == null) continue;
        final m = it.def.isAccessory ? it.stats : it.affixes;
        for (final e in m.entries) {
          final rg = sim.reforgeRange(it, e.key.split('.').first);
          final q = rg[1] > rg[0] ? (e.value - rg[0]) / (rg[1] - rg[0]) : 1.0;
          if (q < worstQ) {
            worstQ = q;
            worst = (it, e.key);
          }
        }
      }
      if (worst == null || worstQ > 0.6) break;
      final q = sim.reforgeQuote(worst.$1.uid, worst.$2);
      if (q.blocked != null || s.stones - q.stones < floor) break;
      final st0 = s.stones;
      sim.reforge(worst.$1.uid, worst.$2);
      _st('reforge', s.stones - st0);
    }
    // Comprehension levels (duplicate manuals) for the equipped arts and the method
    for (final id in [...s.artSlots.whereType<String>(), s.equippedMethod]) {
      final c = sim.levelUpCost(id);
      if (c == null || (s.comprehension[id] ?? 0) < c.$1 || s.stones - c.$2 < floor) continue;
      final st0 = s.stones;
      if (sim.levelUpTechnique(id)) _st('comprehension', s.stones - st0);
    }
    // Pavilion: a sword that beats the equipped one for at most 40% of the stones
    if (sim.pavilionUnlocked && !sim.bagFull) {
      for (final o in sim.pavilionStock) {
        if (o.sold || o.price > s.stones * 0.4 || s.stones - o.price < furnaceSave) continue;
        if (sim.equipDelta(o.item)['power']! > 0.03 * sim.combatPower) {
          final st0 = s.stones;
          final ok = sim.buyPavilion(o.index);
          _st('pavilion', s.stones - st0);
          if (ok) {
            note('Pavilion: bought ${sim.displayName(o.item)} for ${o.price.round()}');
            sim.autoEquipBest('qi');
          }
          break;
        }
      }
    }
    if (sim.furnaceUpgradeBlock() == null && sim.nextFurnace != null) {
      final st0 = s.stones;
      sim.upgradeFurnace();
      _st('furnace', s.stones - st0);
      note('Built the ${sim.furnaceDef.name}');
    }
  }

  double _gearScore(Item it) {
    final st = sim.effStats(it);
    return (st['dmg'] ?? 0) * 100 + (st['hp'] ?? 0) + (st['atk'] ?? 0) * 10 + (st['spd'] ?? 0) * 5 + it.rarity.index * 3 + it.def.tier * 50 +
        st.length;
  }

  // ------------------------------------------------------------------ what the next gates need
  /// Items the next Qi gate, the body gate and their pills still need: {item: missing}.
  Map<String, int> get needs {
    final out = <String, int>{};
    void need(String id, int n) {
      final miss = n - sim.count(id);
      if (miss > 0) out[id] = math.max(out[id] ?? 0, miss);
    }

    // Alchemy XP: herbs to level Alchemy up to the next gate pill's level (healing pills, mending...)
    final gp = _nextGatePill;
    if (s.realm >= 2 && gp != null && sim.skillLevel('alchemy') < alchemyRecipes[gp]!.level) {
      need('spirit_grass', 20 + 40);
      if (s.realm >= 4) need('purple_cloud_grass', 20);
      if (s.realm >= 5) need('snow_lotus', 10);
    }
    // Healing Pills for the tribulations (II six strikes, III nine): Spirit Grass drops on maps 1-3 only
    if (s.realm >= 4 && sim.count(healingPill) < 12) need('spirit_grass', 2 * (12 - sim.count(healingPill)));
    // Qi: the next gate pill from FE on (the Foundation Pill comes as the Elder's gift once), and the gate's
    // raw items (NS -> SF: Soul Lotus x3)
    if (s.realm >= 3 || (s.realm == 2 && s.level >= 5 && sim.count('foundation_pill') == 0 && s.giftedFoundationPill)) {
      if (gp != null && sim.count(gp) == 0) alchemyRecipes[gp]!.inputs.forEach(need);
      if (s.realm + 1 < realms.length) realms[s.realm + 1].gateItems.forEach(need);
    }
    // body: the current stage's gate materials and the Marrow Pill's inputs
    if (sim.bodyUnlocked && s.bodyStage + 1 < bodyStages.length) {
      final mats = bodyStages[s.bodyStage].materials;
      final reserve = Map<String, int>.of(mats);
      if (mats.containsKey('marrow_pill') && sim.count('marrow_pill') == 0) {
        alchemyRecipes['marrow_pill']!.inputs.forEach((k, v) => reserve[k] = (reserve[k] ?? 0) + v);
        reserve.remove('marrow_pill');
      }
      reserve.forEach(need);
    }
    return out;
  }

  /// The gate pill of the next realm (null at the ceiling and before QS).
  String? get _nextGatePill => s.realm + 1 < realms.length ? realms[s.realm + 1].gatePill : null;

  Map<String, int> _missingFor(String pill) {
    final out = <String, int>{};
    alchemyRecipes[pill]?.inputs.forEach((k, v) {
      final m = v - sim.count(k);
      if (m > 0) out[k] = m;
    });
    if (alchemyRecipes[pill] != null && sim.skillLevel('alchemy') < alchemyRecipes[pill]!.level) {
      out['Alchemy ${alchemyRecipes[pill]!.level}'] = 1;
    }
    return out;
  }

  /// Quantities the gate plans hold back from XP crafts and the Forge.
  Map<String, int> get reserve {
    final out = <String, int>{};
    void add(Map<String, int> m) => m.forEach((k, v) => out[k] = (out[k] ?? 0) + v);
    final gp = _nextGatePill;
    if (s.realm >= 3 && gp != null && sim.count(gp) == 0) add(alchemyRecipes[gp]!.inputs);
    if (s.realm + 1 < realms.length) add(realms[s.realm + 1].gateItems);
    if (sim.bodyUnlocked && s.bodyStage + 1 < bodyStages.length) {
      add(bodyStages[s.bodyStage].materials);
      if (bodyStages[s.bodyStage].materials.containsKey('marrow_pill') && sim.count('marrow_pill') == 0) {
        add(alchemyRecipes['marrow_pill']!.inputs);
      }
    }
    return out;
  }

  // ------------------------------------------------------------------ workers
  void _workers() {
    final slots = sim.workerSlots;
    if (slots == 0) return;
    final nd = needs;
    // Mining: the ore a gate needs, else the best open node (XP)
    final open = [for (final n in miningNodes) if (sim.miningNodeState(n) == 'open') n];
    MiningNode node = open.last;
    for (final n in open) {
      if (nd.containsKey(n.ore)) node = n;
    }
    // the first lives' Thunder Rock / Glacial Vein outputs have no M1 use beyond furnaces: prefer crystal (until
    // Nascent Soul, where the Starsilver Lode at Mining 60 waits: then the highest node, for XP)
    if (!nd.containsKey(node.ore) && (node.ore == 'thunder_crystal' || node.ore == 'ice_jade') && s.realm < 5) {
      node = open.lastWhere((n) => n.ore != 'thunder_crystal' && n.ore != 'ice_jade');
      if (sim.nextFurnace?.materials.containsKey('thunder_crystal') == true &&
          sim.count('thunder_crystal') < 10 &&
          open.any((n) => n.ore == 'thunder_crystal')) {
        node = open.firstWhere((n) => n.ore == 'thunder_crystal');
      }
    }
    final alchemyOn = sim.skillUnlocked('alchemy') && slots >= 2;
    final mineSlot = 0;
    final cur = s.workers.length > mineSlot ? s.workers[mineSlot].job : null;
    if (cur == null || cur.skill != 'mining' || cur.id != node.id) {
      if (sim.startMining(mineSlot, node.id)) note('Worker 1: mining ${node.name}');
    }
    if (!alchemyOn) return;
    const alch = 1;
    final w = s.workers[alch];
    final job = _pickAlchemy();
    // a gate pill or the Marrow Pill jumps the queue; anything else lets the running batch finish (a
    // gathering stopgap always yields to a brew)
    final urgent = job != null && (alchemyRecipes[job.$1]!.kind == 'gate' || job.$1 == 'marrow_pill');
    final gathering = w.job != null && isGatherSkill(w.job!.skill);
    if (w.queue.isNotEmpty && !gathering && !(urgent && w.job?.id != job.$1)) return;
    if (job != null) {
      sim.startAlchemy(alch, job.$1, count: job.$2);
    } else if (w.queue.isEmpty) {
      // nothing to brew: the worker gathers (v1.0 skills) until the next check-in finds a brew
      final skill = sim.skillUnlocked('fishing') ? 'fishing' : sim.skillUnlocked('woodcutting') ? 'woodcutting' : null;
      if (skill != null && sim.startGathering(alch, sim.bestGatherNode(skill).id)) {
        note('Worker 2: ${lifeSkill(skill).name} at ${sim.bestGatherNode(skill).name}');
      }
    }
  }

  /// The next brew: the gate pill when it can be made, else the Marrow Pill, else Healing Pills to a
  /// stock of 8, else the best XP craft the surplus pays for.
  (String, int)? _pickAlchemy() {
    final lvl = sim.skillLevel('alchemy');
    bool can(String id, int n) {
      final r = alchemyRecipes[id]!;
      if (lvl < r.level) return false;
      return r.inputs.entries.every((e) => sim.count(e.key) >= e.value * n);
    }

    final gp = _nextGatePill;
    if (s.realm >= 3 && gp != null && sim.count(gp) == 0 && can(gp, 1)) return (gp, 1);
    // a ward for the pending tribulation (I-III: Lightning Ward, IV: Heart Demon Ward)
    final tp = s.tribPending;
    if (tp == 'trib4' && sim.count(heartDemonWardPill) == 0 && can(heartDemonWardPill, 1)) return (heartDemonWardPill, 1);
    if (tp != null && tp != 'trib4' && sim.count(lightningWardPill) == 0 && can(lightningWardPill, 1)) return (lightningWardPill, 1);
    if (s.realm == 2 && sim.count('foundation_pill') == 0 && s.giftedFoundationPill && can('foundation_pill', 1)) return ('foundation_pill', 1);
    if (sim.bodyUnlocked && s.bodyStage == 1 && sim.count('marrow_pill') == 0 && can('marrow_pill', 1)) return ('marrow_pill', 1);
    final res = reserve;
    int surplus(String id) => sim.count(id) - (res[id] ?? 0);
    int crafts(String id) {
      final r = alchemyRecipes[id]!;
      if (lvl < r.level) return 0;
      var n = 1 << 20;
      for (final e in r.inputs.entries) {
        n = math.min(n, surplus(e.key) ~/ e.value);
      }
      return math.max(0, n);
    }

    final stock = s.realm >= 4 ? 12 : 8; // Tribulations II-III have six and nine strikes (only Healing Pills fire there)
    final heal = s.realm >= 4 ? sim.count(healingPill) : sim.count(healingPill) + sim.count('greater_healing_pill');
    if (heal < stock && crafts(healingPill) > 0) return (healingPill, math.min(stock - heal, crafts(healingPill)));
    (String, int)? best;
    var bestXp = 0.0;
    for (final r in alchemyRecipes.values) {
      if (r.kind == 'gate' || r.id == 'marrow_pill') continue;
      final n = crafts(r.id);
      if (n <= 0) continue;
      final xps = r.xp / r.seconds;
      if (xps > bestXp) {
        bestXp = xps;
        best = (r.id, math.min(n, 20));
      }
    }
    return best;
  }

  // ------------------------------------------------------------------ dungeon D1
  void _dungeon() {
    // v1.0: the deepest open dungeon with entries left (D3 Beast Valley, D2 the Tomb, D1 Spirit Vein Cave)
    final d = dungeons.reversed.firstWhere((x) => sim.dungeonUnlocked(x.id) && sim.dungeonEntriesLeft(x.id) > 0, orElse: () => d1);
    final id = d.id;
    if (!sim.dungeonUnlocked(id) || sim.inDungeon || sim.trib != null || s.tribPending != null) return;
    if (sim.dungeonEntriesLeft(id) <= 0 || s.hp < 0.7 * sim.hpMaxEff) return;
    // the deepest open tier the bot hasn't failed twice at this realm
    var tier = 0;
    for (var t = d.tiers.length - 1; t >= 0; t--) {
      if (sim.dungeonTierOpen(id, t) && (_dungeonFails['$id$t@${s.realm}.${s.level}'] ?? 0) < 2) {
        tier = t;
        break;
      }
    }
    final stars = sim.dungeonStars(id);
    if (tier < stars.length && stars[tier] > 0 && tier == sim.highestClearedTier(id) && !sim.dungeonTierOpen(id, tier + 1)) {
      final st0 = s.stones;
      sim.sweepDungeon(id, tier: tier);
      _st('dungeon', s.stones - st0);
      return;
    }
    final wasRoutine = s.routineOn;
    final st0 = s.stones;
    if (!sim.startDungeon(id, tier)) return;
    var guard = 0;
    while (sim.inDungeon && guard++ < 4000) {
      sim.step(combatTick);
      now += 100;
      simSeconds += combatTick;
      _countAct(Activity.battle, combatTick);
    }
    _st('dungeon', s.stones - st0);
    final r = sim.lastDungeonResult;
    if (r != null && !r.won) _dungeonFails['$id$tier@${s.realm}.${s.level}'] = (_dungeonFails['$id$tier@${s.realm}.${s.level}'] ?? 0) + 1;
    note('${id.toUpperCase()} tier ${tier + 1}: ${r?.won == true ? 'won ${r!.stars}*' : 'lost'}');
    if (wasRoutine) sim.startRoutine();
  }

  // ------------------------------------------------------------------ where to battle
  int get frontierMap {
    var f = 0;
    for (var i = 0; i < maps.length; i++) {
      if (sim.mapUnlocked(i)) f = i;
    }
    return f;
  }

  /// A map/zone the player wins comfortably (zone win rate >= 85%), or null.
  int? _goodZone(int i) {
    for (var z = 2; z >= 0; z--) {
      if (!sim.zoneOpen(i, z)) continue;
      if (sim.combatEstimate(i, z).winRate >= 0.85) return z;
    }
    return null;
  }

  void _where() {
    if (!sim.battleUnlocked || sim.inDungeon || (s.tribPending != null && !_tribDeferred)) return;
    final nd = needs;
    // 1) a boss drop or map material the next gate needs, from a map already open
    for (final id in nd.keys) {
      for (var i = 0; i < maps.length; i++) {
        final m = maps[i];
        if (!sim.mapUnlocked(i)) continue;
        if (m.bossSig.containsKey(id) && sim.bossClearedOn(i) && sim.powerCheck(i) >= powerRed) {
          _goTo(i, 2, farm: true, why: 'farm ${monsters[m.boss]!.name} for ${items[id]!.name}');
          return;
        }
        if (m.materials.containsKey(id) || m.rareMaterials.containsKey(id)) {
          final z = _goodZone(i);
          if (z != null && !(m.bossSig.containsKey(id))) {
            _goTo(i, z, farm: sim.zoneCleared(i, z), why: 'farm ${m.name} for ${items[id]!.name}');
            return;
          }
        }
      }
    }
    // 2) the frontier: Auto-Advance on the newest map the player can fight in; the boss fights itself
    //    once its Power Check is green (combat.dart _spawn)
    var f = frontierMap;
    while (f > 0 && _goodZone(f) == null) {
      f--;
    }
    final z = sim.frontierZone(f);
    final cleared = sim.bossClearedOn(f);
    if (cleared) {
      // a cleared boss on the last reachable map: farm its zone 3 (respawning boss, best loot)
      _goTo(f, 2, farm: true, why: 'farm ${maps[f].name} boss');
    } else {
      _goTo(f, _goodZone(f) ?? z, farm: false, why: 'frontier ${maps[f].name}');
    }
  }

  void _goTo(int i, int z, {required bool farm, required String why}) {
    if (s.mapIdx == i && math.min(s.zone, 2) == z && s.farmMode == farm) return;
    if (s.mapIdx == i && !farm && !s.farmMode && s.zone >= z) return; // Auto-Advance is moving on by itself
    final wasRoutine = s.routineOn;
    final act = s.activity;
    if (sim.travel(i, zone: z, farm: farm)) {
      note('travel: $why (zone ${z + 1})');
      if (wasRoutine) {
        sim.startRoutine();
      } else if (act != Activity.battle && !sim.routinesUnlocked) {
        sim.setActivity(act); // the manual routine decides when to fight
      }
    }
  }

  void _goBattle() {
    sim.setActivity(Activity.battle);
  }

  // ------------------------------------------------------------------ Routine (F60)
  void _routine(bool leaving) {
    if ((s.tribPending != null && !_tribDeferred) || sim.trib != null) return;
    if (sim.routinesUnlocked) {
      // The typical profile trains ~30% of the time (03-Economy). Grind & Grow alone never grows Max HP
      // (its Train step ends at full), so the player switches to Body Focus while Train is under 30%.
      final a = actTime.last;
      final tot = a.values.fold(0.0, (x, y) => x + y);
      final train = tot <= 0 ? 0.0 : (a[Activity.train] ?? 0) / tot;
      final med = tot <= 0 ? 0.0 : (a[Activity.meditate] ?? 0) / tot;
      // overnight the player leaves the main loop on (Grind & Grow); Body Focus only for day gaps
      // A tribulation left pending until the body catches up (_tribDeferred) means Body Focus, day and night:
      // with M2 monsters that drain HP (balance pass 2026-11-23), Grind & Grow's Train step only refills, so a
      // bot that kept to it never grew the body its tribulation waited on (seen: NS 9 for 50+ days).
      final want = bodyPresetMix && _tribDeferred
          ? 'Body Focus'
          : !bodyPresetMix || _night || med < 0.40 || train >= 0.28 ? 'Grind & Grow' : 'Body Focus';
      if (s.routine?.name != want) {
        sim.applyRoutinePreset(want == 'Grind & Grow' ? 'grind' : 'body');
        if (s.routineOn) sim.startRoutine();
        note('Routine: $want');
      }
      if (!s.routineOn && s.refillPlan == 0) sim.startRoutine();
      return;
    }
    // before FE 1: Meditate while away (the default routine never meditates by itself)
    if (leaving) {
      sim.setActivity(Activity.meditate);
      _medStart = now;
    }
  }
}
