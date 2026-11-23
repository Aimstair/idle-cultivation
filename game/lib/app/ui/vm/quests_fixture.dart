// Board fixtures for F54 Quests, F55 Honours, F56 Ranks and F68 Mail (dev builds only, `?board=F54` ...).
// F56 shows the boards as if fetched from the server (services/leaderboard.dart): the board's sample
// cultivators on the podium and rows, you at #1,284 ▲36 on Power; F56R / F56T the Realm and Trial Tower
// tabs, F56O a build without a server (only your own score), F56N the name sheet.
// The controller loads the boards' sample save (Lin Yue, Golden Core 4); this sets the quest state the
// boards show (the five dailies with their progress, 3/5 merit, 4/7 weekly points, Path chapter 3 at
// "Defeat the Thunder Hawk", the Cultivation honours, the four letters) and opens the route. Numbers
// the sim derives (rewards, power, ranks) stay live. The sim is frozen (`&live=1` lets it run).

import 'dart:math' as math;
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../controller.dart';
import '../../services/leaderboard.dart';

abstract final class QuestsFixture {
  static void apply(GameController g, String board) {
    final live = Uri.base.queryParameters['live'] == '1';
    g.timeScale = live ? 1 : 0;
    final st = g.state, sim = g.sim;
    st.installDay = sim.today - 12;
    st.playSeconds = 40 * 3600;
    st.kills = 5230;
    st.bestLadder = ladderPos(st.realm, st.level);
    final q = st.qst;
    final now = sim.clock();
    q
      ..day = dayIndex(now)
      ..week = weekIndex(now)
      ..welcomed = true
      ..killsSeen = st.kills
      ..loginDays = 12
      ..lastLoginDay = dayIndex(now)
      ..seed = 7;
    QuestSlot slot(String id, double p, {bool claimed = false}) {
      final d = dailyQuestById(id);
      return QuestSlot(id, d.target, sim.resolveReward(d.reward), p: p, claimed: claimed, told: p >= d.target);
    }

    // F54: Defeat 200 monsters 143/200 · Craft 3 pills 3/3 · Defeat any map boss 3 times 1/3 · Mine 50 ore 50/50 ·
    // Collect offline gains once 1/1 (claimed); 3/5 merit, the jade chest ready; Weekly Chest 4/7
    q.daily = [slot('dq_kill', 143), slot('dq_pills', 3), slot('dq_boss', 1), slot('dq_mine', 50), slot('dq_offline', 1, claimed: true)];
    q.weekly = [
      for (final d in weeklyQuests) QuestSlot(d.id, d.target, sim.resolveReward(d.reward), p: 3120),
    ];
    q.weekPts = 4;
    q.weekClaimed = [2, 4];
    // the Path: chapters 1-2 done and claimed, chapter 3 steps 1-3 done (the third still to claim)
    final done = <String>[
      for (final c in pathChapters.take(2)) for (var i = 1; i <= c.steps.length; i++) 'c${c.n}.$i',
      'c3.1', 'c3.2', 'c3.3',
    ];
    q.pathDone = done;
    q.pathClaimed = [for (final k in done) if (k != 'c3.3') k];
    q.chapClaimed = [1, 2];
    if (board == 'F54V') {
      // Void Breaking 9: chapters 1-5 claimed, chapter 6 done with its reward to claim (the closing beat)
      st
        ..realm = 7
        ..level = 9
        ..bestLadder = ladderPos(7, 9);
      final all = [for (final c in pathChapters) for (final (k, _) in sim.pathSteps(c)) k];
      q.pathDone = all;
      q.pathClaimed = all;
      q.chapClaimed = [1, 2, 3, 4, 5];
    }
    // honours: the Cultivation row states of F55 (Golden Core ready, Closed-Door Hermit 17.4 h, Stubborn Heart 4/10)
    q.c = {'medSec': 17.4 * 3600, 'trainSec': 9.2 * 3600, 'btFail': 4, 'injuriesSurvived': 1, 'medTaps': 1000, 'boss.map01': 31, 'baths': 12,
      'salvaged': 140, 'dungeonWon': 9, 'kill.map01': 1200, 'mined.copper_ore': 400, 'brew.foundation_pill': 3, 'brew.golden_core_pill': 1,
      'forged': 6, 'viewRebirth': 1, 'bodyBest': 1};
    const claimed = ['first_breath', 'boundless_sea', 'foundation_laid', 'bitter_lesson', 'endless_meditation', 'first_blood',
      'copper_skin', 'miner_1', 'alchemist_1', 'wanderer_grounds'];
    q.achDone = [...claimed, if (board == 'F55') 'golden_core'];
    q.achClaimed = [...claimed];
    q.title = 'Core Disciple';
    q.titlesSeen = ['Outer Disciple', 'Inner Disciple', 'Core Disciple'];
    q.rank0 = {'realm': ladderPos(st.realm, st.level).toDouble(), 'power': sim.combatPower * .97};
    // F68: Thunder Peak compensation (2 days ago, 6d 11h left), Lantern Festival gift, the Weekly Chest letter, the welcome
    // letter claimed 12 days ago
    const day = 86400000;
    q.mail = [];
    q.mailSeq = 0;
    final welcome = sim.sendMail('welcome', gifts: sim.resolveReward(welcomeMailGifts), sentMs: now - 12 * day - 3600000)
      ..read = true
      ..claimed = true
      ..claimedMs = now - 12 * day;
    welcome.read = true;
    sim.sendMail('weekly_chest', title: 'Weekly Chest · 7 / 7 merit', sentMs: now - 3 * day, days: 32,
        gifts: <String, double>{for (final t in weeklyChestTiers) ...sim.resolveReward(t.reward)});
    sim.sendMail('event_gift', title: 'Lantern Festival gift', sentMs: now - 2 * day - 3600000, days: 6, gifts: {'spirit_pearl': 1, 'spirit_rice': 3})
        .expiresMs = now + 2 * day + 13 * 3600000 + 1800000;
    sim.sendMail('compensation', title: 'Thunder Peak compensation',
        body: 'Young cultivator, a storm over Thunder Peak scattered the Qi of the land for a little over an hour on the 18th day. '
            'The Elders have set it right, and send this small token so your cultivation loses nothing. May your Golden Core shine.',
        sentMs: now - 2 * day, gifts: {'jade': 50, 'qi_recovery_pill': 2, 'stones': 5000})
        .expiresMs = now + 6 * day + 11 * 3600000 + 1800000;
    sim.events.clear();
    g.initialRoute = switch (board) {
      'F55' => '/achievements',
      'F56' || 'F56O' => '/ranks',
      'F56R' => '/ranks?tab=realm',
      'F56T' => '/ranks?tab=tower',
      'F56N' || 'F56NT' || 'F56NB' => '/ranks?name=1',
      'F68' => '/mail',
      'F54P' || 'F54V' => '/quests?tab=path',
      _ => '/quests?tab=${Uri.base.queryParameters['tab'] ?? 'daily'}', // &tab=weekly|path|honours for the other tabs
    };
    st.activity = Activity.meditate;
    // the name sheet's three rename states (sim/naming.dart): F56N the free first rename, F56NT two Name
    // Talismans owned, F56NB none (the Buy button)
    if (board == 'F56NT' || board == 'F56NB') {
      st
        ..freeRenameUsed = true
        ..nameTalismans = board == 'F56NT' ? 2 : 0;
    }
    if (board.startsWith('F56')) _ranks(g, board);
  }

