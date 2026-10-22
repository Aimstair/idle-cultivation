// Full M1 playthrough (M1-PLAN §3.3 pacing bot, §8 S6 exit criterion "testers enjoy the first week
// (accelerated), no progression blockers"): a fresh save played by the typical-player bot
// (test/playthrough/bot.dart) with the default combat settings (Qi floor 0%, arts on Auto) through life 1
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
  test('typical player, default Qi floor 0%: life 1 to GC 9, rebirth, life 2 to GC 9, no blockers', () {
    // The main pacing test (user, 2026-10-22): combat arts stay on Auto and spend Qi down to the default
    // floor 0%; the art Qi costs (06-Techniques, 0.015-0.05% of Max Qi per cast) are tuned so this player
    // still meets the 03-Economy typical targets. The player buys the Jade-shop Auto-Breakthrough with the
    // free first-clear Jade.
    final bot = PlayBot(seed: seed, qiFloor: 0);
    bot.play(days: 16, done: () => bot.mile.containsKey('L2 GC 9'));
    report(bot);
    final m = bot.mile;
    expect(bot.s.qiFloor, 0);
    expect(m.containsKey('L2 GC 9'), true, reason: bot.log.reversed.take(40).join('\n'));
    expect(bot.anomalies, isEmpty);
    // pacing within ~1 day of the 03-Economy typical targets (GC ~day 1-2, first rebirth ~4-5, life 2's
    // GC 9 ~7). Seeds 1-6 (2026-10-22): GC 1 at 1.3-2.3, the rebirth at 4.2-5.0, life 2's GC 9 at 6.5-8.5,
    // except when the body enters Silver Marrow late in a life (seeds 4-5: the Train step refills ~670K-HP
    // layers and Meditate drops to ~25%, the rebirth slips to ~7.2 or life 2's GC 9 to ~9.5).
    expect(m['L1 GC 1']!, lessThan(3.0));
    expect(m['L1 rebirth']!, inInclusiveRange(3.0, 6.0));
    expect(m['L2 GC 9']!, lessThan(9.0));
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
    // Spirit Stones keep mattering (user, 2026-10-22): a finished life spends most of its income (seeds 1-6:
    // 93-99%, with the spend-down before the rebirth), life 2 stopped right at its GC 9 still spends a good
    // part (44-93%), and at the first rebirth there is gear below the Golden Core cap (+10) to put stones into.
    for (var i = 0; i < bot.stoneLog.length; i++) {
      final l = bot.stoneLog[i];
      final inc = l.values.where((v) => v > 0).fold(0.0, (a, b) => a + b), out = l.values.where((v) => v < 0).fold(0.0, (a, b) => a + b);
      expect(-out / inc, greaterThan(i < bot.stonesAtRebirth.length ? 0.85 : 0.4), reason: 'life ${i + 1}');
    }
    expect(bot.stonesAtRebirth, hasLength(1));
    expect(bot.stonesAtRebirth.first[2], greaterThan(0));
  }, timeout: const Timeout(Duration(minutes: 10)));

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
