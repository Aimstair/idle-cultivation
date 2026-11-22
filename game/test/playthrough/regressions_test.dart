// Regression tests for the blockers the full playthrough bot found (test/playthrough/bot.dart,
// full_playthrough_test.dart). Fast: these run in the normal suite.
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

import '../core/world_helpers.dart';

void main() {
  test('field monsters: at the intended realm a Battle step lasts longer than the Train step that refills it', () {
    // Before: each hit took 1.5% of the reference Max HP, a Battle step lasted ~1 min (10 fights) and a
    // Grind & Grow day was ~2% battle, which starved stones, map materials and boss respawns.
    // Since the x4 refill boost (2026-10-25) Train refills the band 4x faster. Base regen in Battle is x4
    // too, but every enemy charges that extra regen back (content/maps.dart regenCompPerSecond; user:
    // battles stay as challenging as before the boost), so Battle steps are what they were before the
    // boost (1.8 min on map 1 to ~80 min on map 8) and the old "about as long" (0.7-4x the unboosted Train
    // step) is now 4.6-11.5x the boosted one (measured per zone, maps 1-8: map 1 6.2 / 5.7 / 8.5, map 8
    // 7.0 / 5.2 / 5.0; without the compensation it was 6.6-44x). The check keeps Battle from shrinking back
    // to a starved step, catches a zone where fights stop costing HP at all, and one where the boosted
    // regen makes Battle steps balloon again.
    for (var i = 0; i < 8; i++) { // maps 9-17: scale-free, checked at GC 9 (test/core/calibrate_m2_test.dart)
      for (var z = 0; z < 3; z++) {
        final g = maps[i].zones[z].power;
        final sim = Sim(refState(g))..s.mapIdx = i;
        final e = sim.combatEstimate(i, z, fights: 24);
        final train = (sim.s.resumePct - sim.s.retreatPct) * sim.hpMaxEff / (refillBoost * sim.temperNow); // boosted refill
        final ratio = e.retreatSeconds / train;
        expect(e.winRate, 1.0, reason: '${maps[i].name} z${z + 1}: zone fights stay winnable');
        expect(ratio, inInclusiveRange(3.0, 20.0), reason: '${maps[i].name} z${z + 1}: battle/train = ${ratio.toStringAsFixed(2)}');
      }
    }
  });

  test('bosses and dungeons keep their 1.5%-of-Max-HP hits (Power Check calibration unchanged)', () {
    for (final m in maps.take(8)) { // M2 maps: hits shrink with the body ladder (fieldHitScale2), same Battle/Train ratio
      final id = m.zones[0].roster.first;
      final f = monsterStats(monsters[id]!, m.zones[0].power, field: true);
      final plain = monsterStats(monsters[id]!, m.zones[0].power);
      // same ATK (so DEF mitigates field monsters as before), hits scaled after mitigation
      expect(f.atk, plain.atk);
      expect(f.hitScale, inInclusiveRange(0.01, 0.6), reason: m.name);
      expect(plain.hitScale, 1);
      expect(monsterStats(monsters[m.boss]!, m.bossPower).hitScale, 1);
    }
  });

  test('a Routine Battle step in a zone the cultivator over-powers ends after 1 h, so the loop keeps cultivating', () {
    // Before: base regen covered the damage, the step "until HP < 30%" never ended and the Routine never
    // reached Train or Meditate again (no Qi or HP growth, online or offline).
    final s = refState(powerIndex(3, 5)) // FE 5
      ..bestLadder = ladderPos(3, 5)
      ..activity = Activity.meditate;
    s.mapWins['map01'] = [20, 20, 20];
    s.bossesCleared = ['map01'];
    final sim = Sim(s)..clock = () => 1760000000000;
    sim.travel(0, zone: 0, farm: true);
    sim.applyRoutinePreset('grind');
    sim.startRoutine();
    final qi0 = s.qiMax;
    final sum = sim.simulateOffline(6 * 3600);
    expect(sum.activityTime[Activity.meditate] ?? 0, greaterThan(1.5 * 3600), reason: '${sum.activityTime}');
    expect(sum.activityTime[Activity.battle] ?? 0, inInclusiveRange(1.5 * 3600, 3.6 * 3600));
    expect(s.qiMax, greaterThan(qi0));
    expect(s.routineOn, true);
  });

  test('the Battle-step limit replays the same online (100 ms) and offline (analytic)', () {
    GameState make() {
      final s = refState(powerIndex(3, 5))
        ..bestLadder = ladderPos(3, 5)
        ..activity = Activity.meditate;
      s.mapWins['map01'] = [20, 20, 20];
      s.bossesCleared = ['map01'];
      return s;
    }

    Sim start() {
      final sim = Sim(make())..clock = () => 1760000000000;
      sim.travel(0, zone: 0, farm: true);
      sim.applyRoutinePreset('grind');
      sim.startRoutine();
      return sim;
    }

    final a = start().simulateOffline(3 * 3600);
    final b = start().simulateOffline(3 * 3600, fine: true);
    for (final act in Activity.values) {
      expect(a.activityTime[act] ?? 0, closeTo(b.activityTime[act] ?? 0, 0.03 * 3 * 3600), reason: act.name);
    }
  });

  test('before QC 1 a retreat rests on Meditate (Train is locked), then the default routine resumes Battle', () {
    GameState mortal() {
      final s = GameState()
        ..realm = 0
        ..level = 6
        ..activity = Activity.battle;
      s.hp = 0.2 * s.hpMax; // below the 30% retreat point
      return s;
    }

    final sim = Sim(mortal())..clock = () => 1760000000000;
    expect(sim.bodyUnlocked, false);
    sim.travel(0, zone: 0);
    var t = 0.0;
    while (sim.s.activity == Activity.battle && t < 60) {
      sim.step(combatTick);
      t += combatTick;
    }
    expect(sim.s.activity, Activity.meditate, reason: 'Train opens at QC 1 (Body Cultivation)');
    expect(sim.events.lastWhere((e) => e.type == 'retreat').d['to'], 'meditate');
    var trained = false;
    while (sim.s.activity != Activity.battle && t < 3 * 3600) {
      sim.step(1.0);
      t += 1;
      trained |= sim.s.activity == Activity.train;
    }
    expect(trained, false);
    expect(sim.s.activity, Activity.battle, reason: 'back to Battle at the resume point (base regen while resting)');
    expect(sim.s.hp, greaterThanOrEqualTo(sim.s.resumePct * sim.hpMaxEff - 1e-6));
    // the same while away: never Train, Battle resumes
    final off = Sim(mortal())..clock = () => 1760000000000;
    off.travel(0, zone: 0);
    final sum = off.simulateOffline(4 * 3600);
    expect(sum.activityTime[Activity.train] ?? 0, 0);
    expect(sum.activityTime[Activity.battle] ?? 0, greaterThan(600));
    expect(sum.retreats, greaterThan(0));
  });

  test('every M1 recipe input and body-gate material has a source, and gate inputs open before their gate', () {
    // boss drops of the M2 world maps 9-17 (00-Registry §3): the realm their map opens at. Spirit Fields herbs from
    // GC 1 (Farming; Soul Lotus and Blood Ginseng also drop on maps 10 and 13).
    const fieldsHerbs = {'soul_lotus': 4, 'blood_ginseng': 4, 'star_orchid': 4};
    /// The earliest realm (index) at which [id] can be obtained, or null if nothing yields it in M1.
    int? earliest(String id) {
      int? best;
      void at(int r) => best = best == null ? r : (r < best! ? r : best);
      for (final m in maps) {
        if (m.bossSig.containsKey(id) || m.materials.containsKey(id) || m.rareMaterials.containsKey(id)) at(m.minRealm);
      }
      for (final n in miningNodes) {
        if (!n.m2 && (n.ore == id || n.rareItem == id)) at(0); // Mining opens at MO 1; levels come from XP
      }
      if (fieldsHerbs.containsKey(id)) at(fieldsHerbs[id]!);
      if (d1.ores.contains(id) || id == 'spirit_crystal' || id == 'refining_stone' || dungeonExclusive.containsKey(id)) {
        at(d1.unlockRealm);
      }
      final r = alchemyRecipes[id];
      if (worldDrops.contains(id)) at(_worldRealm[id]!); // M2 world maps 9-17 (merged from the world branch)
      if (r != null) {
        var worst = 0;
        for (final k in r.inputs.keys) {
          final e = earliest(k);
          if (e == null) return best;
          if (e > worst) worst = e;
        }
        at(worst);
      }
      return best;
    }

    for (final r in alchemyRecipes.values) {
      for (final k in r.inputs.keys) {
        expect(earliest(k), isNotNull, reason: '${r.id}: $k has no M1 source');
      }
    }
    // gate pills: obtainable in the realm before the gate (07-Alchemy "All ingredients are obtainable before the gate")
    for (final realm in realms.where((x) => x.gatePill != null)) {
      final e = earliest(realm.gatePill!);
      expect(e, isNotNull, reason: realm.gatePill);
      expect(e!, lessThan(realm.index), reason: '${realm.gatePill} for ${realm.name}');
    }
    // body gates (the materials of the stage you leave, board F05): every one has a source by the M1 ceiling
    for (final st in bodyStages.take(bodyStages.length - 1)) {
      st.materials.forEach((k, v) => expect(earliest(k), isNotNull, reason: '${st.name} gate: $k'));
    }
  });

  test('Auto-Breakthrough leaves body layers alone while a tribulation is pending (Postpone & refill ends)', () {
    // Before: Train-to-full kept buying Iron Bone layers with the HP it refilled, so the player faced
    // Tribulation I near 0 HP (or the refill plan never reached "full").
    final s = GameState()
      ..realm = 3
      ..level = 9
      ..bodyStage = 1
      ..bodyLayer = 4
      ..tribPending = 'trib1'
      ..activity = Activity.meditate;
    s.hpMax = 3 * hpCap(1, 4);
    s.hp = 0.2 * s.hpMax;
    s.qiMax = s.qi = qiCap(3, 9);
    final sim = Sim(s)..grantAutoBreakthrough();
    sim.postponeTribulation();
    var t = 0.0;
    while (s.refillPlan != 0 && t < 24 * 3600) {
      sim.step(1.0);
      t += 1;
    }
    expect(s.refillPlan, 0, reason: 'the refill plan finished');
    expect(s.bodyLayer, 4, reason: 'no layer bought while the tribulation waits');
    expect(s.hp, greaterThanOrEqualTo(sim.hpMaxEff - 1e-6));
    // offline too
    final s2 = GameState.fromJson(s.toJson())..hp = 0.2 * s.hpMax;
    final off = Sim(s2)..grantAutoBreakthrough();
    off.postponeTribulation();
    off.simulateOffline(6 * 3600);
    expect(s2.bodyLayer, 4);
    // once it is cleared, layers resume
    s.tribPending = null;
    sim.step(0.1);
    expect(s.bodyLayer, greaterThan(4));
  });
}

/// Boss drops of the M2 world maps 9-17 and the realm (index) their map opens at (00-Registry §3).
const _worldRealm = {'wyrm_blood': 5, 'yin_soul_jade': 5, 'kraken_ink': 5, 'roc_feather': 6, 'roc_blood': 6, 'salamander_heart': 6,
  'sovereign_blood': 6, 'void_core': 7, 'leviathan_blood': 7, 'demon_seal': 7};
final worldDrops = _worldRealm.keys.toSet();
