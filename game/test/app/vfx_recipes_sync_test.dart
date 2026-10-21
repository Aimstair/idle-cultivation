// The combat-art VFX recipes bundled in assets/vfx_recipes/ must stay identical to the sources in
// art/vfx/recipes/, and every M1 art must have one (the Battle stage plays them, flame/vfx/recipe_player.dart).

import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/flame/vfx/recipe_player.dart';
import 'package:idle_cultivation/core/data.dart';

void main() {
  final m1 = [for (final a in arts.values) if (!a.m2) a.id];

  test('every M1 combat art has a bundled recipe equal to art/vfx/recipes', () {
    for (final id in m1) {
      final bundled = File('assets/vfx_recipes/$id.json');
      final source = File('../art/vfx/recipes/$id.json');
      expect(bundled.existsSync(), isTrue, reason: 'assets/vfx_recipes/$id.json missing');
      if (source.existsSync()) {
        expect(jsonDecode(bundled.readAsStringSync()), jsonDecode(source.readAsStringSync()), reason: '$id.json differs from art/vfx/recipes');
      }
    }
  });

  test('recipes parse and reference existing parts', () {
    for (final id in m1) {
      final r = VfxRecipe.fromJson(jsonDecode(File('assets/vfx_recipes/$id.json').readAsStringSync()) as Map<String, dynamic>);
      expect(r.steps, isNotEmpty, reason: id);
      for (final s in r.steps) {
        expect(s.part.startsWith('kit:') || r.parts.containsKey(s.part), isTrue, reason: '$id step part ${s.part}');
      }
      expect(r.hitAt, greaterThan(0), reason: id);
    }
  });

  test('ease curves start at 0 and end at 1', () {
    for (final e in ['easeIn', 'easeOut', 'easeInOut', 'easeOutBack', 'linear']) {
      expect(ease(e, 0), closeTo(0, 1e-9), reason: e);
      expect(ease(e, 1), closeTo(1, 1e-9), reason: e);
    }
  });
}
