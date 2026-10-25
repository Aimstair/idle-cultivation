// Offline return (02-Systems §10, M1-PLAN §2.5, board F61): the isolate job, caps, the summary data.
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'offline_fixtures.dart';

void main() {
  test('runOfflineJob is pure: same result in an isolate, the input is not touched', () async {
    final base = fixtureRoutine();
    final input = {'state': base.toJson(), 'seconds': 2 * 3600.0, 'nowMs': fixtureNow};
    final before = input['state'].toString();
    final direct = runOfflineJob(jsonRoundTrip(input));
    final iso = await Isolate.run(() => runOfflineJob(input));
    expect(input['state'].toString(), before);
    expect(iso['summary'], direct['summary']);
    expect(iso['state'].toString(), direct['state'].toString());
    final sum = OfflineSummary.fromJson(Map<String, dynamic>.from(iso['summary'] as Map));
    expect(sum.seconds, 2 * 3600);
    expect(sum.routineName, 'Grind & Grow');
    final back = GameState.fromJson(Map<String, dynamic>.from(iso['state'] as Map));
    expect(back.qiMax, greaterThanOrEqualTo(base.qiMax));
  });

  test('cap: 8 h, 12 h with the Immortal Cave; the cap line says what was unused', () {
    final a = simOf(fixtureMeditate());
    final s1 = a.simulateOffline(5 * 3600);
    expect(s1.capped, false);
    expect(s1.capSeconds, 8 * 3600);
    expect(s1.unusedSeconds, 3 * 3600);
    final b = simOf(fixtureMeditate()..immortalCave = true);
    final s2 = b.simulateOffline(30 * 3600);
    expect(s2.capped, true);
    expect(s2.seconds, 12 * 3600);
    expect(s2.awaySeconds, 30 * 3600);
  });

  test('F61 data: time bands per activity and place, Max Qi/HP grown, spoils, life-skill output, injuries healed', () {
    final sim = simOf(fixtureRoutine());
    sim.s.injuries.add(Injury(InjuryType.qiDeviation, 600));
    // a body that trails the zone (Max HP below the zone's reference), so Battle steps end at the retreat
    // point rather than at the 1 h Battle-step limit (field monsters hit for ~the reference Tempering rate);
    // layer 3, not 5, since the x4 refill boost on base regen (2026-10-25) makes layer 5 outlast the step
    sim.s.bodyStage = 0;
    sim.s.bodyLayer = 3;
    sim.s.hpMax = 500;
    sim.s.hp = sim.hpMaxEff;
    final sum = sim.simulateOffline(6 * 3600);
    final acts = {for (final b in sum.bands) b.activity};
    expect(acts, {Activity.battle, Activity.train, Activity.meditate});
    final battle = sum.bands.firstWhere((b) => b.activity == Activity.battle);
    expect(battle.label, 'Moonlit Lake · Zone 1');
    expect(battle.retreats, greaterThan(0));
    expect(sum.bands.fold<double>(0, (t, b) => t + b.seconds), closeTo(6 * 3600, 1));
    expect(sum.battleMap, 'map03');
    expect(sum.kills, greaterThan(0));
    expect(sum.qiMaxGained, greaterThan(0));
    expect(sum.stonesGained, greaterThan(0));
    expect(sum.lifeSkills['mining']!['copper_ore'], greaterThan(2000));
    expect(sum.healed.single['type'], 'qiDeviation');
    expect(sum.healed.single['ago'], closeTo(6 * 3600 - 600, 1e-6));
    expect(sum.gear, isNotEmpty);
    expect(sum.injuriesHealed, greaterThanOrEqualTo(1));
    final again = OfflineSummary.fromJson(sum.toJson());
    expect(again.bands.length, sum.bands.length);
    expect(again.lifeSkills, sum.lifeSkills);
  });

  test('Auto-Breakthrough takes levels per segment while away; without it nothing is bought', () {
    final owned = simOf(fixtureMeditate());
    final sum = owned.simulateOffline(3600);
    expect(owned.s.level, 9);
    expect(sum.levelsGained, greaterThan(0));
    final not = simOf(fixtureMeditate()..autoBtOwned = false);
    final lv = not.s.level;
    not.simulateOffline(3600);
    expect(not.s.level, lv);
  });

  test('analytic Meditate is much faster than the replay and lands on the same Max Qi', () {
    final a = simOf(fixtureMeditate()), b = simOf(fixtureMeditate());
    final sw = Stopwatch()..start();
    a.simulateOffline(8 * 3600);
    final ta = sw.elapsedMicroseconds;
    sw.reset();
    b.simulateOffline(8 * 3600, fine: true);
    final tb = sw.elapsedMicroseconds;
    expect(a.s.qiMax, closeTo(b.s.qiMax, b.s.qiMax * 1e-4)); // the replay steps in 100 ms quanta
    expect(ta * 5, lessThan(tb));
    expect(qiRate(1, 1), greaterThan(0));
  });
}
