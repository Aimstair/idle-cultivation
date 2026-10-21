import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'package:idle_cultivation/core/state/save_codec.dart';

void main() {
  test('World and gear state round-trips through save v2 (per-map wins, bosses, affixes, enhancement, Pavilion)', () {
    final sim = Sim(GameState()
      ..realm = 4
      ..level = 2)
      ..clock = () => 1760000000000;
    final s = sim.s
      ..mapIdx = 5
      ..zone = 1
      ..farmMode = true
      ..healPillPct = 0.35;
    s.mapWins = {'map01': [20, 20, 20], 'map06': [20, 7, 0]};
    s.bossesCleared = ['map01', 'map02', 'map03', 'map04', 'map05'];
    s.firstClears = List.of(s.bossesCleared);
    s.bossTimers = {'map05': 123.5};
    s.dungeonStars = {'d1': [3, 2, 0, 0, 0]};
    final it = sim.addGear('thunder_crystal_jian', Rarity.heaven, ilvl: 3, src: 'Thunder Peak · Zone 2')!
      ..enh = 4
      ..fails = 1
      ..refSpent = 9
      ..locked = true;
    sim.equip(it.uid);
    sim.pavilionStock; // rolls the stock
    s.techLevels = {'flying_sword': 5};
    final back = SaveCodec.decode(SaveCodec.encode(s, savedAt: 42));
    expect(back.mapIdx, 5);
    expect(back.zoneWins, [20, 7, 0]);
    expect(back.winsOf('map01'), [20, 20, 20]);
    expect(back.bossesCleared, s.bossesCleared);
    expect(back.firstClears, s.firstClears);
    expect(back.bossTimers['map05'], 123.5);
    expect(back.farmMode, true);
    expect(back.healPillPct, 0.35);
    expect(back.dungeonStars['d1'], [3, 2, 0, 0, 0]);
    final b = back.bag.firstWhere((i) => i.uid == it.uid);
    expect(b.affixes, it.affixes);
    expect(b.affixes.length, 4, reason: 'Heaven 3 + the Jian slot');
    expect([b.enh, b.fails, b.refSpent, b.locked, b.ilvl, b.src], [4, 1, 9, true, 3, 'Thunder Peak · Zone 2']);
    expect(back.pavStock.length, s.pavStock.length);
    expect(back.pavPeriod, s.pavPeriod);
    expect(back.techLevels['flying_sword'], 5);
    final raw = jsonDecode(SaveCodec.encode(s, savedAt: 42)) as Map;
    expect((raw['eternal'] as Map).keys, containsAll(['bag', 'equipped', 'firstClears', 'knownArts']));
    expect((raw['life'] as Map).keys, containsAll(['mapWins', 'bosses', 'map', 'zone']));
  });

  test('An M0 (v1) save lands on map 1 with its wins, and defaults fill every new field', () {
    final s = SaveCodec.decode(File('test/fixtures/saves/v1_m0.json').readAsStringSync());
    final sim = Sim(s);
    expect(s.mapIdx, 0);
    expect(s.zone, 1);
    expect(s.zoneWins, [20, 6, 0]);
    expect(sim.curMap.id, 'map01');
    expect(s.healPillPct, 0.40);
    expect(s.bossesCleared, isEmpty);
    expect(sim.bagCapacity, 60, reason: 'QC: 50 + 10');
    expect(sim.mapUnlocked(1), false);
    sim.advance(5); // still runs
  });

  test('A v1 save whose boss was cleared keeps the clear and its first-clear claim', () {
    final j = jsonDecode(File('test/fixtures/saves/v1_m0.json').readAsStringSync()) as Map<String, dynamic>;
    j['bossCleared'] = true;
    j['bossRespawn'] = 99.0;
    final s = SaveCodec.decode(jsonEncode(j));
    expect(s.bossCleared, true);
    expect(s.bossRespawn, 99.0);
    expect(s.firstClears, ['map01']);
    expect(Sim(s).mapUnlocked(1), true);
  });
}