  /// The three boards with the sample cultivators (content/quests.dart rankSamples) and your own rank.
  static void _ranks(GameController g, String board) {
    final lb = Leaderboards.i..debugReset();
    if (board == 'F56O') return; // no server in this build
    final sim = g.sim, st = g.state;
    final now = lb.clock();
    if (board == 'F56T') {
      st.tw
        ..week = weekIndex(now)
        ..weekBest = 12
        ..bestEver = 18;
    }
    int floorAt(double power) => 1 + (math.log(power / sim.towerRecommended(1)) / math.log(towerFloorMult)).floor();
    List<LbRow> rows(double Function(RankSample) score) {
      final xs = [...rankSamples]..sort((a, b) => score(b).compareTo(score(a)));
      return [for (final (i, x) in xs.indexed) LbRow(i + 1, x.name, x.title, x.sprite.startsWith('hero_f'), x.realm, x.level, score(x), art: x.sprite)];
    }
    const h = 3600000;
    final (week, weekEnds) = lbPeriodAt('tower', now);
    lb.debugFixture([
      // "Season 3 · ends in 12d 4h", you #1,284 (▲36 today)
      LbBoard('power', 2, rows((x) => x.power), endsMs: now + (12 * 24 + 4) * h + h ~/ 2, total: 5210,
          me: LbMe(rank: 1284, score: 12480 * Balance.unit), fetchedMs: now),
      LbBoard('realm', 0, rows((x) => ladderPos(x.realm, x.level).toDouble()), total: 8930,
          me: LbMe(rank: 2310, score: ladderPos(st.realm, st.level).toDouble()), fetchedMs: now),
      LbBoard('tower', week, rows((x) => floorAt(x.power).toDouble()), endsMs: weekEnds, total: 1460,
          me: board == 'F56T' ? LbMe(rank: 412, score: st.tw.weekBest.toDouble()) : null, fetchedMs: now),
    ], dayStart: {'power': 1320, 'realm': 2322, 'tower': 431});
  }
}
