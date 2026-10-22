// Karma and the Past-Life perk tree (content/12-Rebirth, 03-Economy "Karma (M2)", board F24) and the
// Memory Fragments (01-GDD "Story", board F65).
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'package:idle_cultivation/core/state/save_codec.dart';

const now = 1760000000000;

Sim at(int realm, int level, {int stage = 1, int layer = 5}) {
  final s = GameState()
    ..realm = realm
    ..level = level
    ..bodyStage = stage
    ..bodyLayer = layer
    ..bestLadder = ladderPos(realm, level);
  s.qiMax = s.qi = qiCap(realm, level);
  s.hpMax = s.hp = hpCap(stage.clamp(0, 9), layer);
  return Sim(s)..clock = () => now;
}

Sim withKarma(int k, [Map<String, int> perks = const {}]) {
  final sim = at(4, 4);
  sim.s.km.karma = k;
  sim.s.km.earned = k;
  sim.s.km.perks.addAll(perks);
  return sim;
}

void main() {
  test('perk table matches 12-Rebirth: 25 perks, branch totals Dao 84 · Body 61 · Fortune 77', () {
    expect(perks.length, 25);
    final sim = at(4, 1);
    expect(sim.branchTotal(PerkBranch.dao), 84);
    expect(sim.branchTotal(PerkBranch.body), 61);
    expect(sim.branchTotal(PerkBranch.fortune), 77);
    for (final p in perks) {
      if (p.needs != null) expect(perks.any((q) => q.id == p.needs && q.maxRank >= p.needsRank), true, reason: p.id);
    }
  });

  test('Karma per rebirth stacks by realm and body stage (03-Economy): GC peak + Silver Marrow = 5, NS + SM = 8', () {
    expect(qiKarmaFor(3), 0);
    expect([for (var r = 4; r <= 9; r++) qiKarmaFor(r)], [2, 5, 9, 14, 20, 27]);
    expect([for (var st = 0; st <= 6; st++) bodyKarmaFor(st)], [0, 1, 3, 6, 10, 15, 21]);
    final life1 = at(4, 9, stage: 2, layer: 2);
    expect(life1.rebirthKarma.qi + life1.rebirthKarma.body, 5);
    expect(life1.rebirth(), true);
    expect(life1.s.km.karma, 5);
    expect(life1.s.km.earned, 5);
    // Karma never resets: a second life adds on top
    life1.s
      ..realm = 4
      ..level = 9
      ..bodyStage = 2
      ..bestLadder = ladderPos(4, 9);
    expect(life1.rebirth(), true);
    expect(life1.s.km.karma, 10);
  });

  test('learn: costs per rank, prerequisites, max rank, not enough Karma', () {
    final sim = withKarma(6);
    expect(sim.learnPerk('disciplined_routine'), PerkBlock.locked, reason: "needs Merchant's Memory 1");
    expect(sim.learnPerk('merchants_memory'), isNull);
    expect(sim.s.km.karma, 5);
    expect(sim.learnPerk('disciplined_routine'), isNull);
    expect(sim.s.km.karma, 1);
    expect(sim.learnPerk('disciplined_routine'), PerkBlock.karma);
    expect(sim.s.km.spent, 5);
    final full = withKarma(100, {'map_memory': 1});
    expect(full.learnPerk('map_memory'), PerkBlock.maxed);
    expect(full.learnPerk('dungeon_sweeper'), isNull, reason: 'Map Memory owned');
  });

  test('respec: free once, then a Rebirth Token if owned, else 200 Jade; refunds every rank', () {
    final sim = withKarma(10);
    sim.learnPerk('merchants_memory');
    sim.learnPerk('merchants_memory');
    sim.learnPerk('steady_palm');
    expect(sim.s.km.karma, 6);
    expect(sim.respecPrice, 'free');
    expect(sim.respecPerks(), 4);
    expect(sim.s.km.karma, 10);
    expect(sim.s.km.perks, isEmpty);
    sim.learnPerk('lingering_qi');
    expect(sim.respecPrice, 'jade');
    sim.s.jade = 199;
    expect(sim.respecPerks(), isNull, reason: 'short of 200 Jade');
    sim.s.jade = 250;
    expect(sim.respecPerks(), 1);
    expect(sim.s.jade, 50);
    expect(sim.respecPerks(), isNull, reason: 'nothing to refund');
  });

  test('perk effects: Qi rate, Tempering, tap, chance, tribulation, mastery, combat, injuries, offline cap, slots, queue, Routine steps', () {
    final base = at(4, 4);
    base.s.qi = base.s.qiMax * 0.5;
    base.s.hp = base.hpMaxEff * 0.5;
    final q0 = base.qiRateNow, t0 = base.temperNow, atk0 = base.atk, def0 = base.def;
    final inj0 = base.injurySeconds, cap0 = base.offlineCapNow, slots0 = base.workerSlots, mx0 = base.masteryXpRate;
    final trib0 = base.tribStrikeDamage(tribulations['trib1']!, 0, defense: 1000);

    final sim = at(4, 4);
    sim.s.qi = sim.s.qiMax * 0.5;
    sim.s.hp = sim.hpMaxEff * 0.5;
    sim.s.km.perks.addAll({'lingering_qi': 5, 'still_waters': 3, 'iron_will': 5, 'steady_palm': 4, 'dao_heart': 3,
      'tribulation_scar': 2, 'muscle_memory': 5, 'battle_instinct': 3, 'quick_recovery': 2, 'long_meditation': 1,
      'extra_hands': 1, 'bigger_queue': 1, 'disciplined_routine': 2});
    sim.invalidateGear();
    expect(sim.qiRateNow / q0, closeTo(1.25 * 1.45, 1e-9), reason: 'Lingering Qi 5 × Still Waters 3 (pool below max)');
    expect(sim.temperNow / t0, closeTo(1.25 * 1.45, 1e-9), reason: 'Iron Will 5 × Still Waters 3 (HP below max)');
    sim.s.qi = sim.s.qiMax;
    expect(sim.qiRateNow / q0, closeTo(1.25, 1e-9), reason: 'Still Waters only while refilling');
    expect(sim.perkTapMult, 2.0, reason: 'Steady Palm 4: one tap = 2 s of rate');
    // Dao Heart: the next realm gate's roll (QS 9 -> Foundation Establishment)
    final gate0 = at(2, 9, stage: 0, layer: 9), gate = at(2, 9, stage: 0, layer: 9);
    gate.s.km.perks['dao_heart'] = 3;
    expect(gate.gateChanceWith()! - gate0.gateChanceWith()!, closeTo(0.15, 1e-9));
    expect(gate.gateChanceBreakdown().last.label, 'Dao Heart');
    expect(sim.tribStrikeDamage(tribulations['trib1']!, 0, defense: 1000) / trib0, closeTo(0.8, 1e-9));
    expect(sim.masteryXpRate / mx0, closeTo(1.25, 1e-9));
    expect(sim.atk / atk0, closeTo(1.15, 1e-9));
    expect(sim.def / def0, closeTo(1.15, 1e-9));
    expect(inj0 - sim.injurySeconds, 120, reason: 'Quick Recovery 2: 5 -> 3 min');
    expect(sim.offlineCapNow - cap0, 2 * 3600, reason: 'Long Meditation +2 h');
    expect(sim.workerSlots - slots0, 1, reason: 'Extra Hands');
    expect(sim.jobQueueMax, 5, reason: 'Bigger Queue');
    expect(sim.routineStepsMax, 5, reason: 'Disciplined Routine 2');
    final five = RoutineDef('Five', [
      for (var i = 0; i < 5; i++) RoutineStep(Activity.meditate.index, 'minutes', v: 10),
    ]);
    expect(base.saveRoutine(five), false, reason: 'three steps without the perk');
    expect(sim.saveRoutine(five), true);
  });

  test('Steady Palm: a tap gives 1.25 s of rate per rank', () {
    final a = at(4, 4), b = at(4, 4);
    b.s.km.perks['steady_palm'] = 1;
    a.s.qi = a.s.qi * .5;
    b.s.qi = b.s.qi * .5;
    expect(b.tap() / a.tap(), closeTo(1.25, 1e-9));
  });

  test("rebirth perks: Merchant's Memory share, Heaven's Favor, Prodigy / Foundation start, Reborn Body, Map Memory, Dungeon Sweeper", () {
    final sim = at(4, 9, stage: 2, layer: 9);
    sim.s.stones = 1000;
    sim.s.bossesCleared = ['map01', 'map02'];
    sim.s.unlockedGrounds = [...sim.s.unlockedGrounds, 'bamboo_hermitage'];
    sim.s.dungeonStars = {'d1': [3, 2, 0, 0, 0]};
    sim.s.km.perks.addAll({'merchants_memory': 2, 'heavens_favor': 1, 'reincarnated_prodigy': 1, 'reborn_body': 1,
      'map_memory': 1, 'dungeon_sweeper': 1});
    expect(sim.rebirthPreview.keptShare, closeTo(0.20, 1e-9), reason: 'F23: 20% with 2 ranks');
    final g = rebirthQiGainAt(4, 9);
    expect(sim.rebirth(), true);
    expect(sim.s.stones, closeTo(200, 1e-9));
    expect(sim.s.rebirthQiMult, closeTo(1 + g * 1.1, 1e-9));
    expect((sim.s.realm, sim.s.level), (2, 9), reason: 'Reincarnated Prodigy: Qi Sea 9');
    expect(sim.s.qi, sim.s.qiMax);
    expect((sim.s.bodyStage, sim.s.bodyLayer), (1, 1), reason: 'Reborn Body: Iron Bone 1');
    expect(sim.s.hp, closeTo(sim.hpMaxEff, 1e-6));
    expect(sim.s.bossesCleared, ['map01', 'map02']);
    expect(sim.s.unlockedGrounds, contains('bamboo_hermitage'));
    expect(sim.s.dungeonStars['d1'], [3, 2, 0, 0, 0]);

    final fe = at(4, 9);
    fe.s.km.perks.addAll({'reincarnated_prodigy': 1, 'born_at_foundation': 1});
    fe.rebirth();
    expect((fe.s.realm, fe.s.level), (3, 1), reason: 'Born at the Foundation replaces Prodigy');
    final plain = at(4, 9);
    plain.s.bossesCleared = ['map01'];
    plain.rebirth();
    expect((plain.s.realm, plain.s.level), (0, 1));
    expect(plain.s.bossesCleared, isEmpty, reason: 'without Map Memory the maps start over');
  });

  test('Bonded Weapon: the equipped weapon ignores its realm requirement (swords only)', () {
    final sim = at(1, 5);
    final sword = sim.addGear(jianByTier[2], Rarity.mortal)!;
    expect(sim.equipBlockReason(sword), isNotNull);
    sim.s.km.perks['bonded_weapon'] = 1;
    expect(sim.equipBlockReason(sword), isNull);
    final robe = sim.addGear(armorByTier[ItemKind.robe]![2], Rarity.mortal)!;
    expect(sim.equipBlockReason(robe), isNotNull, reason: 'armour keeps its requirement');
  });

  test('Memory Fragments: one per realm from QC, unlocked once, kept through rebirth; the journal badge', () {
    final sim = at(0, 9, stage: -1, layer: 1);
    expect(sim.memoriesRemembered, 0);
    expect(sim.newestMemory, 0);
    sim.s.realm = 4;
    sim.s.level = 1;
    sim.s.bestLadder = ladderPos(4, 1);
    expect(sim.memoriesRemembered, 4);
    expect(sim.newestMemory, 4);
    expect(sim.memoriesNew, 4);
    sim.markMemoriesSeen();
    expect(sim.memoriesNew, 0);
    sim.s.bodyStage = 1;
    expect(sim.rebirth(), true);
    expect(sim.s.realm, 0);
    expect(sim.memoriesRemembered, 4, reason: 'eternal: the deepest realm ever');
    expect(sim.memoriesNew, 0, reason: 'never unlocks twice');
    expect(memories.length, 9);
    expect(memories[3].title, 'The one at my left');
  });

  test('save round-trip keeps Karma, perks (in order), respecs and the tower; old saves load with defaults', () {
    final sim = withKarma(4, {'merchants_memory': 2, 'steady_palm': 1, 'lingering_qi': 2});
    sim.s.km.respecs = 1;
    sim.s.km.memSeen = 3;
    sim.s.tw
      ..week = 2900
      ..weekBest = 37
      ..checkpoint = 10
      ..bestEver = 41;
    sim.s.towerFloor = 37;
    final back = SaveCodec.decode(SaveCodec.encode(sim.s, savedAt: now));
    expect(back.km.karma, 4);
    expect(back.km.perks.keys.toList(), ['merchants_memory', 'steady_palm', 'lingering_qi']);
    expect((back.km.respecs, back.km.memSeen), (1, 3));
    expect((back.tw.week, back.tw.weekBest, back.tw.checkpoint, back.tw.bestEver, back.towerFloor), (2900, 37, 10, 41, 37));
    expect(SaveCodec.eternalKeys.containsAll(['km', 'tw']), true);
    expect(SaveCodec.eternalKeys.contains('twF'), false, reason: "12-Rebirth: this life's tower floor is left behind");
    final old = GameState.fromJson({'realm': 2, 'level': 3});
    expect((old.km.karma, old.km.perks.isEmpty, old.tw.week, old.towerFloor), (0, true, -1, 0));
  });
}
