// F30 Prioritise: the choice is saved (eternal, kept through Rebirth), older saves load with 'qi', and
// Auto-equip best uses it when no priority is given.
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'package:idle_cultivation/core/state/save_codec.dart';

void main() {
  test('the Prioritise choice round-trips through the save and is eternal', () {
    final s = GameState();
    expect(s.gearPriority, 'qi');
    Sim(s).setGearPriority('stones');
    expect(s.gearPriority, 'stones');
    Sim(s).setGearPriority('nonsense');
    expect(s.gearPriority, 'stones', reason: 'unknown ids are ignored');
    final back = SaveCodec.decode(SaveCodec.encode(s, savedAt: 1));
    expect(back.gearPriority, 'stones');
    expect(SaveCodec.eternalKeys.contains('gearPrio'), true, reason: 'a preference, kept through Rebirth');
  });

  test('saves from before the field load with Qi; a bad value falls back to Qi', () {
    final j = GameState().toJson()..remove('gearPrio');
    expect(GameState.fromJson(j).gearPriority, 'qi');
    expect(GameState.fromJson({...j, 'gearPrio': 'luck'}).gearPriority, 'qi');
    for (final p in gearPriorities) {
      expect(GameState.fromJson({...j, 'gearPrio': p}).gearPriority, p);
    }
  });

  test('Auto-equip best follows the saved priority', () {
    final s = GameState()
      ..realm = 4
      ..level = 4
      ..bodyStage = 1
      ..bodyLayer = 6;
    s.hpMax = s.hp = hpCap(1, 6);
    final sim = Sim(s)..clock = () => 1760000000000;
    // talismans and rings: the saved priority decides what goes on (the same as passing it explicitly)
    for (var k = 0; k < 6; k++) {
      sim.addGear(k.isEven ? 'talisman_t1' : 'ring_t1', Rarity.values[k % Rarity.values.length]);
    }
    expect(s.bag.where((i) => i.isGear).length, 6);
    for (final p in gearPriorities) {
      final a = GameState.fromJson(s.toJson())..gearPriority = p;
      final b = GameState.fromJson(s.toJson());
      Sim(a).autoEquipBest();
      Sim(b).autoEquipBest(p);
      expect(a.equipped, b.equipped, reason: 'priority $p');
    }
  });
}
