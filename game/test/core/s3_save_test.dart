// Save v2 with the S3 fields: round-trip, the eternal/life split, and old saves still load.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'package:idle_cultivation/core/state/save_codec.dart';

void main() {
  test('workers, skills, routine, economy and buffs round-trip through save v2, split eternal/life', () {
    final sim = Sim(GameState()
      ..realm = 3
      ..level = 2
      ..bestLadder = ladderPos(3, 2))
      ..clock = () => 1760000000000;
    final s = sim.s;
    sim.startMining(0, 'copper_vein', rare: true);
    sim.queueJob(0, Job('mining', 'copper_vein', target: 5));
    sim.advance(3);
    s.skillLv['alchemy'] = 12;
    s.furnace = 1;
    s.pickaxe = 1;
    sim.applyRoutinePreset('grind');
    sim.startRoutine();
    s.removeAds = true;
    s.firstBuy['jade_60'] = true;
    s.grantedTx.add('GPA.1');
    s.rebirths = 2;
    s.rebirthQiMult = 2.78;
    s.buffs['qi_surge'] = 100;
    final raw = SaveCodec.encode(s, savedAt: 9);
    final back = SaveCodec.decode(raw);
    expect(back.workers.first.queue.length, 2);
    expect(back.workers.first.job!.rare, true);
    expect(back.workers.first.p, closeTo(s.workers.first.p, 1e-9));
    expect([back.skillLv['alchemy'], back.furnace, back.pickaxe, back.rebirths], [12, 1, 1, 2]);
    expect(back.rebirthQiMult, 2.78);
    expect(back.routine!.steps.length, 3);
    expect(back.routineOn, true);
    expect(back.removeAds, true);
    expect(back.firstBuy, {'jade_60': true});
    expect(back.grantedTx, ['GPA.1']);
    expect(back.buffs['qi_surge'], 100);
    expect(back.wrng.s, s.wrng.s);
    final doc = jsonDecode(raw) as Map;
    expect((doc['eternal'] as Map).keys, containsAll(['workers', 'skillLv', 'routine', 'rbQi', 'removeAds', 'grantedTx']));
    expect((doc['life'] as Map).keys, containsAll(['rtOn', 'buffs', 'lifeStart']));
  });

  test('the M0 (v1) fixture loads with S3 defaults', () {
    final s = SaveCodec.decode(File('test/fixtures/saves/v1_m0.json').readAsStringSync());
    final sim = Sim(s);
    expect(s.workers, isEmpty);
    expect(sim.workerSlots, 1);
    expect(s.rebirthQiMult, 1);
    expect(s.routine, isNull);
    expect(s.bestLadder, ladderPos(1, 5));
    expect(sim.skillLevel('mining'), 1);
    sim.advance(5);
  });
}
