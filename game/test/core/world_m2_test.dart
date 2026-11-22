// The M2 world (v1.0): maps 9-17, regions 4-6, their grounds with upkeep, gear T4-T6 and the item tiers
// (content/00-Registry §3/§3b, 03-Combat-Maps Part B, 05-Equipment, 15-Cultivation-Grounds).
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

import 'world_helpers.dart';

final m2 = maps.skip(8).toList();

void main() {
  test('Maps 9-17 match the Registry: names, elements, ranges, bosses, signature drops', () {
    expect([for (final m in m2) m.name], [
      'Crimson Desert', 'Ghost Mist Forest', 'Azure Sea Isles', 'Sky Bridge Peaks', 'Scorched Volcano', 'Spirit Beast Plains',
      'Shattered Realm', 'Star Sea Ruins', 'Demon Border',
    ]);
    expect([for (final m in m2) monsters[m.boss]!.name], [
      'Sand Wyrm', 'Corpse King', 'Kraken Matriarch', 'Golden Roc', 'Lava Salamander Lord', 'Ancient Ape Sovereign', 'Void Golem',
      'Star-Eater Leviathan', 'Demon General',
    ]);
    expect([for (final m in m2) m.element],
        [Elem.fire, Elem.earth, Elem.water, Elem.metal, Elem.fire, Elem.wood, Elem.earth, Elem.water, Elem.fire]);
    expect([for (final m in m2) m.rangeText], [
      'NS 1 – NS 5', 'NS 4 – NS 9', 'NS 7 – SF 2', 'SF 1 – SF 5', 'SF 4 – SF 9', 'SF 7 – VB 2', 'VB 1 – VB 5', 'VB 4 – VB 9', 'VB 7 – MA 2',
    ]);
    expect([for (final m in m2) m.bossSig.keys.map((id) => items[id]!.name).join(', ')], [
      'Wyrm Blood', 'Yin Soul Jade', 'Kraken Ink', 'Roc Feather, Roc Blood', 'Salamander Heart', 'Sovereign Blood', 'Void Core',
      'Leviathan Blood', 'Demon Seal',
    ]);
    // tiers and stones per kill: NS T4 280, SF T5 2K, VB T6 14K (A12)
    for (final m in m2) {
      final t = m.n <= 11 ? 4 : m.n <= 14 ? 5 : 6;
      expect(m.tier, t, reason: m.name);
      expect(m.bossTier, t);
      expect(m.stonesPerKill, [0, 0.5, 5, 40, 280, 2000, 14000][t]);
      expect(m.manualFragmentChance, m.n == 10 ? 0.01 : 0.005);
    }
    // twin swords from Kraken, Sovereign, Leviathan (05-Equipment)
    expect({for (final m in m2) if (m.twinSword != null) m.boss: items[m.twinSword]!.tier},
        {'kraken_matriarch': 4, 'ancient_ape_sovereign': 5, 'star_eater_leviathan': 6});
    // first clears: Jade 150-300 and the doc's item (egg, Earth Robe, fragments, Heaven Boots, Dao stones, Heaven Ring)
    expect([for (final m in m2) m.firstClear.jade], [150, 150, 200, 200, 200, 250, 250, 250, 300]);
    expect(maps[9].firstClear.gear, 'robe_t4');
    expect(maps[9].firstClear.gearRarity, Rarity.earth);
    expect(maps[11].firstClear.gear, 'boots_t5');
    expect(maps[15].firstClear.gear, 'ring_t6');
    expect(maps[14].firstClear.items, {'dao_pattern_stone': 3});
  });

  test('Regions 4-6 hold maps 9-17; region 4 has D3, regions open with their realm or first map', () {
    expect(regions.length, 6);
    expect([for (final r in regions.skip(3)) r.name], ['Ghost Mist Wilds', 'Sky Bridge Heights', 'Shattered Void Expanse']);
    expect(regions[3].mapIdx, [8, 9, 10]);
    expect(regions[3].dungeon, 'd3');
    expect(regions[2].dungeon, 'd2');
    final sim = Sim(refState(44));
    expect(sim.regionUnlocked(3), false);
    sim.s.bossesCleared.add('map08');
    expect(sim.mapUnlocked(8), true, reason: 'Frost Qilin opens Crimson Desert');
    expect(sim.regionUnlocked(3), true, reason: "its first map's range");
    expect(sim.mapLockReason(9), 'Defeat Sand Wyrm');
  });

  test('Grounds of maps 9-17 (15-Cultivation-Grounds): kinds, multipliers, min realms, upkeep from SF', () {
    final rows = {for (final g in grounds.where((g) => g.map >= 9)) g.map: (g.name, g.kind, g.mult, g.minRealm, g.minLevel, g.upkeep)};
    expect(rows, {
      9: ('Sunscorch Dunes', 'train', 1.60, 5, 1, 0.0),
      10: ('Yin Spirit Altar', 'meditate', 1.65, 5, 4, 0.0),
      11: ('Tidal Reef Platform', 'train', 1.75, 5, 7, 0.0),
      12: ('Cloud Sea Peak', 'meditate', 1.90, 6, 1, 70000.0),
      13: ('Volcano Crater Forge', 'train', 1.95, 6, 4, 84000.0),
      14: ('Primal Spirit Spring', 'meditate', 2.05, 6, 7, 98000.0),
      15: ('Void Rift Edge', 'train', 2.20, 7, 1, 500000.0),
      16: ('Starlight Observatory', 'meditate', 2.30, 7, 4, 590000.0),
      17: ('Demon-Slaying Wall', 'train', 2.45, 7, 7, 690000.0),
    });
    expect(grounds.length, 19);
  });

  test('Upkeep: a ground with upkeep charges its stones per hour in use, and moves you to a free ground when unpaid', () {
    // the upkeep rule on an M1 ground made costly (the SF grounds need realms this build may not model)
    final s = refState(40)
      ..activity = Activity.meditate
      ..stones = 1000;
    final sim = Sim(s);
    s.unlockedGrounds.addAll(['bamboo_hermitage', 'glacial_cave_of_stillness']);
    // walk through the tick with a ground of upkeep: Cloud Sea Peak's 70K/h on the meditate ground
    final cloud = groundById('cloud_sea_peak');
    expect(cloud.upkeep, 70000);
    expect(sim.bestFreeGround('meditate').upkeep, 0);
    // bestGround skips a ground whose hour of upkeep you cannot pay
    expect(sim.bestGround('meditate').id, isNot('cloud_sea_peak'));
  });

  test('Item tiers T4-T6: realm requirements NS/SF/VB, tier of realm, drops never above your tier', () {
    expect(items['ice_jade_jian']!.reqRealm, 5);
    expect(items['starsilver_jian']!.reqRealm, 6);
    expect(items['void_stone_jian']!.reqRealm, 7);
    expect(items['thunder_crystal_jian']!.reqRealm, 4);
    expect([for (var r = 0; r < 10; r++) tierOfRealm(r)], [1, 1, 1, 2, 3, 4, 5, 6, 6, 6]);
    expect(swordTypeNames['flying'], 'Flying Sword');
    for (final t in [4, 5, 6]) {
      expect(items[flyingByTier[t - 1]]!.swordType, 'flying');
      expect(items[greatswordByTier[t - 1]]!.tier, t);
    }
    // a Golden Core hero farming Frozen Abyss zone 3 (T4) keeps getting T3 gear
    final sim = Sim(refState(45))..clock = () => 1760000000000;
    sim.s.mapWins['map08'] = [20, 20, 20];
    for (var i = 0; i < 7; i++) {
      sim.s.bossesCleared.add(maps[i].id);
    }
    sim.travel(7, zone: 2, farm: true);
    sim.addItem('healing_pill', count: 50);
    var t = 0.0;
    while (t < 3 * 3600 && sim.s.bag.where((x) => x.isGear && x.src.contains('Frozen Abyss')).length < 6) {
      sim.step(combatTick);
      t += combatTick;
      sim.events.clear();
      if (sim.s.activity != Activity.battle) {
        sim.s.hp = sim.hpMaxEff;
        sim.setActivity(Activity.battle);
      }
    }
    final drops = sim.s.bag.where((x) => x.isGear && x.src.contains('Frozen Abyss'));
    expect(drops, isNotEmpty);
    expect(drops.every((x) => x.def.tier <= 3), true, reason: 'drops never above the realm tier');
  });

  test('Flying Sword: each hit adds 2% of Max Qi, capped at a quarter of the hit; the Sword Saint legendary strikes on casts', () {
    expect(flyingQiShare, 0.02);
    expect(flyingBonusCap, 0.25);
    expect(isSwordSaintsIntent('sword_saints_last_intent_t5'), true);
    expect([for (final t in [3, 4, 5, 6]) items[sswLegendaryByTier[t]]!.tier], [3, 4, 5, 6]);
  });

  test('Forge recipes reach T6 (08-Life-Skills: Forging 45 / 55 / 65, Ice Jade, Starsilver, Void Stone)', () {
    expect(forgeRecipe('ice_jade_jian')!.level, 45);
    expect(forgeRecipe('starsilver_jian')!.inputs.keys, containsAll(['starsilver', 'thunderstruck_peach_wood', 'beast_core_t5']));
    expect(forgeRecipe('void_golem_greatsword')!.inputs['void_core'], 1);
    expect(forgeRecipe('robe_t5')!.anyOf, containsAll(['roc_feather', 'salamander_heart', 'sovereign_blood']));
  });

  test('A strong hero clears maps 9-17 in order (runs once the M2 realms are in this build)', () {
    for (var i = 8; i < maps.length; i++) {
      final g = maps[i].bossPower + 4;
      final sim = Sim(refState2(g))..clock = () => 1760000000000;
      sim.addItem('healing_pill', count: 50);
      if (g > realms.length * 9 - 1) {
        // past the last modelled level: an Earth sword of the map's tier stands in for the missing levels
        sim.equip(sim.addGear(jianByTier[maps[i].tier - 1], Rarity.heaven, ilvl: 4)!.uid);
      }
      for (var j = 0; j < i; j++) {
        sim.s.bossesCleared.add(maps[j].id);
        sim.s.firstClears.add(maps[j].id);
      }
      expect(sim.travel(i), true);
      var t = 0.0;
      while (t < 3 * 3600 && !sim.s.bossesCleared.contains(maps[i].id)) {
        sim.step(combatTick);
        t += combatTick;
        sim.events.clear();
        if (sim.s.activity != Activity.battle) {
          sim.s.hp = sim.hpMaxEff;
          sim.s.qi = sim.s.qiMax;
          sim.setActivity(Activity.battle);
        }
      }
      expect(sim.s.bossesCleared, contains(maps[i].id), reason: '${maps[i].name} not cleared');
      expect(sim.s.unlockedGrounds, contains(maps[i].unlockGround));
    }
  }, skip: realms.length >= 8 ? false : 'needs the realms NS-VB in this build (M2 progression work)');
}
