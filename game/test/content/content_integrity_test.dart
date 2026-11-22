// Content integrity for the world, combat and gear tables (M1-PLAN §3.3): every referenced id exists,
// every manifest-backed monster has a sprite, every icon is in the M1 asset list.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';

const repo = '..';

/// The `<set> <glob>` lines of tool/assets_m1.txt (a leading "-" removes matches).
List<(String, RegExp, bool)> assetGlobs() {
  final out = <(String, RegExp, bool)>[];
  for (final raw in File('tool/assets_m1.txt').readAsLinesSync()) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final parts = line.split(RegExp(r'\s+'));
    if (parts.length < 2) continue;
    var set = parts[0];
    final remove = set.startsWith('-');
    if (remove) set = set.substring(1);
    final g = parts[1];
    final b = StringBuffer('^');
    for (var i = 0; i < g.length; i++) {
      final c = g[i];
      if (c == '*') {
        if (i + 1 < g.length && g[i + 1] == '*') {
          b.write('.*');
          i++;
        } else {
          b.write('[^/]*');
        }
      } else if (c == '[') {
        final j = g.indexOf(']', i);
        b.write(g.substring(i, j + 1));
        i = j;
      } else if (c == '?') {
        b.write('[^/]');
      } else {
        b.write(RegExp.escape(c));
      }
    }
    b.write(r'$');
    out.add((set, RegExp(b.toString()), remove));
  }
  return out;
}

bool listed(List<(String, RegExp, bool)> globs, String set, String path) {
  var ok = false;
  for (final (s, re, remove) in globs) {
    if (s != set || !re.hasMatch(path)) continue;
    ok = !remove;
  }
  return ok;
}

/// Rows of art/character_manifest.csv: id -> (where, milestone, status).
Map<String, (String, String, String)> manifest() {
  final lines = File('$repo/art/character_manifest.csv').readAsLinesSync();
  final out = <String, (String, String, String)>{};
  for (final l in lines.skip(1)) {
    final f = l.split(',');
    if (f.length < 9) continue;
    // id,name,where,archetype,element,milestone,method,attach_base,status (name/where hold no commas in M1 rows)
    out[f[0]] = (f[2], f[5], f[8]);
  }
  return out;
}

