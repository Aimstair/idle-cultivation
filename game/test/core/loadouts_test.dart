// Loadouts (content/05-Equipment "Loadouts", board F30; sim/loadouts.dart): 3 one-tap gear sets from FE 1.
// The worn set follows the gear live, a tap stores it and wears another; a first use copies the worn
// gear with the set's own Prioritise choice; overwrite / rename; pieces saved in a set are kept from
// salvage; Prepared Mind follows the activity; the state round-trips and is eternal.
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'package:idle_cultivation/core/state/save_codec.dart';

(GameState, Sim) _fe() {
  final s = GameState()
    ..realm = 3
    ..level = 1
    ..bodyStage = 1
    ..bodyLayer = 3;
  s.hpMax = s.hp = hpCap(1, 3);
  final sim = Sim(s)..clock = () => 1760000000000;
  return (s, sim);
}

void main() {
  test('locked before Foundation Establishment 1', () {
    final s = GameState();
    final sim = Sim(s);
    expect(sim.loadoutsUnlocked, false);
    expect(sim.switchLoadout(1), false);
    expect(s.lo.active, 0);
  });

  test('switching stores the worn set and wears the other; a first use copies the worn gear', () {
    final (s, sim) = _fe();
    expect(sim.loadoutsUnlocked, true);
    final a = sim.addGear('iron_jian', Rarity.spirit)!;
    final b = sim.addGear('iron_jian', Rarity.earth)!;
    sim.equip(a.uid);
    s.healPillPct = .30;

    // Battle, first use: a copy of what you wear, with the Damage priority
    expect(sim.switchLoadout(1), true);
    expect(s.lo.active, 1);
    expect(s.equipped['sword'], a.uid);
    expect(s.gearPriority, 'damage');
    expect(s.lo.sets[0].saved && s.lo.sets[1].saved, true);
    expect(s.lo.sets[0].prio, 'qi');

    // the worn set follows the gear live: equip b while Battle is worn
    sim.equip(b.uid);
    s.healPillPct = .55;
    expect(sim.switchLoadout(0), true);
    expect(s.equipped['sword'], a.uid, reason: 'Meditate kept its sword');
    expect(s.gearPriority, 'qi');
    expect(s.healPillPct, .30, reason: 'the pill pouch comes with the set');
    expect(sim.switchLoadout(1), true);
    expect(s.equipped['sword'], b.uid);
    expect(s.healPillPct, .55);
    expect(sim.switchLoadout(1), false, reason: 'already worn');
  });

  test('a piece that is gone leaves the slot as it is; set pieces are kept from salvage', () {
    final (s, sim) = _fe();
    final a = sim.addGear('iron_jian', Rarity.spirit)!;
    final b = sim.addGear('iron_jian', Rarity.earth)!;
    sim.equip(a.uid);
    sim.switchLoadout(1);
    sim.equip(b.uid);
    sim.switchLoadout(0); // Meditate wears a; Battle holds b
    expect(sim.inLoadout(b.uid), true);
    expect(sim.isKept(b.uid), true);
    expect(sim.salvage(b.uid), false, reason: 'saved in the Battle set');
    expect(sim.salvageCandidates.any((i) => i.uid == b.uid), false);
    // drop b from the bag behind the set's back: switching keeps the worn sword
    s.bag.removeWhere((i) => i.uid == b.uid);
    sim.switchLoadout(1);
    expect(s.equipped['sword'], a.uid);
  });

  test('overwrite and rename', () {
    final (s, sim) = _fe();
    final a = sim.addGear('iron_jian', Rarity.spirit)!;
    sim.equip(a.uid);
    expect(sim.overwriteLoadout(2), true);
    expect(s.lo.sets[2].saved, true);
    expect(s.lo.sets[2].gear['sword'], a.uid);
    sim.renameLoadout(2, '  Heaven Thunder Guard Set  ');
    expect(s.lo.sets[2].name, 'Heaven Thunder G', reason: 'trimmed to 16 letters');
    sim.renameLoadout(2, '   ');
    expect(s.lo.sets[2].name, isNull, reason: 'blank = the default name');
  });

  test('Prepared Mind: the set follows the activity (only sets already used)', () {
    final (s, sim) = _fe();
    final a = sim.addGear('iron_jian', Rarity.spirit)!;
    final b = sim.addGear('iron_jian', Rarity.earth)!;
    sim.equip(a.uid);
    sim.switchLoadout(1);
    sim.equip(b.uid);
    sim.switchLoadout(0);
    s.activity = Activity.battle;
    sim.step(.1);
    expect(s.lo.active, 0, reason: 'no perk, no swap');
    s.km.perks['prepared_mind'] = 1;
    sim.step(.1);
    expect(s.lo.active, 1);
    expect(s.equipped['sword'], b.uid);
    s.activity = Activity.train;
    sim.step(.1);
    expect(s.lo.active, 1, reason: 'the Train set (Tribulation) was never used: no swap');
    sim.assignLoadout('train', 0);
    sim.step(.1);
    expect(s.lo.active, 0);
    expect(s.equipped['sword'], a.uid);
  });

  test('round-trips, older saves load, and the sets are eternal', () {
    final (s, sim) = _fe();
    final a = sim.addGear('iron_jian', Rarity.spirit)!;
    sim.equip(a.uid);
    sim.switchLoadout(2);
    sim.renameLoadout(2, 'Thunder');
    sim.assignLoadout('battle', 2);
    final back = SaveCodec.decode(SaveCodec.encode(s, savedAt: 1));
    expect(back.lo.active, 2);
    expect(back.lo.sets[2].name, 'Thunder');
    expect(back.lo.sets[2].prio, 'body');
    expect(back.lo.sets[0].gear['sword'], a.uid);
    expect(back.lo.byActivity['battle'], 2);
    expect(SaveCodec.eternalKeys.contains('lo'), true);
    final old = GameState.fromJson(s.toJson()..remove('lo'));
    expect(old.lo.active, 0);
    expect(old.lo.sets.map((l) => l.prio), ['qi', 'damage', 'body']);
  });
}
