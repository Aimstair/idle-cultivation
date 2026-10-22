// The Trial Tower (content/04-Dungeons "Trial Tower (endless) · GC 1"; board F19; 00-Registry: GC 1,
// region 3). Endless floors, each one fight of 1-3 monsters on the shared fight step; every 10th floor a
// reused map boss. Monster power: floor 1 = the first Golden Core zone (Thunder Peak zone 1), ×1.08 per
// floor. You climb with your current pools; every 10th floor restores 30% HP and Qi; a loss gives an
// Internal Injury. Weekly reset (Monday) to the checkpoint, with the weekly chest by highest floor.
part of '../data.dart';

/// Unlocks at Golden Core 1 (00-Registry §1).
const towerRealm = 4, towerLevel = 1;
/// Floor 1 ≈ GC 1 map zone 1 (Thunder Peak · Storm Steps), then ×1.08 per floor.
const towerBasePower = 37.0, towerFloorMult = 1.08;
/// Every 10th floor: a boss, and 30% of HP and Qi restored once it is cleared.
const towerBossEvery = 10, towerRestore = 0.30;
/// The tower sits in region 3 (Thunder Spine Mountains): its floors reuse that region's monsters and bosses
/// (assumption: the rotation order; 04-Dungeons only says "the element and archetype mix rotates by floor").
const towerPool = <String>[
  'thunder_goat', 'static_wisp', 'hawk_fledglings', 'storm_mantis', 'iron_thunderbird', 'bronze_sentinel',
  'swamp_leeches', 'bog_lizard', 'spore_shaman', 'mud_golem', 'venom_frog', 'marsh_troll',
  'frost_wolf', 'ice_golem', 'snow_wraith', 'icicle_bats', 'glacier_bear', 'frost_witch',
];
const towerBosses = <String>['thunder_hawk', 'thousand_year_toad', 'frost_qilin'];
/// A climb resolves at most this many floors per tap (a safety cap; climbing stops at the first loss).
const towerClimbMax = 200;

/// First clear of each 10th floor: 30 Jade + Refining Stone ×5; every 50th floor (first time): Dao
/// Pattern Stone ×3 (the title and aura piece come with Cosmetics).
const towerTenthJade = 30, towerTenthRefining = 5, towerFiftiethDao = 3;

class TowerChest {
  final int floor, jade, fragments;
  final bool egg;
  const TowerChest(this.floor, this.jade, {this.fragments = 0, this.egg = false});
}

/// Weekly chest tiers (decided 2026-10-20, board F19), claimed on the weekly reset.
const towerChests = <TowerChest>[
  TowerChest(10, 20),
  TowerChest(25, 40),
  TowerChest(50, 60, fragments: 5),
  TowerChest(75, 100),
  TowerChest(100, 150, egg: true),
  TowerChest(150, 200),
];

/// The floor a weekly reset returns to: the last multiple of 10 below your best floor, minus 20.
int towerCheckpointFor(int best) => math.max(0, (best ~/ 10) * 10 - 20);

/// The monsters of floor [f] (1-based): a boss on every 10th floor, else 1-3 of one kind from the pool.
List<String> towerFoes(int f) {
  if (f % towerBossEvery == 0) return [towerBosses[(f ~/ towerBossEvery - 1) % towerBosses.length]];
  final id = towerPool[(f - 1) % towerPool.length];
  return List.filled(1 + (f - 1) % 3, id);
}

/// Monster HP and damage factor of floor [f] (×1.08 per floor).
double towerScale(int f) => math.pow(towerFloorMult, f - 1).toDouble();
