// Full M1 playthrough (M1-PLAN §3.3 pacing bot, §8 S6 exit criterion "testers enjoy the first week
// (accelerated), no progression blockers"): a fresh save played by the typical-player bot
// (test/playthrough/bot.dart) through life 1 to Golden Core 9, a rebirth, and life 2 back to Golden
// Core 9, with ~12 effective hours a day, 3-6 check-ins and offline gaps on the analytic offline sim.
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
const targets = {'L1 GC 1': 1.1, 'L1 rebirth': 4.2, 'L2 GC 9': 7.0};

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
  p('--- Spirit Stones per life ---');
  for (var i = 0; i < bot.stoneLog.length; i++) {
    p('life ${i + 1}: kills ${bot.killLog[i]} · ${bot.stoneLog[i].map((k, v) => MapEntry(k, v.round()))}');
  }
  p('--- EXT reached (Qi rate / base rate, check-in average; budget FE 2.0, GC 2.9) ---');
  bot.extSeen.forEach((k, v) => p('$k: ×${(v[0] / v[1]).toStringAsFixed(2)}'));
  p('--- gate waits (simulated hours at check-ins) ---');
  bot.waits.forEach((k, v) => p('${v.toStringAsFixed(1).padLeft(6)} h  $k'));
  p('--- Tribulation I ---');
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
  test('typical player: life 1 to GC 9, rebirth, life 2 to GC 9, no blockers', () {
    // The typical player follows the 6:00 tutorial tip and sets the Qi floor to 100% (the next test plays
    // the default 0%), and buys the Jade-shop Auto-Breakthrough with the free first-clear Jade.
    final bot = PlayBot(seed: seed, qiFloor: 1.0);
    bot.play(days: 16, done: () => bot.mile.containsKey('L2 GC 9'));
    report(bot);
    final m = bot.mile;
    expect(m.containsKey('L2 GC 9'), true, reason: bot.log.reversed.take(40).join('\n'));
    expect(bot.anomalies, isEmpty);
    // pacing within ~1-2 days of the 03-Economy typical targets (seeds 1-6: GC 1 at 2.0-2.2, the first
    // rebirth at 4.2-6.2, life 2's GC 9 at 6.5-8.5)
    expect(m['L1 GC 1']!, lessThan(3.0));
    expect(m['L1 rebirth']!, inInclusiveRange(3.0, 7.0));
    expect(m['L2 GC 9']!, lessThan(10.0));
    // no gate waits on something that never comes (a wait past a day is a blocker)
    for (final e in bot.waits.entries) {
      expect(e.value, lessThan(24), reason: e.key);
    }
    // Tribulation I happened in both lives and was cleared
    expect(bot.tribs.where((t) => t.won).length, 2);
    // the split stays near the typical 40/30/30
    final a = bot.actTime.first;
    final tot = a.values.fold(0.0, (x, y) => x + y);
    expect((a[Activity.meditate] ?? 0) / tot, inInclusiveRange(0.25, 0.50));
    expect((a[Activity.battle] ?? 0) / tot, inInclusiveRange(0.20, 0.50));
  }, timeout: const Timeout(Duration(minutes: 10)));

  test('default Qi floor 0%: combat arts spend the pool every Battle step (known pacing risk, reported)', () {
    // Not a pass/fail on pacing: with the default floor the Grind & Grow loop's 1 h Meditate step mostly
    // refills what the arts spent, and Golden Core levels crawl (see the M1 hardening report).
    final bot = PlayBot(seed: seed, qiFloor: 0, maxLives: 1);
    bot.play(days: 8, done: () => bot.mile.containsKey('L1 GC 9'));
    report(bot);
    expect(bot.mile.containsKey('L1 GC 1'), true);
    expect(bot.anomalies, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 10)));
}
