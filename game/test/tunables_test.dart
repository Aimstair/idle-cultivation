// Remote Config: the console template (tool/remote_config_template.json) and the local defaults
// (core/content/tunables.dart) must list the same keys and values; remote values override caps.
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';

void main() {
  tearDown(Tunables.reset);

  test('template matches the local defaults', () {
    final tpl = jsonDecode(File('tool/remote_config_template.json').readAsStringSync())['parameters'] as Map<String, dynamic>;
    expect(tpl.keys.toSet(), Tunables.defaults.keys.toSet());
    for (final e in Tunables.defaults.entries) {
      expect(num.parse(tpl[e.key]['defaultValue']['value'] as String), e.value, reason: e.key);
    }
  });

  test('remote values override, junk is ignored', () {
    expect(adPlacements['qi_surge']!.dailyCap, 3);
    expect(adPlacements['bt_bonus']!.dailyCap, isNull);
    Tunables.apply({'ad_cap_qi_surge': 5.0, 'ads_min_play_s': 'x', 'unknown': 9, 'ad_cap_speedup': -1});
    expect(adPlacements['qi_surge']!.dailyCap, 5);
    expect(adMinPlaySeconds, 600);
    expect(adPlacements['speedup']!.dailyCap, 5);
    expect(dungeonAdEntriesPerDay, 2);
  });
}
