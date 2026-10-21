// Identity and onboarding live in the save (eternal keys), so cloud saves and Rebirth carry them; an
// older build's prefs move into the save once.

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/services/prefs.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/state/save_codec.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('brush name, dye, player id, tutorial and tips are eternal save keys', () {
    final s = GameState()
      ..nameHanzi = '白雪'
      ..dye = 'jade'
      ..playerId = 'ABCD-2345'
      ..tutorialStep = 4
      ..tipsSeen = ['tap_qi', 'tip_bag'];
    final raw = SaveCodec.encode(s, savedAt: 1);
    final eternal = (jsonDecode(raw) as Map)['eternal'] as Map;
    for (final k in ['hz', 'dye', 'pid', 'tut', 'tutSkip', 'tips']) {
      expect(eternal.containsKey(k), isTrue, reason: k);
    }
    final back = SaveCodec.decode(raw);
    expect(back.nameHanzi, '白雪');
    expect(back.dye, 'jade');
    expect(back.playerId, 'ABCD-2345');
    expect(back.tutorialStep, 4);
    expect(back.tipsSeen, ['tap_qi', 'tip_bag']);
    expect(back.legacyOnboarding, isFalse);
  });

  test('an older save takes its onboarding from the old prefs once', () async {
    SharedPreferences.setMockInitialValues({
      'idle_cultivation_prefs_v1': jsonEncode({'dye': 'violet', 'hz': '林月', 'id': 'QQQQ-2222', 'tut': 6, 'tutSkip': false,
        'seen': ['memory_1'], 'music': .3}),
    });
    final p = AppPrefs();
    await p.load();
    expect(p.music, .3);
    // a save written before the onboarding keys existed
    final flat = GameState().toJson()..removeWhere((k, _) => const {'hz', 'dye', 'pid', 'tut', 'tutSkip', 'tips'}.contains(k));
    final s = GameState.fromJson(flat);
    expect(s.legacyOnboarding, isTrue);
    expect(p.migrateInto(s), isTrue);
    expect((s.dye, s.nameHanzi, s.playerId, s.tutorialDone), ('violet', '林月', 'QQQQ-2222', true));
    expect(s.tipsSeen, ['memory_1']);
    expect(p.migrateInto(s), isFalse); // once
    // the prefs keep only the device settings
    await Future<void>.delayed(Duration.zero);
    final stored = jsonDecode((await SharedPreferences.getInstance()).getString('idle_cultivation_prefs_v1')!) as Map;
    expect(stored.containsKey('tut'), isFalse);
    expect(stored['music'], .3);
  });

  test('an older save with no stored onboarding skips the tutorial once past the start', () async {
    SharedPreferences.setMockInitialValues({});
    final p = AppPrefs();
    await p.load();
    final flat = (GameState()..realm = 1).toJson()..remove('tut');
    final s = GameState.fromJson(flat);
    p.migrateInto(s);
    expect(s.tutorialSkipped, isTrue);
  });
}
