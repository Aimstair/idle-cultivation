// v1.0 cultivation ascent (07-Roadmap M2): realms 6-8 (Nascent Soul -> Void Breaking) with their gate pills,
// rolls and Tribulations II-IV, body stages Jade Flesh and Golden Body, the M2 exercises and baths, the
// second cultivation-method slot and the M2 combat arts (content/01-Realms, 02-Body, 06-Techniques, 07-Alchemy).
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

Sim at(int realm, int level, {int stage = 2, int layer = 1, double qiShare = 1}) {
  final s = GameState()
    ..realm = realm
    ..level = level
    ..bodyStage = stage
    ..bodyLayer = layer
    ..activity = Activity.meditate;
  s.qiMax = qiCap(realm, 9) * 1.2;
  s.qi = qiShare * s.qiMax;
  s.hpMax = hpStartMax(stage.clamp(0, bodyStages.length - 1)) * 2;
  s.hp = s.hpMax;
  s.bestLadder = ladderPos(realm, level);
  return Sim(s);
}

void main() {
  test('the v1.0 ladder: MO ... VB, gate pills, rolls and tribulations per 00-Registry §2', () {
    expect([for (final r in realms) r.id], ['MO', 'QC', 'QS', 'FE', 'GC', 'NS', 'SF', 'VB']);
    expect([for (final r in realms) r.name].skip(5), ['Nascent Soul', 'Soul Formation', 'Void Breaking']);
    expect([for (final r in realms.skip(5)) r.gatePill], ['nascent_pill', 'soul_nurturing_pill', 'void_pill']);
    expect([for (final r in realms.skip(5)) r.gateChance], [0.55, 0.50, 0.45]);
    expect([for (final r in realms.skip(5)) r.tribulation], ['trib2', 'trib3', 'trib4']);
    expect([for (final r in realms.skip(5)) r.atkMult], [15.6, 39, 98]);
    expect(realms[6].gateItems, {'soul_lotus': 3});
    expect(realmCeiling, realms.length - 1);
    expect(realmBeyond.id, 'MA');
    for (final r in realms) {
      expect(r.base, Balance.realmBase[r.index]);
      if (r.gatePill != null) expect(alchemyRecipes[r.gatePill]?.kind, 'gate', reason: r.gatePill);
      if (r.tribulation != null) expect(tribulations[r.tribulation]!.intoRealm, r.index);
    }
    // the gate pills' Alchemy levels (07-Alchemy): 35 / 50 / 60
    expect([for (final id in ['nascent_pill', 'soul_nurturing_pill', 'void_pill']) alchemyRecipes[id]!.level], [35, 50, 60]);
  });

  test('NS 9 -> SF needs the Soul Nurturing Pill and Soul Lotus x3, both spent on success, kept on a failed roll', () {
    final sim = at(5, 9);
    expect(sim.qiStatus, BtStatus.needPill);
    sim.addItem('soul_nurturing_pill');
    expect(sim.qiStatus, BtStatus.needPill);
    expect(sim.gateItemsMissing, {'soul_lotus': 3});
    sim.addItem('soul_lotus', count: 3);
    expect(sim.qiStatus, BtStatus.ready);
    // a failed roll keeps both
    sim.s.rng = Rng(1);
    var r = sim.attemptQi();
    var guard = 0;
    while (r == 'failRoll' && guard++ < 30) {
      expect(sim.count('soul_nurturing_pill'), 1);
      expect(sim.count('soul_lotus'), 3);
      sim.s.qi = sim.s.qiMax;
      r = sim.attemptQi();
    }
    expect(r, 'tribulation');
    expect(sim.s.tribPending, 'trib3');
    expect(sim.count('soul_nurturing_pill'), 0);
    expect(sim.count('soul_lotus'), 0);
  });

  test('VB 9 is the v1.0 ceiling: sealed with "Mahayana opens in a coming update"', () {
    final sim = at(7, 9);
    expect(sim.qiStatus, BtStatus.nextMilestone);
    expect(sim.qiBlockedReason, 'Mahayana opens in a coming update');
    expect(sim.gateRealm?.id, 'MA');
    expect(sim.attemptQi(), 'blocked');
    // levels below the ceiling still break through, and Max Qi keeps growing at the ceiling
    final low = at(7, 8);
    expect(low.attemptQi(), 'level');
    final q0 = sim.s.qiMax;
    sim.advance(60);
    expect(sim.s.qiMax, greaterThan(q0));
  });

  test('Tribulation II: six strikes, the sixth x2; win enters Nascent Soul with its rewards', () {
    final d = tribulations['trib2']!;
    expect(d.strikes, 6);
    expect(d.lastStrikeMult, 2);
    final sim = at(4, 9, stage: 2, layer: 5)..s.tribPending = 'trib2';
    sim.s.hpMax = 3 * d.recHp;
    sim.s.hp = sim.s.hpMax;
    expect(sim.tribStrikeDamage(d, 5) / sim.tribStrikeDamage(d, 0), closeTo(2, 0.01)); // x2 power, DEF mitigates a hair less
    final jade0 = sim.s.jade;
    expect(sim.resolveTribulationNow(), true);
    expect(sim.s.realm, 5);
    expect(sim.s.level, 1);
    expect(sim.count(thunderEssence), 6);
    expect(sim.s.jade - jade0, 80);
    sim.step(combatTick); // the deepest-realm stat updates on the next tick
    expect(sim.petsUnlocked, true, reason: 'Pets open at NS 1');
  });

  test('Tribulation III: nine strikes; Paralysis from the 4th weakens Healing Pills by 20%', () {
    final d = tribulations['trib3']!;
    expect(d.strikes, 9);
    final sim = at(5, 9, stage: 3, layer: 2)..s.tribPending = 'trib3';
    sim.s.hpMax = 2 * d.recHp;
    sim.s.hp = sim.s.hpMax;
    sim.addItem(healingPill, count: 5);
    expect(sim.startTribulation(), true);
    while (sim.trib != null && sim.trib!.strike < 4) {
      sim.step(combatTick);
    }
    expect(sim.trib!.paralyzed, true);
    sim.s.hp = 0.2 * sim.hpMaxEff;
    final healed = sim.tribHeal();
    expect(healed, closeTo(healingPillRestore * sim.hpMaxEff * 0.8, 1e-3));
    while (sim.trib != null) {
      sim.step(combatTick);
    }
    expect(sim.events.where((e) => e.type == 'tribStrike' && e.d['paralysisNew'] == true).length, 1);
    // the estimate counts the weaker pills: fewer survive than without Paralysis
    final p = (at(5, 9, stage: 2, layer: 9)..s.tribPending = 'trib3');
    p.s.hpMax = d.recHp;
    p.s.hp = d.recHp;
    p.addItem(healingPill, count: 12);
    expect(p.tribulationPreview()!.survival, inInclusiveRange(0.3, 0.95), reason: 'at exactly what Heaven asks, a real risk');
    final few = (at(5, 9, stage: 2, layer: 9)..s.tribPending = 'trib3');
    few.s.hpMax = few.s.hp = d.recHp;
    few.addItem(healingPill, count: 3);
    expect(few.tribulationPreview()!.rating, TribRating.low, reason: 'nine strikes test healing: three pills are not enough');
  });

  test('Tribulation IV, the Heart Demon Trial: a mirror at 90% of your stats, 3 HP bars, no lightning, no pets', () {
    final d = tribulations['trib4']!;
    expect(d.mirror, true);
    expect(d.lightning, false);
    final sim = at(6, 9, stage: 3, layer: 5)..s.tribPending = 'trib4';
    sim.addItem(lightningWardPill);
    sim.addItem(healingPill, count: 6);
    sim.learnTechnique('flying_sword');
    final p = sim.tribulationPreview()!;
    expect(p.mirror, isNotNull);
    expect(p.strikeDamage, isEmpty);
    expect(p.mirror!.hp, closeTo(0.9 * sim.s.hp, 1e-6));
    expect(p.mirror!.atk, closeTo(0.9 * sim.atk, 1e-6));
    expect(sim.startTribulation(), true);
    expect(sim.count(lightningWardPill), 1, reason: 'no lightning: the Ward Pill is kept');
    final f = sim.trib!;
    expect(f.mirror!.def_, closeTo(0.9 * sim.def, 1e-6));
    var guard = 0;
    while (sim.trib != null && guard++ < 20000) {
      sim.step(combatTick);
    }
    expect(sim.events.any((e) => e.type == 'tribStrike'), false);
    expect(sim.events.any((e) => e.type == 'petAssist'), false);
    final won = sim.s.tribPending == null;
    if (won) {
      expect(sim.s.realm, 7);
      expect(sim.s.titles, contains('Heart Unshaken'));
      expect(sim.events.where((e) => e.type == 'tribPhase').length, 2, reason: 'two bar breaks before the last');
    } else {
      expect(sim.stacks(InjuryType.internalInjury), 1);
    }
  });

  test('Heart Demon estimate matches the real fight; the Ward Pill (mirror -25% HP) helps', () {
    final d = tribulations['trib4']!;
    Sim one(int seed, {bool ward = false, double hpShare = 1}) {
      final sim = at(6, 9, stage: 3, layer: 5)
        ..s.tribPending = 'trib4'
        ..s.rng = Rng(seed);
      sim.s.hp = hpShare * sim.hpMaxEff;
      sim.addItem(healingPill, count: 3);
      if (ward) sim.addItem(heartDemonWardPill);
      return sim;
    }

    for (final ward in [false, true]) {
      var wins = 0;
      const n = 60;
      final est = one(0, ward: ward).tribulationPreview()!.survival;
      for (var k = 0; k < n; k++) {
        if (one(500 + k, ward: ward).resolveTribulationNow()) wins++;
      }
      expect(wins / n, closeTo(est, 0.25), reason: 'ward $ward: estimate $est, sim ${wins / n}');
    }
    expect(one(0, ward: true).tribulationPreview()!.survival, greaterThanOrEqualTo(one(0).tribulationPreview()!.survival));
    expect(d.essence, 12);
  });

  test('body: Jade Flesh and Golden Body, their gates, bonuses and the Golden Body 9 ceiling', () {
    expect([for (final b in bodyStages) b.name], ['Copper Skin', 'Iron Bone', 'Silver Marrow', 'Jade Flesh', 'Golden Body']);
    final sm = at(5, 1, stage: 2, layer: 9);
    sm.s.hp = sm.hpMaxEff * 100;
    sm.s.hpMax = sm.s.hp;
    expect(sm.bodyGateMaterials, {'ice_jade': 10, 'qilin_blood': 1, 'wyrm_blood': 2});
    final jf = at(6, 1, stage: 3, layer: 9);
    jf.s.hpMax = hpCap(3, 9) * 2;
    jf.s.hp = jf.s.hpMax;
    expect(jf.bodyGateMaterials, {'starsilver': 30, 'roc_blood': 3, 'salamander_heart': 2});
    jf.addItem('starsilver', count: 30);
    jf.addItem('roc_blood', count: 3);
    jf.addItem('salamander_heart', count: 2);
    final atk0 = jf.atk;
    expect(jf.attemptBody(), 'stage');
    expect(jf.s.bodyStage, 4);
    expect(jf.atk / atk0, greaterThan(1.09), reason: 'Jade Flesh done: +10% Physical ATK');
    final gb = at(7, 1, stage: 4, layer: 9);
    gb.s.hp = gb.s.hpMax = hpCap(4, 9) * 2;
    expect(gb.bodyStatus, BtStatus.nextMilestone);
    expect(gb.bodyBlockedReason, bodyBeyondCeilingText);
    expect(gb.attemptBody(), 'blocked');
    expect(bodyStageTier(4), 5);
    expect(bloodTiers['roc_blood'], 5);
  });

  test('exercises: Shadow Footwork (Iron Bone), Golden Bell Cover (Jade Flesh), Lightning Tempering (Golden Body)', () {
    final sim = at(5, 1, stage: 2);
    expect(sim.exerciseUnlocked('shadow_footwork'), true);
    expect(sim.exerciseUnlocked('golden_bell_cover'), false);
    expect(sim.setExercise('lightning_tempering'), false);
    final spd0 = sim.spd, dodge0 = sim.dodge;
    sim.s.mastery['shadow_footwork'] = 20;
    expect(sim.spd - spd0, closeTo(10, 1.5), reason: '+0.5 SPD per level');
    expect(sim.dodge - dodge0, closeTo(0.04, 1e-9), reason: '+0.2% Dodge per level');
    sim.s.mastery['golden_bell_cover'] = 99;
    expect(sim.damageTakenMult, closeTo(0.70, 1e-9), reason: 'damage reduction capped at 30%');
    final gb = at(7, 1, stage: 4)..s.tribPending = 'trib2';
    gb.s.mastery['lightning_tempering'] = 10;
    expect(gb.masteryLightningResist, closeTo(0.10, 1e-9));
    expect(gb.tribulationPreview(id: 'trib2')!.resistParts['Lightning Tempering'], closeTo(0.10, 1e-9));
    expect(baths['snow_lotus_bath']!.temperMult, 4);
    expect(baths['blood_ginseng_bath']!.masteryMult, 2);
    expect(gb.bathUnlocked('blood_ginseng_bath'), true);
  });

  test('second method slot at VB 1: 50% of its Qi bonus, never the same method twice', () {
    final sim = at(6, 9);
    sim.learnMethod('nine_suns');
    sim.learnMethod('golden_roc_wing');
    sim.equipMethod('golden_roc_wing');
    expect(sim.equipMethod2('nine_suns'), false, reason: 'opens at VB 1');
    final vb = at(7, 1);
    vb.learnMethod('nine_suns');
    vb.learnMethod('golden_roc_wing');
    vb.equipMethod('golden_roc_wing');
    final q1 = vb.qiRateNow;
    expect(vb.equipMethod2('golden_roc_wing'), false);
    expect(vb.equipMethod2('nine_suns'), true);
    expect(vb.qiRateNow / q1, closeTo(1 + 0.5 * 0.35, 1e-9));
    final save = GameState.fromJson(vb.s.toJson());
    expect(save.method2, 'nine_suns');
  });

  test('combat arts of v1.0 are in the game with costs per 06-Techniques; slot 3 opens at SF 1', () {
    for (final id in ['thousand_blades', 'thorn_storm', 'tidal_wave', 'star_sea_torrent', 'fire_crow_strike', 'lava_eruption', 'demon_flame',
      'earth_wall', 'void_collapse']) {
      expect(arts.containsKey(id), true, reason: id);
    }
    expect(arts['void_collapse']!.qiCost, 0.08);
    expect(arts.length, 19);
    expect(at(5, 9).openArtSlots, 2);
    expect(at(6, 1).openArtSlots, 3);
    expect(cultivationMethods.length, 11);
  });
}
