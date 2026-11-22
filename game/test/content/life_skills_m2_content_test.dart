// v1.0 life-skill content integrity: Woodcutting trees, Fishing spots and Cooking recipes match
// content/08-Life-Skills row by row, every item they name exists (or the recipe is sealed until it
// does), and the Registry's wood and fish tiers agree.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';

const repo = '..';

/// Rows of the Markdown table under the heading [heading] (until the next heading) of [file].
List<List<String>> section(String file, String heading) {
  final out = <List<String>>[];
  var inside = false;
  for (final l in File('$repo/$file').readAsLinesSync()) {
    if (l.startsWith('#')) {
      inside = l.replaceAll('#', '').trim() == heading;
      continue;
    }
    if (inside && l.startsWith('|') && !l.startsWith('|---')) {
      out.add([for (final c in l.split('|').skip(1).toList()..removeLast()) c.replaceAll('**', '').trim()]);
    }
  }
  return out;
}

double secs(String t) {
  final m = RegExp(r'([\d.]+)\s*(s|min|h)').firstMatch(t)!;
  final v = double.parse(m.group(1)!);
  return switch (m.group(2)) { 's' => v, 'min' => v * 60, _ => v * 3600 };
}

final byName = {for (final i in items.values) i.name: i.id};

Map<String, int> ingredients(String cell) {
  final out = <String, int>{};
  for (final part in cell.split(',')) {
    final m = RegExp(r'^(.*?)\s*×(\d+)$').firstMatch(part.trim())!;
    final name = m.group(1)!.trim();
    final core = RegExp(r'^Beast Core \(T(\d)\)$').firstMatch(name);
    out[core != null ? 'beast_core_t${core.group(1)}' : byName[name] ?? 'unknown:$name'] = int.parse(m.group(2)!);
  }
  return out;
}

void main() {
  void nodes(String heading, List<GatherNode> list) {
    final rows = section('content/08-Life-Skills.md', heading).where((r) => r.length == 6 && int.tryParse(r[0]) != null).toList();
    expect(rows.length, list.length, reason: heading);
    for (final (i, row) in rows.indexed) {
      final n = list[i];
      expect(n.name, row[1], reason: '$heading row $i');
      expect(n.level, int.parse(row[0]));
      expect(n.seconds, secs(row[2]));
      expect(n.xp, double.parse(row[3].replaceAll(',', '')));
      expect('${items[n.out]!.name} ×1', row[4], reason: n.id);
      final rare = RegExp(r'^(.*?)(?:\s*×(\d+))?\s*\(([\d.]+)%\)$').firstMatch(row[5])!;
      expect(items[n.rareItem]!.name, rare.group(1)!.trim(), reason: n.id);
      expect(n.rareCount, int.parse(rare.group(2) ?? '1'), reason: n.id);
      expect(n.rareChance, closeTo(double.parse(rare.group(3)!) / 100, 1e-12), reason: n.id);
    }
  }

  test('Woodcutting trees match 08-Life-Skills', () => nodes('Woodcutting', woodTrees));

  test('Fishing spots match 08-Life-Skills (the rare catch column has no "×1")', () {
    final rows = section('content/08-Life-Skills.md', 'Fishing').where((r) => r.length == 6 && int.tryParse(r[0]) != null).toList();
    expect(rows.length, fishSpots.length);
    for (final (i, row) in rows.indexed) {
      final n = fishSpots[i];
      expect(n.name, row[1]);
      expect(n.level, int.parse(row[0]));
      expect(n.seconds, secs(row[2]));
      expect(n.xp, double.parse(row[3].replaceAll(',', '')));
      expect('${items[n.out]!.name} ×1', row[4]);
      final rare = RegExp(r'^(.*?)\s*\(([\d.]+)%\)$').firstMatch(row[5])!;
      expect(items[n.rareItem]!.name, rare.group(1)!.trim());
      expect(n.rareChance, closeTo(double.parse(rare.group(2)!) / 100, 1e-12), reason: n.id);
    }
  });

  test('Cooking meals and pet food match 08-Life-Skills (level, ingredients, time, XP; meal buff durations)', () {
    final mealRows = section('content/08-Life-Skills.md', 'Meals').where((r) => r.length >= 6 && int.tryParse(r[0]) != null).toList();
    final petRows = section('content/08-Life-Skills.md', 'Pet food').where((r) => r.length >= 6 && int.tryParse(r[0]) != null).toList();
    expect(mealRows.length + petRows.length, cookRecipes.length);
    for (final row in [...mealRows, ...petRows]) {
      final r = cookRecipes.values.firstWhere((x) => x.name == row[1], orElse: () => throw 'missing ${row[1]}');
      expect(r.level, int.parse(row[0]), reason: r.id);
      expect(r.inputs, ingredients(row[2]), reason: r.id);
      expect(r.seconds, secs(row[3]), reason: r.id);
      expect(r.xp, double.parse(row[4].replaceAll(',', '')), reason: r.id);
      if (r.isMeal) {
        expect(r.buffSeconds, secs(RegExp(r'(\d+) h$').firstMatch(row[5])!.group(0)!), reason: r.id);
        expect(items[r.id]!.desc, 'Meal · ${row[5]}', reason: 'the item line is the doc buff');
      } else {
        expect(petFoods.firstWhere((f) => f.id == r.id).xp, double.parse(row[5].replaceAll(',', '')), reason: r.id);
      }
    }
  });

  test('every item the new skills name exists; a recipe needing a missing one is sealed, not broken', () {
    for (final n in [...woodTrees, ...fishSpots]) {
      expect(items.containsKey(n.out), true, reason: n.out);
      expect(items.containsKey(n.rareItem), true, reason: n.rareItem);
    }
    for (final r in cookRecipes.values) {
      expect(items.containsKey(r.id), true, reason: r.id);
      for (final k in r.inputs.keys) {
        expect(items.containsKey(k) || k.startsWith('beast_core_t'), true, reason: '${r.id}: $k');
      }
    }
    for (final t in [...axes, ...rods]) {
      for (final k in t.materials.keys) {
        expect(items.containsKey(k), true, reason: '${t.id}: $k');
      }
    }
  });

  test('Registry §5: wood and fish tiers', () {
    final wood = section('content/00-Registry.md', 'Woodcutting').where((r) => int.tryParse(r[0]) != null);
    for (final row in wood) {
      final n = woodTrees.firstWhere((x) => x.level == int.parse(row[0]));
      expect(items[n.out]!.name, row[1]);
      expect('T${n.tier}', row[2]);
    }
    final fish = section('content/00-Registry.md', 'Fishing').where((r) => int.tryParse(r[0]) != null);
    for (final row in fish) {
      final n = fishSpots.firstWhere((x) => x.level == int.parse(row[0]));
      expect(items[n.out]!.name, row[1]);
      expect('T${n.tier}', row[2]);
      expect(items[n.rareItem]!.name, row[3]);
    }
  });
}
