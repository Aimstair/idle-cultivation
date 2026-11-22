// The v1.0 world (M2): the typical-player bot (test/playthrough/bot.dart) past Golden Core into the maps of
// Nascent Soul, Soul Formation and Void Breaking, with the Tomb (D2) and Beast Valley (D3) in its dungeon
// rotation. It needs the realms NS-VB, which come with the M2 progression work: until this build models
// them the test is skipped. Tagged `playthrough`.
@Tags(['playthrough'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';

import 'bot.dart';

const seed = int.fromEnvironment('SEED', defaultValue: 3);

void main() {
  test('typical player reaches the M2 maps: the Nascent Soul maps cleared, the Tomb run, no blockers', () {
    // two rebirths on the M1 route (GC 9), then a life that pushes on through Nascent Soul
    final bot = PlayBot(seed: seed, maxLives: 3);
    bot.play(days: 30, done: () => bot.s.bossesCleared.contains('map11'));
    // ignore: avoid_print
    print([for (final d in bot.daily) d].join('\n'));
    expect(bot.anomalies, isEmpty);
    for (final id in ['map09', 'map10', 'map11']) {
      expect(bot.s.bossesCleared, contains(id), reason: bot.log.reversed.take(40).join('\n'));
    }
    expect(bot.s.dungeonStars['d2']?.any((x) => x > 0), true, reason: 'the bot runs the Tomb from Golden Core');
    // 03-Economy (typical, recommended route): NS peak by day ~10.5; the M2 maps must not stall the climb
    for (final e in bot.waits.entries) {
      expect(e.value, lessThan(24), reason: e.key);
    }
  }, skip: realms.length >= 8 ? false : 'needs the realms NS-VB in this build (M2 progression work)', timeout: const Timeout(Duration(minutes: 10)));
}
