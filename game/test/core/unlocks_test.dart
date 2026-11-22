// The unlock schedule as data (content/00-Registry §1 -> content/unlocks.dart) and its events.
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

void main() {
  test('every Registry §1 row ("MO 1", "QC 5", ...) has its unlocks in the table, and nothing else', () {
    final md = File('../content/00-Registry.md').readAsLinesSync();
    final start = md.indexWhere((l) => l.startsWith('## 1. Unlock Schedule'));
    final points = <String>{};
    for (final l in md.skip(start + 3)) {
      if (!l.startsWith('|')) break;
      points.add(l.split('|')[1].trim());
    }
    expect(points, {for (final u in unlocks) u.at});
  });

  test('crossing QC 1 announces Body Cultivation (card) and Train once', () {
    final sim = Sim(GameState()..level = 9);
    sim.s.qiMax = sim.s.qi = qiCap(0, 9);
    sim.attemptQi();
    final ev = sim.events.lastWhere((e) => e.type == 'unlocked');
    expect(ev.d['ids'], ['body', 'train']);
    expect(ev.d['card'], 'body');
    expect(sim.isUnlocked('train'), true);
    expect(sim.isUnlocked('alchemy'), false);
    expect(sim.nextUnlock?.id, 'alchemy');
  });

  test('FE 1: Routines is the card; Daily Quests and Loadouts (live in v1.0) join it; M2 rows not built (Woodcutting) stay hidden', () {
    final sim = Sim(GameState()
      ..realm = 2
      ..level = 9);
    sim.s.qiMax = sim.s.qi = qiCap(2, 9);
    sim.addItem('foundation_pill');
    sim.s.insight = 10;
    expect(sim.attemptQi(), 'realm');
    final ev = sim.events.lastWhere((e) => e.type == 'unlocked');
    expect(ev.d['card'], 'routines');
    expect(ev.d['ids'], ['routines', 'loadouts', 'forging', 'worker_slot_2', 'dungeon_1', 'daily_quests', 'art_slot_2']);
    expect(sim.isUnlocked('woodcutting'), false);
    expect(sim.isUnlocked('loadouts'), true);
    expect(sim.s.unlocksSeen, containsAll(['routines', 'dungeon_1']));
  });
}
