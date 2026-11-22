// Full M1 playthrough (M1-PLAN §3.3 pacing bot, §8 S6 exit criterion "testers enjoy the first week
// (accelerated), no progression blockers"): a fresh save played by the typical-player bot
// (test/playthrough/bot.dart) with the default combat settings (Qi floor 25%, arts on Auto) through life 1
// to Golden Core 9, a rebirth, and life 2 back to Golden Core 9, with ~12 effective hours a day, 3-6
// check-ins and offline gaps on the analytic offline sim.
// Prints the milestone table against 03-Economy "Resulting milestones" (typical) and checks that
// nothing blocks progression. Tagged `playthrough` (~20-40 s each): `flutter test --tags playthrough`,
// or skip with `--exclude-tags playthrough`. `--dart-define=SEED=n` replays another player.
@Tags(['playthrough'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';

import 'bot.dart';

const seed = int.fromEnvironment('SEED', defaultValue: 3);

/// 03-Economy "Resulting milestones" (typical, recommended route), calendar day (0-based: 1.1 = early day 2).
/// Moved 2026-10-25 with the x4 refill boost (was GC 1 1.1, rebirth 4.2, life 2's GC 9 7.0).
const targets = {'L1 GC 1': 0.7, 'L1 rebirth': 2.2, 'L2 GC 9': 3.7, 'L2 NS 1': 4.5, 'L2 rebirth': 6.5, 'L3 rebirth': 10.5, 'L4 SF 1': 14.6,
  'L4 VB 1': 23.0};

void report(PlayBot bot) {
  // ignore: avoid_print
  void p(Object o) => print(o);
  final m = bot.mile;
  p('--- milestones (calendar day, 0-based; 1.0 = the start of day 2) ---');
  final keys = m.keys.toList()..sort((a, b) => m[a]!.compareTo(m[b]!));
  for (final k in keys) {
    final t = targets[k];
    p('${m[k]!.toStringAsFixed(2).padLeft(6)}  $k${t == null ? '' : '   (target ~$t)'}');
  }
  p('--- activity split per life (meditate / train / battle; target 40 / 30 / 30) ---');
  for (var i = 0; i < bot.actTime.length; i++) {
    final a = bot.actTime[i];
    final tot = a.values.fold(0.0, (x, y) => x + y);
    if (tot <= 0) continue;
    String pc(Activity x) => '${((a[x] ?? 0) / tot * 100).round()}%';
    p('life ${i + 1}: ${(tot / 3600).toStringAsFixed(1)} h · ${pc(Activity.meditate)} / ${pc(Activity.train)} / ${pc(Activity.battle)}');
  }
  p('--- Spirit Stones per life (income + / spend -; 03-Economy: about one meaningful purchase per check-in) ---');
  for (var i = 0; i < bot.stoneLog.length; i++) {
    final l = bot.stoneLog[i];
    final inc = l.values.where((v) => v > 0).fold(0.0, (a, b) => a + b), out = l.values.where((v) => v < 0).fold(0.0, (a, b) => a + b);
    p('life ${i + 1}: kills ${bot.killLog[i]} · income ${(inc / 1e6).toStringAsFixed(2)}M · spent ${(-out / 1e6).toStringAsFixed(2)}M '
        '(${inc > 0 ? (-out / inc * 100).round() : 0}%) · ${l.map((k, v) => MapEntry(k.split(' ').first, v.round()))}');
  }
  for (final r in bot.stonesAtRebirth) {
    p('at rebirth: ${r[0].round()} stones before the last spend, ${r[1].round()} after (10% kept); '
        '${r[2].round()} equipped pieces still below the enhancement cap');
  }
  p('--- EXT reached (Qi rate / base rate, check-in average; budget FE 2.0, GC 2.9) ---');
  bot.extSeen.forEach((k, v) => p('$k: ×${(v[0] / v[1]).toStringAsFixed(2)}'));
  p('--- gate waits (simulated hours at check-ins) ---');
  bot.waits.forEach((k, v) => p('${v.toStringAsFixed(1).padLeft(6)} h  $k'));
  if (bot.standInGranted.isNotEmpty) {
    p('--- stand-in sources (M2 world maps missing from this build) ---');
    bot.standInGranted.forEach((k, v) => p('$k: ${v.round()}'));
  }
  p('--- Tribulations ---');
  for (final t in bot.tribs) {
    p(t);
  }
  for (final l in bot.log.where((l) => l.contains('Tribulation'))) {
    p(l);
  }
  p('--- days ---');
  for (final d in bot.daily) {
    p(d);
  }
  p('--- items never held ---');
  p([for (final id in items.keys) if (!bot.seen.contains(id)) id].join(', '));
  p('--- anomalies ---');
  for (final a in bot.anomalies) {
    p(a);
  }
  p('check-ins: ${bot.checkIns}, simulated ${(bot.simSeconds / 3600).toStringAsFixed(1)} h');
}

void main() {
  test('typical player, default Qi floor 25%: life 1 to GC 9, rebirth, life 2 to GC 9, no blockers', () {
    // The main pacing test (user, 2026-10-22): combat arts stay on Auto and spend Qi down to the default
    // floor (25% since 2026-10-25, with art costs of 2-4% of Max Qi per cast, 06-Techniques); this player
    // still meets the 03-Economy typical targets. The player buys the Jade-shop Auto-Breakthrough with the
    // free first-clear Jade.
    final bot = PlayBot(seed: seed, qiFloor: qiFloorDefault);
    bot.play(days: 16, done: () => bot.mile.containsKey('L2 GC 9'));
    report(bot);
    final m = bot.mile;
    expect(bot.s.qiFloor, qiFloorDefault);
    expect(m.containsKey('L2 GC 9'), true, reason: bot.log.reversed.take(40).join('\n'));
    expect(bot.anomalies, isEmpty);
    // pacing with the x4 refill boost (2026-10-25, user chose the faster game) and the enemy damage that
    // charges the boosted in-fight regen back (content/maps.dart regenCompPerSecond, same day: battles as
    // hard as before the boost). Measured, seeds 1-12: GC 1 at 1.12-3.00 (2.00 / 1.29 / 1.29 / 2.29 / 2.28 /
    // 2.07 / 1.22 / 1.29 / 2.00 / 3.00 / 1.12 / 2.14 for seeds 1-12; it lands late on day 1 or after the
    // first or second night), the rebirth at 3.00-5.00 (3.28 / 3.17 / 3.00 / 4.00 / 5.00 / 4.21 / 4.00 /
    // 3.09 / 4.28 / 5.00 / 3.22 / 4.21), life 2's GC 9 at 4.50-7.14 (5.50 / 4.50 / 5.14 / 5.14 / 6.50 / 6.23 /
    // 5.50 / 5.50 / 7.14 / 6.50 / 5.50 / 6.29). With the boost and no compensation (seeds 1-12) GC 1 was at
    // 1.12-3.00 (median 1.2), the rebirth 3.00-5.29, GC 9 4.50-8.07 (median 5.5): about the same except GC 1,
    // which now lands after the first night in half of the seeds. The bot trails the workbook route (GC 0.7,
    // rebirth 2.2, GC 9 3.7) by about 1.5x: check-in gaps and Battle's share of the day. Bounds: about half
    // a day past the slowest seed.
    expect(m['L1 GC 1']!, lessThan(3.5));
    expect(m['L1 rebirth']!, inInclusiveRange(2.5, 5.5));
    expect(m['L2 GC 9']!, lessThan(7.75));
    // no gate waits on something that never comes (a wait past a day is a blocker)
    for (final e in bot.waits.entries) {
      expect(e.value, lessThan(24), reason: e.key);
    }
    // Tribulation I happened in both lives and was cleared
    expect(bot.tribs.where((t) => t.won).length, 2);
    // the split stays near the typical 40/30/30. With the x4 boost HP refills fast, so Train shrinks and the
    // fixed-length steps (Battle until the retreat point, Meditate 60 min) take a bigger share. Battle steps
    // are as long as before the boost (the enemies charge the boosted regen back), but Train is 4x shorter:
    // life 1 measured (meditate / train / battle %, seeds 1-12) 39/17/44, 35/32/33, 41/9/50, 40/15/45,
    // 38/21/41, 34/32/35, 36/21/43, 40/18/42, 34/31/35, 39/19/42, 37/37/26, 34/28/37 (Battle 26-50%, mean 39%;
    // before the boost, seeds 1-6: 31 / 39 / 34 / 28 / 22 / 39%, Train 22-53%; with the boost and no
    // compensation, seeds 1-12: Battle 32-50%, mean 40%)
    final a = bot.actTime.first;
    final tot = a.values.fold(0.0, (x, y) => x + y);
    expect((a[Activity.meditate] ?? 0) / tot, inInclusiveRange(0.25, 0.50));
    // v1.0 world (M2, 2026-11): "Heaven and Earth Are My Home" (+33% Qi and Tempering) now needs all 19 grounds,
    // so an M1-range life no longer gets it at GC with the 10 grounds of maps 1-8: life 1 trains longer (seeds
    // 1 / 3 / 5: Train 29 / 43 / 15%, Battle 36 / 25 / 46%; before 15 / 40 / 12%, Battle 45 / 27 / 47%)
    expect((a[Activity.battle] ?? 0) / tot, inInclusiveRange(0.24, 0.55));
    // Spirit Stones keep mattering (user, 2026-10-22): a finished life spends most of its income (seeds 1-12:
    // 91-99%, with the spend-down before the rebirth), life 2 stopped right at its GC 9 still spends a good
    // part (72-95%; the bot checks in the morning after a GC 9 reached overnight, so a night of income isn't
    // counted as hoarded), and at the first rebirth there is gear below the Golden Core cap (+10) to put
    // stones into.
    for (var i = 0; i < bot.stoneLog.length; i++) {
      final l = bot.stoneLog[i];
      final inc = l.values.where((v) => v > 0).fold(0.0, (a, b) => a + b), out = l.values.where((v) => v < 0).fold(0.0, (a, b) => a + b);
      expect(-out / inc, greaterThan(i < bot.stonesAtRebirth.length ? 0.85 : 0.4), reason: 'life ${i + 1}');
    }
    expect(bot.stonesAtRebirth, hasLength(1));
    expect(bot.stonesAtRebirth.first[2], greaterThan(0));
  }, timeout: const Timeout(Duration(minutes: 10)));

  test('the recommended route to Void Breaking (12-Rebirth: GC 9 -> NS 5 -> NS 9, then SF and VB), no blockers', () {
    // v1.0 (M2): the typical player claims quest and achievement rewards (their Qi bonuses are in the EXT
    // budget) and faces Tribulations II-IV; 03-Economy "Resulting milestones": NS ~4.5, SF ~14.6, VB ~23.
    final bot = PlayBot(seed: seed, qiFloor: qiFloorDefault, maxLives: 4, rebirthAt: const [(4, 9), (5, 5), (5, 9)], claimRewards: true);
    bot.play(days: 70, done: () => bot.mile.containsKey('L4 VB 1'));
    report(bot);
    final m = bot.mile;
    expect(m.containsKey('L4 VB 1'), true, reason: bot.log.reversed.take(60).join('\n'));
    expect(bot.anomalies, isEmpty);
    for (final id in ['trib2', 'trib3', 'trib4']) {
      expect(bot.tribs.any((t) => t.id == id && t.won), true, reason: id);
    }
    // Integrated balance pass (2026-11-23, M2 world merged; seeds 1-10): NS 1 at 4.3-6.1 (mean 5.2), SF 1 at
    // 13.0-15.3 (mean 14.3), VB 1 at 19.0-27.2 (mean 21.9, median 21.2) against the workbook route's 4.5 / 14.6 /
    // 23.0. Before the pass (seeds 1-6): NS 6.3, SF 18.1, VB 25.1 on average, with map monsters that never
    // threatened past GC 9, a body that fell a stage behind and Tribulations II-III left waiting on it. NS 1
    // follows life 2's GC 9, which keeps the M1 milestones' lag; the spread of VB comes from the Void Pill's 45%
    // gate roll (a failed roll refills the whole SF 9 gate) and its boss materials. Bounds: a few days past the
    // slowest seed, and VB not before the fastest profile's route (12.5).
    expect(m['L2 NS 1']!, lessThan(7.0));
    expect(m['L4 SF 1']!, lessThan(17.5));
    expect(m['L4 VB 1']!, inInclusiveRange(12.5, 30));
    for (final e in bot.waits.entries) {
      expect(e.value, lessThan(48), reason: e.key);
    }
  }, timeout: const Timeout(Duration(minutes: 40)));

  test('Qi floor 100% (the 6:00 tip): arts never spend Qi, for comparison (reported)', () {
    // Not a pacing pass/fail: arts never cast, so kills are slower and boss materials come later, while
    // the Battle base regen refills the pool. Seeds 1-6 (2026-10-22): GC 9 at 4.3-7.5, about the same as or a
    // little later than the default floor 0% (seed 5: Silver Marrow late in the life).
    final bot = PlayBot(seed: seed, qiFloor: 1.0, maxLives: 1);
    bot.play(days: 8, done: () => bot.mile.containsKey('L1 GC 9'));
    report(bot);
    expect(bot.mile.containsKey('L1 GC 9'), true);
    expect(bot.anomalies, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 10)));
}
