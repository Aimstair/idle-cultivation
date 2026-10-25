// Pacing bot (M1-PLAN §3.3): a headless cultivator with no taps, breaking through as soon as the
// pool covers the cost, checked against test/fixtures/pacing_targets.json, which
// tools/balancing/export_dart.py writes from Balancing.xlsx with the tune.py model.
//
// Scope for S1: the targets are first-life MEDITATION hours (Qi) and TRAIN hours (body). The full
// 40/30/30 typical day needs battle drain and the analytic offline sim (S2/S3), so the bot runs the
// Meditate track and the Train track on their own. The sim does not model every EXT source yet
// (Talisman, achievements; grounds need bosses), so the bot applies the workbook's EXT budget per
// realm / body stage through Sim.extraQiMult / extraTemperMult. Failed rolls and the tribulation are
// the workbook's x1.25 gate overhead, not part of these hours: the bot makes rolls certain with
// Insight and enters Tribulation I with a full, sturdy body (tested on its own in tribulation_test).
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

final targets = jsonDecode(File('test/fixtures/pacing_targets.json').readAsStringSync()) as Map<String, dynamic>;
double tol() => (targets['tolerance'] as num).toDouble();

void expectNear(double got, double want, String what) {
  // ignore: avoid_print
  print('$what: ${got.toStringAsFixed(3)} h (target ${want.toStringAsFixed(3)} h, ${((got / want - 1) * 100).toStringAsFixed(1)}%)');
  expect(got, inInclusiveRange(want * (1 - tol()), want * (1 + tol())), reason: what);
}

void main() {
  test('Qi: typical cultivator, no taps, meditation only -> QC, QS, FE, GC 1, GC 9 within ±10%', () {
    final ext = (targets['extBudget'] as Map).map((k, v) => MapEntry(k as String, (v as num).toDouble()));
    final reach = (targets['qiReachHours'] as Map).map((k, v) => MapEntry(k as String, (v as num).toDouble()));
    final levels = (targets['qiReachLevelHours'] as Map).map((k, v) => MapEntry(k as String, (v as num).toDouble()));
    final sim = Sim(GameState());
    final s = sim.s;
    sim.setActivity(Activity.meditate);
    final at = <String, double>{};
    var t = 0.0;
    while (!(s.realm == 4 && s.level == 9) && t < 24 * 3600) {
      sim.extraQiMult = ext[realms[s.realm].id]!;
      sim.step(combatTick);
      t += combatTick;
      if (s.level == 9 && s.realm == 3 && sim.qiStatus == BtStatus.needPill) sim.addItem('golden_core_pill');
      if (sim.qiStatus != BtStatus.ready) continue;
      if (sim.gateChance != null) s.insight = 20; // failed rolls belong to the x1.25 gate overhead
      if (sim.attemptQi() == 'tribulation') {
        s.hpMax = s.hp = 1e7 * Balance.unit; // the Train share keeps the body ready; the fight itself is tested elsewhere
        expect(sim.resolveTribulationNow(), true);
      }
      at.putIfAbsent('${realms[s.realm].id} ${s.level}', () => t / 3600);
    }
    for (final r in ['QC', 'QS', 'FE', 'GC']) {
      expectNear(at['$r 1']!, reach[r]!, 'reach $r');
    }
    expectNear(at['GC 9']!, levels['GC 9']!, 'reach GC 9');
    expectNear(at['FE 5']!, levels['FE 5']!, 'reach FE 5');
  });

  test('Body: training only -> Copper Skin and Iron Bone done within ±10% of the workbook', () {
    final extBody = (targets['extBody'] as Map).map((k, v) => MapEntry(k as String, (v as num).toDouble()));
    final done = (targets['bodyDoneTrainHours'] as Map).map((k, v) => MapEntry(k as String, (v as num).toDouble()));
    final s = GameState()
      ..realm = 1
      ..bodyStage = 0
      ..bodyLayer = 1
      ..activity = Activity.train;
    s.hpMax = s.hp = hpStartMax(0);
    final sim = Sim(s);
    final at = <String, double>{};
    var t = 0.0;
    while (s.bodyStage < 2 && t < 12 * 3600) {
      sim.extraTemperMult = extBody[bodyStages[s.bodyStage].name]!;
      sim.step(combatTick);
      t += combatTick;
      if (sim.bodyStatus == BtStatus.needPill) {
        sim.bodyGateMissing.forEach((k, v) => sim.addItem(k, count: v));
      }
      if (sim.bodyStatus != BtStatus.ready) continue;
      final stage0 = s.bodyStage;
      sim.attemptBody();
      if (s.bodyStage != stage0) at[bodyStages[stage0].name] = t / 3600;
    }
    expectNear(at['Copper Skin']!, done['Copper Skin']!, 'Copper Skin done');
    expectNear(at['Iron Bone']!, done['Iron Bone']!, 'Iron Bone done');
  });
}
