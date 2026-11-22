// S3 content integrity (M1-PLAN §3.3): the Alchemy recipes and Mining nodes match their docs row by row,
// every referenced item exists, and every ingredient of a pill or gate a realm needs drops before that realm.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';

const repo = '..';

/// Rows of every Markdown table in [file]: cells trimmed, `**` removed.
List<List<String>> tableRows(String file) => [
      for (final l in File('$repo/$file').readAsLinesSync())
        if (l.startsWith('|') && !l.startsWith('|---'))
          [for (final c in l.split('|').skip(1).toList()..removeLast()) c.replaceAll('**', '').trim()]
    ];

double minutes(String t) {
  final m = RegExp(r'([\d.]+)\s*(s|min|h)').firstMatch(t)!;
  final v = double.parse(m.group(1)!);
  return switch (m.group(2)) { 's' => v, 'min' => v * 60, _ => v * 3600 };
}

Map<String, int> ingredients(String cell) {
  final byName = {for (final i in items.values) i.name: i.id};
  final out = <String, int>{};
  for (final part in cell.split(',')) {
    final m = RegExp(r'^(.*?)\s*×(\d+)$').firstMatch(part.trim())!;
    out[byName[m.group(1)!.trim()] ?? 'unknown:${m.group(1)}'] = int.parse(m.group(2)!);
  }
  return out;
}

/// Ladder position from which an item can be obtained in M1 (map drops, boss drops, Mining by its level's realm).
Map<String, int> sources() {
  final out = <String, int>{};
  void at(String id, int pos) => out[id] = out.containsKey(id) ? (out[id]! < pos ? out[id]! : pos) : pos;
  for (final m in maps) {
    final pos = ladderPos(m.minRealm, m.minLevel);
    for (final id in [...m.materials.keys, ...m.rareMaterials.keys, ...m.bossSig.keys]) {
      at(id, pos);
    }
  }
  for (final r in alchemyRecipes.values) {
    at(r.id, ladderPos(1, 5)); // Alchemy opens at QC 5
  }
  // Mining nodes (Mining opens at MO 1; the level is the gate) and Spirit Fields herbs (GC 1)
  for (final n in miningNodes) {
    at(n.ore, 0);
  }
  for (final h in herbs) {
    at(h.id, ladderPos(4, 1));
  }
  return out;
}

/// Boss drops of the M2 world maps 9-17 (00-Registry §3): their maps are world content; until a build has
/// them, the realm 6-8 gates that need them are checked only where a source exists.
const worldDrops = {'wyrm_blood', 'yin_soul_jade', 'kraken_ink', 'roc_feather', 'roc_blood', 'salamander_heart', 'sovereign_blood',
  'void_core', 'leviathan_blood', 'demon_seal'};

void main() {
  test('alchemy recipes match content/07-Alchemy (level, craft time, success, XP, ingredients)', () {
    final byName = {for (final r in alchemyRecipes.values) r.name: r};
    final seen = <String>{};
    for (final row in tableRows('content/07-Alchemy.md')) {
      final r = byName[row[0]];
      if (r == null || row.length < 7 || row[1].startsWith('*')) continue; // "*(see Combat Pills)*" rows
      final gate = r.kind == 'gate';
      final c = gate ? 1 : 0; // gate rows have a "Gate" column
      expect(ingredients(row[1 + c]), r.inputs, reason: r.id);
      expect(int.parse(row[2 + c]), r.level, reason: r.id);
      expect(minutes(row[3 + c]), r.seconds, reason: r.id);
      expect(double.parse(row[4 + c].replaceAll('%', '')) / 100, r.success, reason: r.id);
      expect(double.parse(row.last.replaceAll(',', '')), r.xp, reason: r.id);
      seen.add(r.id);
    }
    expect(seen, alchemyRecipes.keys.toSet(), reason: 'every M1 recipe is in the doc');
    for (final r in alchemyRecipes.values) {
      expect(items[r.id]?.kind, ItemKind.pill, reason: r.id);
    }
  });

  test('mining nodes match content/08-Life-Skills (level, action time, XP, yield, rare drop)', () {
    final rows = {for (final r in tableRows('content/08-Life-Skills.md')) if (r.length == 6) r[1]: r};
    for (final n in miningNodes) {
      final row = rows[n.name]!;
      expect(int.parse(row[0]), n.level);
      expect(minutes(row[2]), n.seconds);
      expect(double.parse(row[3]), n.xp);
      if (!n.m2) expect(row[4], '${items[n.ore]!.name} ×1');
      final chance = double.parse(RegExp(r'\(([\d.]+)%\)').firstMatch(row[5])!.group(1)!) / 100;
      expect(chance, n.rareChance, reason: n.id);
      if (n.rareIsStones) expect(row[5], startsWith('Spirit Stones ×${n.rareCount}'));
      if (!n.rareIsStones) expect(row[5], startsWith(items[n.rareItem]!.name));
    }
  });

  test('every recipe, tool and furnace input is a known item', () {
    final ids = <String>{
      for (final r in alchemyRecipes.values) ...r.inputs.keys,
      for (final r in forgeRecipes.where((x) => !x.m2)) ...[...r.inputs.keys, ...r.anyOf, r.id],
      for (final f in furnaces) ...f.materials.keys,
      ...fuelWood.keys,
      for (final n in miningNodes.where((x) => !x.m2)) ...[n.ore, if (n.rareItem != null) n.rareItem!],
    };
    for (final id in ids) {
      expect(items.containsKey(id) || toolById(id) != null, true, reason: id); // pickaxes, axes, rods
    }
  });

  test('ingredients are obtainable before the realm that needs them', () {
    final src = sources();
    // gate pills: before their gate (QS -> FE needs the Foundation Pill at QS 9, ...)
    for (final r in realms.where((x) => x.gatePill != null)) {
      final recipe = alchemyRecipes[r.gatePill]!;
      final need = ladderPos(r.index - 1, 9);
      for (final id in recipe.inputs.keys) {
        if (src[id] == null && worldDrops.contains(id)) continue;
        expect(src[id], isNotNull, reason: '${r.gatePill}: $id has no source');
        expect(src[id]!, lessThan(need), reason: '${r.gatePill}: $id first drops at ${src[id]}, needed at $need');
      }
    }
    // body stage gates: Copper Skin -> Iron Bone during FE, Iron Bone -> Silver Marrow by GC (03-Economy pacing)
    final bodyNeed = {0: ladderPos(3, 9), 1: ladderPos(4, 9)};
    for (final e in bodyNeed.entries) {
      for (final id in bodyStages[e.key].materials.keys) {
        final s = src[id];
        expect(s, isNotNull, reason: 'body gate ${bodyStages[e.key].name}: $id');
        expect(s!, lessThan(e.value), reason: 'body gate ${bodyStages[e.key].name}: $id');
        if (alchemyRecipes.containsKey(id)) {
          for (final i in alchemyRecipes[id]!.inputs.keys) {
            expect(src[i]!, lessThan(e.value), reason: '$id: $i');
          }
        }
      }
    }
    // the Foundation Pill is craftable before QS 9: Alchemy 5 is reachable from QC 5 (Alchemy opens there)
    expect(alchemyRecipes['foundation_pill']!.level, 5);
    expect(ladderPos(unlockById('alchemy').realm, unlockById('alchemy').level), lessThan(ladderPos(2, 9)));
    // every M1 recipe can be made from M1 sources at all
    for (final r in alchemyRecipes.values) {
      for (final id in r.inputs.keys) {
        if (worldDrops.contains(id)) continue;
        expect(src.containsKey(id), true, reason: '${r.id}: $id');
      }
    }
  });
}
