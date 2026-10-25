// Big numbers (2026-10-25): Qi, Tempering and HP in game units (x Balance.unit = 100), the Meridian
// Opening ramp (5 at MO 1 -> 100 at MO 9), the save migration v2 -> v3 and the 2-4% art costs.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'package:idle_cultivation/core/state/save_codec.dart';

/// A v2 document (old units) with a valid checksum, as an older build wrote it.
String v2Doc(Map<String, dynamic> eternal, Map<String, dynamic> life) {
  final sha = sha256.convert(utf8.encode(jsonEncode({'eternal': eternal, 'life': life}))).toString();
  return jsonEncode({'v': 2, 'meta': {'savedAt': 42, 'deviceId': 'phone', 'sha': sha}, 'eternal': eternal, 'life': life});
}

/// Splits a state into the v2 eternal / life maps.
(Map<String, dynamic>, Map<String, dynamic>) split(GameState s) {
  final e = <String, dynamic>{}, l = <String, dynamic>{};
  jsonDecode(jsonEncode(s.toJson())).forEach((k, v) {
    if (const {'v', 'lastSaveMs'}.contains(k)) return;
    (SaveCodec.eternalKeys.contains(k) ? e : l)[k] = v;
  });
  return (e, l);
}

void main() {
  test('one knob: Balance.unit = 100 on Qi, Tempering and HP; speed and crit are not amounts', () {
    expect(Balance.unit, 100);
    expect(qiRate(1, 1), 100, reason: 'QC 1: REALM_RATE 1 x the unit');
    expect(mortalBodyHp, 100 * 100);
    expect(playerBaseAtk, 10 * 100);
    expect(baseDef, 2 * 100);
    expect(temperRate(0, 1), 100);
    expect(playerBaseSpd, 100, reason: 'SPD is not scaled');
  });

  test('Meridian Opening ramp: u = 5 at MO 1, x1.45 per level, 100 at MO 9 and in every later realm', () {
    expect(qiUnit(0, 1), closeTo(5, 1e-9));
    expect(qiUnit(0, 9), closeTo(100, 1e-9));
    expect(qiUnit(1, 1), 100);
    expect(qiUnit(4, 7), 100);
    for (var l = 1; l < 9; l++) {
      expect(qiUnit(0, l + 1) / qiUnit(0, l), closeTo(math.pow(20, 1 / 8), 1e-9));
    }
    // taps: one second of the rate
    double tapAt(int realm, int level) {
      final s = GameState()
        ..realm = realm
        ..level = level;
      if (realm > 0) s.bodyStage = 0;
      return Sim(s).tap();
    }

    expect(tapAt(0, 1), closeTo(3, 1e-9), reason: 'the first tap is +3');
    expect(tapAt(0, 9), closeTo(0.6 * math.pow(1.1, 8) * 100, 1e-6), reason: 'MO 9 taps +129');
    expect(tapAt(0, 9), closeTo(128.6, 0.1));
    expect(tapAt(1, 1), closeTo(100, 1e-9), reason: 'QC 1 taps +100');
  });

  test('the pool widens x1.45 at each MO breakthrough; MO 9 -> QC 1 keeps it; per-level times are unchanged', () {
    final targets = jsonDecode(File('test/fixtures/pacing_targets.json').readAsStringSync()) as Map<String, dynamic>;
    final levels = (targets['qiReachLevelHours'] as Map).map((k, v) => MapEntry(k as String, (v as num).toDouble()));
    final ext = (targets['extBudget'] as Map)['MO'] as num;
    final sim = Sim(GameState())..extraQiMult = ext.toDouble();
    final s = sim.s;
    expect(s.qiMax, closeTo(qiStartMax(0), 1e-9));
    expect(qiStartMax(0), closeTo(0.76 * 15 * 5 / 1.15, 1e-9), reason: 'MO 1 in its own unit (5)');
    var t = 0.0;
    final at = <String, double>{};
    while (s.realm == 0 || s.level < 2) {
      sim.step(combatTick);
      t += combatTick;
      if (sim.qiStatus != BtStatus.ready) continue;
      final l0 = s.level, r0 = s.realm, qiMax0 = s.qiMax, left = s.qi - sim.qiCost;
      sim.attemptQi();
      final f = qiUnit(s.realm, s.level) / qiUnit(r0, l0);
      expect(s.qiMax, closeTo(math.max(qiMax0 * f, s.realm > r0 ? qiStartMax(s.realm) : 0), 1e-6), reason: 'Max x u(new)/u(old)');
      if (s.realm == r0) expect(s.qi, closeTo(left * f, 1e-6), reason: 'what is left moves into the new unit');
      at['${realms[s.realm].id} ${s.level}'] = t / 3600;
    }
    // the pre-ramp model in workbook units (x1, no ramp, refill boost x4) from the same start: every level takes as long
    var qi = 0.0, mx = 0.76 * 15 / 1.15, tt = 0.0;
    final want = <String, double>{};
    for (var l = 1; l <= 9; l++) {
      final rate = 0.6 * math.pow(1.1, l - 1) * ext;
      final cost = l < 9 ? 0.8 * 0.76 * 15 * math.pow(1.15, l - 1) : 1.6 * 0.76 * 15 * math.pow(1.15, 7);
      tt += math.max(0, math.min(mx, cost) - qi) / (refillBoost * rate) + math.max(0, cost - mx) / (0.25 * rate); // boosted refill
      qi = math.max(qi, cost) - cost;
      mx = math.max(mx, cost);
      want[l < 9 ? 'MO ${l + 1}' : 'QC 1'] = tt;
    }
    for (final e in want.entries) {
      expect(at[e.key]! * 3600, closeTo(e.value, 1.0), reason: '${e.key} at ${(at[e.key]! * 3600).toStringAsFixed(1)} s');
    }
    expect(levels['QC 1']! * 3600, closeTo(want['QC 1']!, 30), reason: 'and the workbook agrees (it starts MO 1 full)');
  });

  test('save v2 -> v3: x100 on pools, gear HP/DEF/ATK, the Routine loop and the Ranks baseline; checksum checked first', () {
    final s = GameState()
      ..realm = 1
      ..level = 4
      ..bodyStage = 0
      ..bodyLayer = 3
      ..qi = 120
      ..qiMax = 410.5
      ..hp = 90
      ..hpMax = 150
      ..routineLoop0 = {'t': 10, 'qiMax': 300, 'hpMax': 140, 'kills': 3}
      ..routineLast = {'t': 600, 'qiMax': 12, 'hpMax': 9, 'kills': 40};
    s.bag.add(Item(1, 'hemp_robe', stats: {'hp': 60, 'def': 6}, affixes: {'spd': 2}));
    s.bag.add(Item(2, 'leather_bracers', stats: {'atk': 5, 'crit': 0.01}));
    s.bag.add(Item(3, 'cloth_boots', stats: {'spd': 3, 'dodge': 0.01}));
    s.pavStock.add(Item(4, 'hemp_robe', stats: {'hp': 55, 'def': 6}));
    s.qst.rank0 = {'realm': 12, 'power': 380};
    s.qiFloor = 0;
    final (e, l) = split(s);
    final back = SaveCodec.decode(v2Doc(e, l));
    expect(back.qi, closeTo(12000, 1e-6));
    expect(back.qiMax, closeTo(41050, 1e-6));
    expect(back.hp, closeTo(9000, 1e-6));
    expect(back.hpMax, closeTo(15000, 1e-6));
    expect(back.routineLoop0['qiMax'], closeTo(30000, 1e-6));
    expect(back.routineLoop0['hpMax'], closeTo(14000, 1e-6));
    expect(back.routineLoop0['t'], 10, reason: 'time is not an amount');
    expect(back.routineLast['kills'], 40);
    expect(back.bag[0].stats, {'hp': 6000, 'def': 600});
    expect(back.bag[0].affixes, {'spd': 2}, reason: 'SPD is not scaled');
    expect(back.bag[1].stats, {'atk': 500, 'crit': 0.01});
    expect(back.bag[2].stats, {'spd': 3, 'dodge': 0.01});
    expect(back.pavStock.single.stats['hp'], 5500);
    expect(back.qst.rank0, {'realm': 12, 'power': 38000});
    expect(back.qiFloor, qiFloorDefault, reason: 'the old default 0% becomes 25%');
    expect(back.lastSaveMs, 42);
    // the migrated state saves as v3 and loads unchanged
    final again = SaveCodec.decode(SaveCodec.encode(back, savedAt: 43));
    expect(jsonDecode(SaveCodec.encode(back, savedAt: 43))['v'], 3);
    expect(again.qiMax, back.qiMax);
    expect(again.bag[0].stats['hp'], 6000);
    // a tampered v2 document is still rejected
    final bad = v2Doc(e, l).replaceFirst('"jade":0', '"jade":999');
    expect(() => SaveCodec.decode(bad), throwsA(isA<SaveCorrupt>()));
  });

  test('save v2 -> v3 in Meridian Opening: Qi uses the level\'s ramped unit, HP the flat 100; a chosen floor is kept', () {
    final s = GameState()
      ..realm = 0
      ..level = 3
      ..qi = 20
      ..qiMax = 40
      ..hp = 100
      ..hpMax = 100
      ..qiFloor = 0.4;
    final (e, l) = split(s);
    final back = SaveCodec.decode(v2Doc(e, l));
    final u = qiUnit(0, 3);
    expect(u, closeTo(5 * math.pow(20, 2 / 8), 1e-9));
    expect(back.qi, closeTo(20 * u, 1e-9));
    expect(back.qiMax, closeTo(40 * u, 1e-9));
    expect(back.hpMax, closeTo(100 * Balance.unit, 1e-9));
    expect(back.qiFloor, 0.4);
    // same seconds to the next level as the old save had
    final sim = Sim(back);
    expect(sim.qiCost / sim.qiRateNow, closeTo(0.8 * 0.76 * 15 * 1.15 * 1.15 / (0.6 * 1.1 * 1.1), 1e-9));
  });

  test('combat arts cost 2% (T1), 3% (T2), 4% (T3) of Max Qi; new saves keep a 25% Qi floor', () {
    expect(arts['vine_bind']!.qiCost, 0.02);
    expect(arts['flying_sword']!.qiCost, 0.02);
    expect(arts['golden_bell_guard']!.qiCost, 0.03);
    expect(arts['mountain_fist']!.qiCost, 0.03);
    expect(arts['water_mirror_shield']!.qiCost, 0.0225, reason: 'old offset: 3/4 of its tier');
    expect(arts['lightning_spear']!.qiCost, 0.04);
    expect(arts['frost_needle']!.qiCost, 0.04);
    expect(GameState().qiFloor, 0.25);
    expect(GameState.fromJson({}).qiFloor, 0.25);
  });
}
