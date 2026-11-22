// Cultivation Grounds for M1 (content/15-Cultivation-Grounds; boards F14, F70).
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

void main() {
  test('the table: Humble Hut, Village Courtyard and the grounds of maps 1-8 (15-Cultivation-Grounds)', () {
    expect(grounds.where((g) => g.map <= 8).length, 10);
    final rows = {for (final g in grounds) g.name: (g.kind, g.mult, g.minRealm, g.minLevel, g.map)};
    expect(rows['Humble Hut'], ('meditate', 1.00, 0, 1, 0));
    expect(rows['Village Courtyard'], ('train', 1.00, 1, 1, 0));
    expect(rows['Bamboo Grove Hermitage'], ('meditate', 1.10, 0, 5, 1));
    expect(rows['Pass Fort Drill Yard'], ('train', 1.10, 1, 7, 2));
    expect(rows['Moonlit Lake Pavilion'], ('meditate', 1.20, 3, 1, 3));
    expect(rows['Ember Hot Springs'], ('train', 1.25, 3, 4, 4));
    expect(rows['Ruined Meditation Hall'], ('meditate', 1.30, 3, 8, 5));
    expect(rows['Thunderstruck Summit'], ('train', 1.35, 4, 2, 6));
    expect(rows['Venom-Steeped Pools'], ('train', 1.45, 4, 5, 7));
    expect(rows['Glacial Cave of Stillness'], ('meditate', 1.50, 4, 8, 8));
    expect(groundById('glacial_cave_of_stillness').element, Elem.water);
    expect(groundById('ember_hot_springs').focus, 'waterfall_endurance');
    expect(groundForMap(6)!.id, 'thunderstruck_summit');
    expect(grounds.where((g) => g.map <= 8).every((g) => g.upkeep == 0), true, reason: 'upkeep starts at SF');
  });

  test('unlock by boss + min realm; lock reasons for F14', () {
    final sim = Sim(GameState()
      ..realm = 4
      ..level = 4);
    expect(sim.groundUsable('glacial_cave_of_stillness'), false);
    expect(sim.groundLockReason('glacial_cave_of_stillness'), 'Defeat Frost Qilin in Frozen Abyss');
    sim.s.unlockedGrounds.add('glacial_cave_of_stillness');
    expect(sim.groundLockReason('glacial_cave_of_stillness'), 'Requires GC 8');
    expect(sim.selectGround('glacial_cave_of_stillness'), false);
    sim.s.level = 8;
    expect(sim.groundUsable('glacial_cave_of_stillness'), true);
    expect(sim.selectGround('glacial_cave_of_stillness'), true);
    expect(sim.groundMult('meditate'), 1.50);
  });

  test('element match: a Water method at a Water site gives x1.10 more (F14: x1.50 -> x1.65)', () {
    final s = GameState()
      ..realm = 4
      ..level = 8
      ..unlockedGrounds = ['humble_hut', 'village_courtyard', 'glacial_cave_of_stillness', 'ruined_meditation_hall'];
    final sim = Sim(s);
    final g = groundById('glacial_cave_of_stillness');
    expect(sim.groundEffMult(g), 1.50);
    expect(sim.learnMethod('azure_cloud'), true);
    expect(sim.equipMethod('azure_cloud'), true);
    expect(sim.groundElementMatch(g), true);
    expect(sim.groundEffMult(g), closeTo(1.65, 1e-9));
    expect(sim.methodQiMult, closeTo(1.20, 1e-9), reason: 'Azure Cloud Sutra +20% Qi');
    expect(sim.bestGround('meditate').id, 'glacial_cave_of_stillness');
    expect(sim.equipMethod('nine_suns'), false, reason: 'not learned');
  });

  test('a boss first clear unlocks its ground, picks it when better, and emits groundUnlocked (F70)', () {
    final sim = Sim(GameState()..level = 6);
    final before = sim.qiRateNow;
    expect(sim.qiRateAt('bamboo_hermitage'), closeTo(before * 1.10, 1e-9), reason: 'F70 compare: 12.0/s -> 13.2/s');
    expect(sim.unlockGroundForMap(1), true);
    expect(sim.s.meditateGround, 'bamboo_hermitage');
    expect(sim.qiRateNow, closeTo(before * 1.10, 1e-9));
    final ev = sim.events.lastWhere((e) => e.type == 'groundUnlocked');
    expect(ev.d, {'id': 'bamboo_hermitage', 'usable': true, 'from': 'humble_hut'});
    expect(sim.unlockGroundForMap(1), false, reason: 'once');
  });

  test('an unlocked ground below its minimum realm (after a rebirth) falls back to the best usable one', () {
    final s = GameState()
      ..realm = 1
      ..level = 1
      ..unlockedGrounds = ['humble_hut', 'village_courtyard', 'pass_fort_drill_yard']
      ..trainGround = 'pass_fort_drill_yard';
    final sim = Sim(s);
    expect(sim.activeGround('train').id, 'village_courtyard');
    expect(sim.groundMult('train'), 1.0);
    s.level = 7;
    expect(sim.activeGround('train').id, 'pass_fort_drill_yard');
    expect(sim.groundMult('train'), 1.10);
  });
}
