// Saves from older builds (e.g. the 1.0.0 test releases, before M2) lack the keys added since. Every
// top-level key must therefore be optional: dropping any one of them still loads, and the game keeps
// running on the result (no null crash in the sim).

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

void main() {
  test('every top-level save key is optional (older saves load and play)', () {
    final sim = Sim(GameState());
    sim.advance(3600); // an hour in: gear, items, quests, some progress in the maps
    sim.addGear('iron_jian', Rarity.spirit);
    sim.equip(sim.s.bag.last.uid);
    final full = sim.s.toJson();
    final failures = <String>[];
    for (final key in full.keys) {
      final partial = Map<String, dynamic>.from(full)..remove(key);
      try {
        final s = GameState.fromJson(partial);
        Sim(s).advance(120);
      } catch (e) {
        failures.add('$key: $e');
      }
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });

  test('a save with only the oldest core keys loads and plays', () {
    final full = Sim(GameState()).s.toJson();
    const core = ['level', 'qi', 'qiMax', 'hp', 'hpMax', 'name', 'female', 'jade', 'stones'];
    final tiny = {for (final k in core) if (full.containsKey(k)) k: full[k]};
    final s = GameState.fromJson(tiny);
    Sim(s).advance(600);
    expect(s.level, greaterThanOrEqualTo(full['level'] as int));
  });

  test('quests saved before the login calendar (no lg* keys) load and claim Newcomer day 1', () {
    final sim = Sim(GameState());
    sim.advance(600);
    final full = sim.s.toJson();
    final q = Map<String, dynamic>.from(full['qst'] as Map)..removeWhere((k, _) => k.startsWith('lg'));
    final s = GameState.fromJson({...full, 'qst': q});
    final back = Sim(s);
    expect(back.loginNewcomer, isTrue);
    expect(back.loginClaimable, isTrue);
    expect(back.claimLogin().items['stones'], 1000);
    final again = GameState.fromJson(s.toJson());
    expect(again.qst.lgN, 1);
    expect(Sim(again).loginClaimable, isFalse);
  });
}
