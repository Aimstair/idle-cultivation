// Offline fixtures shared by the parity and offline tests: realistic states built through the sim's
// own APIs (gear, grounds, a mining job), copied through JSON so two runs start identical. The bag is
// large (bagBuys) so gear drops are kept instead of salvaged: salvage values swing with rare rarities
// and would hide engine drift behind loot luck.
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

const fixtureNow = 1760000000000;

Sim simOf(GameState s) => Sim(s)..clock = () => fixtureNow;

/// A deep copy (what the isolate job does).
GameState copyState(GameState s) => GameState.fromJson(jsonRoundTrip(s.toJson()));

void _gear(Sim sim, int tier, Rarity r) {
  for (final id in [jianByTier[tier - 1], ...[for (final k in armorByTier.values) k[tier - 1]]]) {
    final it = sim.addGear(id, r);
    if (it != null) sim.equip(it.uid);
  }
}

/// Meditating at QC 3 with Auto-Breakthrough, a Mining job running.
GameState fixtureMeditate() {
  final s = GameState()
    ..realm = 1
    ..level = 3
    ..bodyStage = 0
    ..bodyLayer = 3
    ..activity = Activity.meditate;
  s.bagBuys = 300;
  s.qiMax = qiCap(1, 3) * 0.9;
  s.qi = s.qiMax * 0.3;
  s.hpMax = hpCap(0, 3);
  s.hp = s.hpMax * 0.5;
  final sim = simOf(s)..grantAutoBreakthrough();
  sim.startMining(0, 'copper_vein');
  s.injuries.add(Injury(InjuryType.qiDeviation, 200));
  return s;
}

/// Battling map 1 with the default routine (Battle -> Train at the retreat point -> Battle at full HP).
/// Copper Skin 2: with the x4 refill boost on base regen (2026-10-25) a Copper Skin 6 body never reaches
/// the retreat point in zone 3, so the body trails the zone to keep the retreat cycle in the fixture.
GameState fixtureBattle() {
  final s = GameState()
    ..realm = 1
    ..level = 6
    ..bodyStage = 0
    ..bodyLayer = 2
    ..activity = Activity.battle;
  s.bagBuys = 300;
  s.qiMax = s.qi = qiCap(1, 6);
  s.hpMax = hpCap(0, 2);
  s.hp = s.hpMax;
  final sim = simOf(s);
  _gear(sim, 1, Rarity.spirit);
  s.hp = sim.hpMaxEff;
  s.mapWins['map01'] = [20, 20, 0];
  s.zone = 2;
  s.farmMode = true;
  sim.startMining(0, 'copper_vein');
  return s;
}

/// FE 3 running Grind & Grow on map 3 (Battle until the retreat point, Train to full, Meditate 1 h).
GameState fixtureRoutine() {
  final s = GameState()
    ..realm = 3
    ..level = 3
    ..bodyStage = 1
    ..bodyLayer = 2
    ..activity = Activity.meditate;
  s.bagBuys = 300;
  s.qiMax = s.qi = qiCap(3, 3) * 1.2;
  s.hpMax = hpCap(1, 2);
  final sim = simOf(s);
  _gear(sim, 2, Rarity.earth);
  s.hp = sim.hpMaxEff;
  s.bossesCleared = ['map01', 'map02'];
  s.mapWins['map03'] = [20, 0, 0];
  s.mapIdx = 2;
  s.zone = 0;
  s.farmMode = true;
  s.bestLadder = ladderPos(3, 3);
  sim.startMining(0, 'copper_vein');
  sim.applyRoutinePreset('grind');
  sim.startRoutine();
  return s;
}
