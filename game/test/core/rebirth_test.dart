// Rebirth (content/12-Rebirth, 03-Economy "Rebirth", board F23).
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'package:idle_cultivation/core/state/save_codec.dart';

const now = 1760000000000;

Sim gc(int level, {int stage = 2, int layer = 9}) {
  final s = GameState()
    ..realm = 4
    ..level = level
    ..bodyStage = stage
    ..bodyLayer = layer
    ..bestLadder = ladderPos(4, level);
  s.qiMax = s.qi = qiCap(4, level);
  s.hpMax = s.hp = hpCap(stage, layer);
  return Sim(s)..clock = () => now;
}

void main() {
  test('gains stack by realm/stage (03-Economy table): GC 1 +0.28, GC 5 +0.39, GC 9 +0.50, NS 1 +1.06, SF 1 +2.61', () {
    String g(double x) => x.toStringAsFixed(2);
    expect(g(rebirthQiGainAt(4, 1)), '0.28');
    expect(g(rebirthQiGainAt(4, 5)), '0.39');
    expect(g(rebirthQiGainAt(4, 9)), '0.50');
    expect(g(rebirthQiGainAt(5, 1)), '1.06');
    expect(g(rebirthQiGainAt(5, 9)), '1.50');
    expect(g(rebirthQiGainAt(6, 1)), '2.61');
    expect(rebirthQiGainAt(3, 9), 0, reason: 'FE gives nothing');
    // body runs one stage behind: Iron Bone = Golden Core's row, Silver Marrow = Nascent Soul's
    expect(g(rebirthBodyGainAt(1, 1)), '0.28');
    expect(g(rebirthBodyGainAt(2, 9)), '1.50');
    expect(rebirthBodyGainAt(0, 9), 0);
    expect(rebirthBodyGainAt(-1, 1), 0);
  });

  test('preview (F23): gains, labels, advice, next life, tease, kept stones; blocked below GC', () {
    final fe = Sim(GameState()
      ..realm = 3
      ..level = 9);
    expect(fe.rebirthPreview.available, false);
    expect(fe.rebirthBlocked, 'Reach Golden Core');
    final sim = gc(9);
    sim.s.stones = 1000;
    sim.s.lifeStartMs = now - 4 * 86400000;
    final p = sim.rebirthPreview;
    expect(p.available, true);
    expect(p.life, 1);
    expect(p.lifeDays, closeTo(4, 1e-9));
    expect(p.qiNow, 1);
    expect(p.qiNew, closeTo(1.5, 1e-9));
    expect(p.qiFrom, 'Golden Core peak');
    expect(p.bodyNew, closeTo(2.5, 1e-9));
    expect(p.bodyFrom, 'Silver Marrow peak');
    expect(p.advice, 'great', reason: 'gain 50% and the next level is sealed in v1.0');
    expect(p.nextLifeDays, closeTo(4 / 1.5, 1e-9));
    expect(p.backTo, 'Golden Core 9');
    expect(p.teaseRealm, 'Nascent Soul');
    expect(p.teaseGain.toStringAsFixed(2), '1.06');
    expect(p.keptShare, 0.10);
    expect(p.stonesKept, 100);
    expect(p.stonesLost, 900);
    expect(gc(1).rebirthPreview.advice, 'good');
    final second = gc(1)..s.rebirthQiMult = 3;
    expect(second.rebirthPreview.advice, 'tooEarly', reason: '+0.28 is under 15% of ×3');
  });

  test('reset keeps the soul (gear, Jade, skills, workers, Routine, mastery, purchases) and leaves the life behind', () {
    final sim = gc(9);
    final s = sim.s;
    s.jade = 777;
    s.stones = 5000;
    s.kills = 1234;
    sim.addGear('thunder_crystal_jian', Rarity.earth);
    sim.equip(s.bag.last.uid);
    s.skillLv['alchemy'] = 30;
    s.mastery['stone_lifting'] = 40;
    s.removeAds = true;
    s.immortalCave = true;
    s.pity['leg:thunder_hawks_talon'] = 120;
    sim.startMining(0, 'copper_vein');
    sim.applyRoutinePreset('grind');
    s.bossesCleared = ['map01', 'map02'];
    s.unlockedGrounds.add('bamboo_hermitage');
    s.injuries.add(Injury(InjuryType.qiDeviation, 200));
    s.tribPending = null;
    s.insight = 3;
    final hpMaxEff0 = sim.hpMaxEff;
    expect(sim.rebirth(), true);
    // kept
    expect(s.jade, 777);
    expect(s.bag.any((i) => i.defId == 'thunder_crystal_jian'), true);
    expect(s.equipped['sword'], isNotNull);
    expect(sim.gearWearable(s.bag.firstWhere((i) => i.defId == 'thunder_crystal_jian')), false, reason: 'realm requirements still apply');
    expect(s.skillLv['alchemy'], 30);
    expect(s.mastery['stone_lifting'], 40);
    expect(s.removeAds && s.immortalCave, true);
    expect(s.workers[0].job!.id, 'copper_vein');
    expect(s.routine!.name, 'Grind & Grow');
    expect(s.pity['leg:thunder_hawks_talon'], 120);
    expect(s.kills, 1234);
    expect(s.bestLadder, ladderPos(4, 9));
    // left behind
    expect([s.realm, s.level, s.bodyStage, s.insight], [0, 1, -1, 0]);
    expect(s.qi, s.qiMax, reason: 'new lives start with full starting pools');
    expect(s.qiMax, qiStartMax(0));
    expect(s.hp, sim.hpMaxEff);
    expect(sim.hpMaxEff, lessThan(hpMaxEff0));
    expect(s.stones, 500);
    expect(s.bossesCleared, isEmpty);
    expect(s.unlockedGrounds.contains('bamboo_hermitage'), false);
    expect(s.injuries, isEmpty);
    expect(s.activity, Activity.meditate);
    expect(s.routineOn, false);
    // multipliers
    expect(s.rebirths, 1);
    expect(s.rebirthQiMult, closeTo(1.5, 1e-9));
    expect(s.rebirthBodyMult, closeTo(2.5, 1e-9));
    expect(s.lifeStartMs, now);
    expect(sim.events.any((e) => e.type == 'rebirth'), true);
    expect(sim.rebirthPreview.life, 2);
  });

  test('multipliers speed both tracks and stack additively over lives', () {
    final a = Sim(GameState()..activity = Activity.meditate);
    final b = Sim(GameState()
      ..activity = Activity.meditate
      ..rebirthQiMult = 2.78
      ..rebirthBodyMult = 1.5);
    expect(b.qiRateNow / a.qiRateNow, closeTo(2.78, 1e-9));
    expect(b.temperNow / a.temperNow, closeTo(1.5, 1e-9));
    final sim = gc(9);
    sim.s.rebirthQiMult = 1.5;
    sim.rebirth();
    expect(sim.s.rebirthQiMult, closeTo(2.0, 1e-9), reason: 'lives add together');
  });

  test('the save codec split matches 12-Rebirth "Your soul keeps" / "Left behind"', () {
    // Your soul keeps (12-Rebirth Reset/Keep table and F23), plus purchases and lifetime stats
    const keeps = [
      'bag', 'equipped', 'knownArts', 'techLv', 'compre', 'methods', 'method', // gear, techniques, comprehension
      'skillLv', 'skillXp', 'workers', 'furnace', 'pickaxe', 'mastery', 'masteryXp', // life skills, worker slots, mastery
      'jade', 'titles', 'routine', 'autoRoutine', 'retreat', 'resume', 'qiFloor', // Jade, titles, Routines, retreat points
      'rbQi', 'rbBody', 'rebirths', 'removeAds', 'cave', 'monthlyUntil', 'starter', 'firstBuy', 'grantedTx', 'autoBtOwned',
      'pity', 'kills', 'playSeconds', 'best', 'firstClears', 'tribCleared',
    ];
    const leftBehind = [
      'realm', 'level', 'qi', 'qiMax', 'insight', 'bodyStage', 'bodyLayer', 'hp', 'hpMax', 'stones', 'injuries',
      'mapWins', 'bosses', 'bossTimers', 'grounds', 'dunStars', 'bath', 'bathLeft', 'buffs', 'tribPending', 'rtOn', 'activity',
    ];
    for (final k in keeps) {
      expect(SaveCodec.eternalKeys.contains(k), true, reason: '$k is kept through Rebirth');
    }
    for (final k in leftBehind) {
      expect(SaveCodec.eternalKeys.contains(k), false, reason: '$k is left behind');
    }
    final json = GameState().toJson();
    for (final k in [...keeps, ...leftBehind]) {
      expect(json.containsKey(k), true, reason: '$k is a saved key');
    }
  });
}
