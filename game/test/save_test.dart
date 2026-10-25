import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/services/save_store.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'package:idle_cultivation/core/state/save_codec.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('v2 round-trip keeps the state, split into life and eternal', () {
    final sim = Sim(GameState());
    sim.advance(300);
    sim.addGear('iron_jian', Rarity.spirit);
    sim.equip(sim.s.bag.last.uid);
    sim.s.jade = 77;
    final raw = SaveCodec.encode(sim.s, savedAt: 1234);
    expect(raw, contains('"eternal":{'));
    final back = SaveCodec.decode(raw);
    expect(back.qiMax, sim.s.qiMax);
    expect(back.level, sim.s.level);
    expect(back.jade, 77);
    expect(back.bag.single.stats['dmg'], sim.s.bag.single.stats['dmg']);
    expect(back.equipped['sword'], sim.s.bag.single.uid);
    expect(back.rng.s, sim.s.rng.s);
    expect(back.lastSaveMs, 1234);
  });

  test('a tampered or truncated save is rejected', () {
    final raw = SaveCodec.encode(GameState(), savedAt: 1);
    expect(() => SaveCodec.decode(raw.replaceFirst('"jade":0', '"jade":99999')), throwsA(isA<SaveCorrupt>()));
    expect(() => SaveCodec.decode(raw.substring(0, raw.length ~/ 2)), throwsA(isA<SaveCorrupt>()));
    expect(() => SaveCodec.decode('{"v":99}'), throwsA(isA<SaveCorrupt>()));
  });

  test('the M0 (v1) fixture migrates: focus fields dropped, Max Qi/HP kept (x the unit since v3)', () {
    final s = SaveCodec.decode(File('test/fixtures/saves/v1_m0.json').readAsStringSync());
    expect(s.realm, 1);
    expect(s.level, 5);
    expect(s.qiMax, closeTo(61.2 * Balance.unit, 1e-6));
    expect(s.hpMax, closeTo(320.0 * Balance.unit, 1e-6));
    expect(s.zoneWins, [20, 6, 0]);
    expect(s.bag.length, 2);
    expect(s.jade, 50);
    expect(s.lastSaveMs, 1760000000000);
    final again = SaveCodec.decode(SaveCodec.encode(s, savedAt: 5));
    expect(again.level, 5);
  });

  test('file store: atomic write, two backups, falls back to the previous save', () async {
    SharedPreferences.setMockInitialValues({});
    final dir = await Directory.systemTemp.createTemp('ic_save');
    final store = FileSaveStore(dir);
    for (var i = 1; i <= 4; i++) {
      await store.write(SaveCodec.encode(GameState()..jade = i, savedAt: i));
    }
    final c = await store.candidates();
    expect(c.length, 3);
    expect([for (final r in c) SaveCodec.decode(r).jade], [4, 3, 2]);
    // corrupt the main file: the next candidate still loads
    await File('${dir.path}${Platform.pathSeparator}save.json').writeAsString('{"v":2,"meta":{');
    final c2 = await store.candidates();
    expect(() => SaveCodec.decode(c2.first), throwsA(isA<SaveCorrupt>()));
    expect(SaveCodec.decode(c2[1]).jade, 3);
    await store.clear();
    expect(await store.candidates(), isEmpty);
    await dir.delete(recursive: true);
  });

  test('file store reads the M0 shared_preferences save once, then drops it', () async {
    SharedPreferences.setMockInitialValues({'idle_cultivation_save_v1': File('test/fixtures/saves/v1_m0.json').readAsStringSync()});
    final dir = await Directory.systemTemp.createTemp('ic_save');
    final store = FileSaveStore(dir);
    final c = await store.candidates();
    expect(SaveCodec.decode(c.single).level, 5);
    await store.write(SaveCodec.encode(SaveCodec.decode(c.single), savedAt: 9));
    expect((await SharedPreferences.getInstance()).containsKey('idle_cultivation_save_v1'), false);
    await dir.delete(recursive: true);
  });
}
