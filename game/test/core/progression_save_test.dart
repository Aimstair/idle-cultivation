// The M1 progression fields round-trip through save v2, land in the right half (life vs eternal),
// and default sensibly for saves written before them.
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/state/save_codec.dart';

void main() {
  test('new fields round-trip; mastery, methods, Auto-Breakthrough, titles, first clears are eternal', () {
    final s = GameState()
      ..chancePills = ['heart_calming_pill', null]
      ..tribPending = 'trib1'
      ..tribCooldown = 42
      ..refillPlan = 2
      ..exercise = 'iron_sand_palm'
      ..bath = 'medicinal_bath'
      ..bathLeft = 900
      ..equippedMethod = 'azure_cloud'
      ..knownMethods = ['basic_breathing', 'azure_cloud']
      ..mastery = {'stone_lifting': 23}
      ..masteryXp = {'stone_lifting': 12.5}
      ..autoBtOwned = true
      ..autoBtOn = false
      ..titles = ['Thunder-Touched']
      ..tribCleared = ['trib1']
      ..unlocksSeen = ['body', 'train'];
    final raw = SaveCodec.encode(s, savedAt: 7);
    final doc = jsonDecode(raw) as Map<String, dynamic>;
    final eternal = doc['eternal'] as Map, life = doc['life'] as Map;
    for (final k in ['mastery', 'masteryXp', 'methods', 'method', 'autoBtOwned', 'autoBtOn', 'titles', 'tribCleared', 'unlocksSeen']) {
      expect(eternal.containsKey(k), true, reason: k);
    }
    for (final k in ['chancePills', 'tribPending', 'tribCd', 'refill', 'exercise', 'bath', 'bathLeft']) {
      expect(life.containsKey(k), true, reason: k);
    }
    final b = SaveCodec.decode(raw);
    expect(b.chancePills, ['heart_calming_pill', null]);
    expect(b.tribPending, 'trib1');
    expect(b.tribCooldown, 42);
    expect(b.refillPlan, 2);
    expect(b.exercise, 'iron_sand_palm');
    expect(b.bath, 'medicinal_bath');
    expect(b.bathLeft, 900);
    expect(b.equippedMethod, 'azure_cloud');
    expect(b.knownMethods, ['basic_breathing', 'azure_cloud']);
    expect(b.mastery, {'stone_lifting': 23});
    expect(b.masteryXp, {'stone_lifting': 12.5});
    expect(b.autoBtOwned, true);
    expect(b.autoBtOn, false);
    expect(b.titles, ['Thunder-Touched']);
    expect(b.tribCleared, ['trib1']);
    expect(b.unlocksSeen, ['body', 'train']);
  });

  test('an M0 save (v1) loads with M1 defaults', () {
    final s = SaveCodec.decode(File('test/fixtures/saves/v1_m0.json').readAsStringSync());
    expect(s.tribPending, isNull);
    expect(s.chancePills, [null, null]);
    expect(s.exercise, 'stone_lifting');
    expect(s.equippedMethod, 'basic_breathing');
    expect(s.autoBtOwned, false);
    expect(s.autoBtOn, true);
    expect(s.mastery, isEmpty);
  });
}