void main() {
  final globs = assetGlobs();

  test('Every id referenced by maps, bosses and dungeons exists', () {
    final ids = <String>{};
    for (final m in maps) {
      for (final z in m.zones) {
        for (final id in z.roster) {
          expect(monsters.containsKey(id), true, reason: '${m.name}: monster $id');
          expect(monsters[id]!.isBoss, false);
        }
        ids.addAll(z.roster);
      }
      expect(monsters[m.boss]?.isBoss, true, reason: '${m.name}: boss ${m.boss}');
      expect(monsters[m.boss]!.mech, isNotNull);
      ids.add(m.boss);
      for (final id in [...m.materials.keys, ...m.rareMaterials.keys, ...m.bossSig.keys, ...m.firstClear.items.keys]) {
        expect(items.containsKey(id), true, reason: '${m.name}: item $id');
      }
      for (final id in [m.twinSword, m.legendary, m.firstClear.gear].whereType<String>()) {
        expect(items[id]?.isGear, true, reason: '${m.name}: gear $id');
      }
      if (m.twinSword != null) expect(items[m.twinSword]!.swordType, 'twin');
      if (m.legendary != null) expect(items[m.legendary]!.swordType, 'legendary');
      for (final id in [...m.firstClear.manuals, ...m.bossManuals]) {
        // the M2 maps' manuals come with the M2 techniques (content/maps_m2.dart m2BossTechniques)
        expect(isTechnique(id) || (m.n >= 9 && m2BossTechniques.contains(id)), true, reason: '${m.name}: technique $id');
      }
      expect(grounds.any((g) => g.id == m.unlockGround), true, reason: '${m.name}: ground ${m.unlockGround}');
      expect(groundForMap(m.n)?.id, m.unlockGround, reason: 'grounds.dart and maps.dart agree');
      expect(regions[m.region - 1].mapIdx, contains(m.n - 1));
      for (final z in m.zones) {
        expect(z.tier, inInclusiveRange(1, maxGearTier));
      }
    }
    for (final d in dungeons) {
      for (final id in [...d.pool, d.miniBoss, d.boss]) {
        expect(monsters.containsKey(id), true, reason: '${d.name}: $id');
        ids.add(id);
      }
      final drops = d.tabled
          ? [for (final r in d.drops) ...(r.pool.isNotEmpty ? r.pool : [r.id]), for (final f in flyingByTier) ?f]
          : [...d.ores, 'spirit_crystal', 'refining_stone', 'spirit_pearl', ...dungeonExclusive.keys];
      for (final id in drops.where((x) => !x.startsWith('@'))) {
        expect(items.containsKey(id), true, reason: '${d.name}: $id');
      }
      if (d.gateDungeon != null) expect(dungeons.any((x) => x.id == d.gateDungeon), true);
      if (d.tierVArt != null) expect(isTechnique(d.tierVArt!), true, reason: '${d.name}: ${d.tierVArt}');
      for (final id in d.manuals) {
        expect(isTechnique(id), true, reason: '${d.name}: manual $id');
      }
      for (final t in d.swordTiers) {
        expect(t, inInclusiveRange(1, maxGearTier));
      }
    }
    for (final id in sswLegendaryByTier.values) {
      expect(items[id]?.swordType, 'legendary', reason: id);
    }
    for (final m in monsters.values) {
      final mech = m.mech;
      if (mech?.summon != null) expect(monsters.containsKey(mech!.summon), true);
      if (mech?.p2Adds != null) expect(monsters.containsKey(mech!.p2Adds), true);
    }
    expect(ids.length, monsters.length, reason: 'every monster is placed somewhere');
  });

  test('Every item id the other systems use exists (gate and chance pills, body materials, baths, tribulations)', () {
    for (final r in realms) {
      if (r.gatePill != null) expect(items.containsKey(r.gatePill), true, reason: r.gatePill);
    }
    if (realmBeyond.gatePill != null) expect(items.containsKey(realmBeyond.gatePill), true);
    for (final id in chancePillBonus.keys) {
      expect(items.containsKey(id), true, reason: id);
    }
    // body gates up to Jade Flesh -> Golden Body (Golden Body 9 -> Diamond Vajra is M3, no materials yet)
    for (final st in bodyStages) {
      for (final id in st.materials.keys) {
        expect(items.containsKey(id), true, reason: '${st.name}: $id');
      }
    }
    for (final id in baths.keys) {
      expect(items.containsKey(id), true, reason: id);
    }
    for (final id in [healingPill, lightningWardPill, thunderEssence]) {
      expect(items.containsKey(id), true, reason: id);
    }
    for (final list in [jianByTier, saberByTier, greatswordByTier, ...armorByTier.values]) {
      expect(list.length, maxGearTier);
      for (var t = 0; t < list.length; t++) {
        expect(items[list[t]]?.tier, t + 1, reason: list[t]);
      }
    }
    for (final id in [...beastCoreByTier, ...oreByTier]) {
      expect(items.containsKey(id), true, reason: id);
    }
    for (final a in arts.values) {
      expect(a.qiCost, inInclusiveRange(0.02, 0.08), reason: 'A5: 2-8% of Max Qi (retuned 2026-10-25: T1 2%, T2 3%, T3 4%; T4+ to 8%)');
      expect(a.cooldown, inInclusiveRange(4, 15), reason: 'A5: 4-15 s');
    }
    for (final id in methodStatBias.keys) {
      expect(cultivationMethods.containsKey(id), true, reason: id);
    }
  });

  test('Every manifest-backed monster has its sprite, and every M1 monster row is used', () {
    final rows = manifest();
    final used = <String>{};
    for (final m in monsters.values) {
      final row = rows[m.sprite];
      expect(row, isNotNull, reason: '${m.name}: sprite ${m.sprite} is not a manifest row');
      final m2 = monstersM2.containsKey(m.id);
      expect(row!.$2, m2 ? 'M2' : 'M1', reason: '${m.name}: ${m.sprite} is not an ${m2 ? 'M2' : 'M1'} row');
      // the final path is always listed, so a delivered image drops in with build_assets.py
      expect(listed(globs, 'char', 'art/monsters/${m.sprite}.png'), true, reason: '${m.sprite} not in tool/assets_m1.txt');
      if (!m2) {
        expect(File('$repo/art/monsters/${m.sprite}.png').existsSync(), true, reason: '${m.sprite}.png missing');
      } else {
        // an M2 sprite still to come (or not approved) draws its stand-in: that one must ship
        var id = m.sprite;
        for (var i = 0; i < 4 && (rows[id]?.$3 != 'done' || !File('$repo/art/monsters/$id.png').existsSync()); i++) {
          id = m2SpriteStandIn[id] ?? id;
        }
        expect(rows[id]?.$3 == 'done' && File('$repo/art/monsters/$id.png').existsSync(), true, reason: '${m.sprite}: stand-in chain ends at $id');
        expect(listed(globs, 'char', 'art/monsters/$id.png'), true, reason: '${m.sprite}: stand-in $id not in tool/assets_m1.txt');
      }
      used.add(m.sprite);
    }
    for (final e in rows.entries) {
      final world = e.value.$1.startsWith('Map ') || e.value.$1.startsWith('D2') || e.value.$1.startsWith('D3');
      if (e.value.$1 == 'Hero' || !(e.value.$2 == 'M1' || (e.value.$2 == 'M2' && world))) continue;
      expect(used, contains(e.key), reason: 'manifest row ${e.key} (${e.value.$1}) has no monster');
    }
  });

  test('Every item, technique and map asset exists in art/ and in the M1 asset list', () {
    for (final d in items.values) {
      final path = 'art/ui/${d.icon}.svg';
      expect(File('$repo/$path').existsSync(), true, reason: '${d.id}: $path');
      expect(listed(globs, 'ui', path), true, reason: '${d.id}: $path not in tool/assets_m1.txt');
    }
    for (final a in arts.values) {
      final path = 'art/ui/${a.icon}.svg';
      expect(File('$repo/$path').existsSync(), true, reason: path);
      expect(listed(globs, 'ui', path), true, reason: path);
      if (!a.m2) expect(File('$repo/art/vfx/recipes/${a.id}.json').existsSync(), true, reason: 'VFX recipe ${a.id}');
    }
    for (final m in maps) {
      for (final layer in ['far', 'mid', 'near']) {
        final p = 'art/bg/battle/${m.bg}_$layer.svg';
        expect(File('$repo/$p').existsSync() && listed(globs, 'bg', p), true, reason: p);
      }
      for (final p in ['art/bg/maps/stage/${m.stage}.svg', 'art/bg/maps/islands/${m.island}.svg']) {
        expect(File('$repo/$p').existsSync() && listed(globs, 'bg', p), true, reason: p);
      }
    }
    for (final d in dungeons) {
      expect(listed(globs, 'bg', 'art/bg/battle/${d.bg}_far.svg'), true);
      expect(listed(globs, 'bg', 'art/bg/maps/islands/${d.island}.svg'), true);
    }
    for (final r in regions) {
      expect(File('$repo/art/bg/maps/${r.art}.svg').existsSync(), true, reason: r.art);
    }
  });
}
