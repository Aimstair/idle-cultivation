// The mixer (lib/app/audio.dart): scene -> music and bed, voices that ring side by side, priority
// dropping, the stinger duck, and "every action, softly" (2026-10-25): every hit sounds (variants in
// turn, cooldowns thin a fast exchange), every sim event has a sound, and the kit's buttons, tabs and
// sliders sound by default without doubling a sound of their own.

import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/audio.dart';
import 'package:idle_cultivation/app/audio_lengths.g.dart';
import 'package:idle_cultivation/app/ui/kit/kit.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';

class _FakeVoice implements Voice {
  final VoiceKind kind;
  final List<String> log;
  _FakeVoice(this.kind, this.log);
  double volume = 0;
  String? id;
  @override
  Future<void> play(String id, {required double volume, double rate = 1}) async {
    this.id = id;
    this.volume = volume;
    log.add('play ${kind.name} $id');
  }

  @override
  Future<void> setVolume(double v) async => volume = v;
  @override
  Future<void> stop() async => log.add('stop ${kind.name} $id');
  @override
  Future<void> pause() async => log.add('pause ${kind.name} $id');
  @override
  Future<void> resume() async => log.add('resume ${kind.name} $id');
}

Enemy _enemy(String id, {bool boss = false}) => Enemy(monsters[id]!, boss, 100, 10, 5, 1);

void main() {
  late List<String> log;
  late List<_FakeVoice> voices;
  late DateTime now;
  late GameAudio a;
  late List<(int, void Function())> later;

  setUp(() {
    log = [];
    voices = [];
    later = [];
    now = DateTime(2026, 1, 1);
    a = GameAudio(voices: (k) {
      final v = _FakeVoice(k, log);
      voices.add(v);
      return v;
    }, clock: () => now, later: (ms, f) => later.add((ms, f)))
      ..unlocked = true;
  });

  List<String> sfxPlays() => log.where((l) => l.startsWith('play sfx')).map((l) => l.split(' ').last).toList();
  List<String> stingers() => log.where((l) => l.startsWith('play oneShot')).map((l) => l.split(' ').last).toList();

  /// Runs the delayed sounds (art impacts, pickups) as if their time had come.
  void runLater() {
    final due = List.of(later);
    later.clear();
    for (final (ms, f) in due) {
      now = now.add(Duration(milliseconds: ms));
      f();
    }
  }

  void wait(int ms) => now = now.add(Duration(milliseconds: ms));

  group('scenes', () {
    test('hub music is day or night by ground, with the ground bed', () {
      final s = AudioScene.of('hub', ground: 'moonlit_lake_pavilion');
      expect(s.music, 'mus_hub_night');
      expect(s.bed, 'amb_lake_night');
      expect(AudioScene.of('hub', ground: 'bamboo_hermitage').music, 'mus_hub_day');
      expect(AudioScene.of('hub', ground: 'bamboo_hermitage').bed, 'amb_bamboo');
    });

    test('every ground and every combat map has an ambience bed', () {
      for (final g in grounds) {
        expect(AudioScene.of('hub', ground: g.id).bed, isNotNull, reason: g.id);
      }
      for (final m in maps) {
        expect(AudioScene.of('battle', map: m.n).bed, isNotNull, reason: m.id);
      }
    });

    test('battle picks boss and dungeon music and a lower map bed; the other scenes have music', () {
      expect(AudioScene.of('battle', map: 4).music, 'mus_battle');
      expect(AudioScene.of('battle', map: 4).bed, 'amb_fire');
      expect(AudioScene.of('battle', map: 4).bedGain, lessThan(1));
      expect(AudioScene.of('battle', map: 4, boss: true).music, 'mus_boss');
      expect(AudioScene.of('battle', dungeon: true).music, 'mus_dungeon');
      expect(AudioScene.of('map').music, 'mus_map');
      expect(AudioScene.of('title').music, 'mus_title');
      expect(AudioScene.of('tower').music, 'mus_dungeon');
      expect(AudioScene.of('tribulation').music, 'mus_tribulation');
      expect(AudioScene.of('tribulation').bed, 'amb_storm');
    });

    test('the breakthrough run (F09) has its own loop over the ground bed, kept low; it is bundled', () {
      final s = AudioScene.of('breakthrough', ground: 'moonlit_lake_pavilion');
      expect(s.music, 'mus_breakthrough');
      expect(s.bed, 'amb_lake_night');
      expect(s.bedGain, lessThan(1));
      expect(audioLengths['mus_breakthrough'], inInclusiveRange(30000, 60000), reason: 'a 30-60 s seamless loop');
    });

    test('the breakthrough loop crossfades in from the hub, and leaves quickly (1.2 s) when the run ends', () {
      final hub = AudioScene.of('hub', ground: 'humble_hut');
      a.setScene(hub);
      for (var i = 0; i < 60; i++) {
        a.tick(0.05);
      }
      a.setScene(AudioScene.of('breakthrough', ground: 'humble_hut'));
      expect(a.musicPlaying, 'mus_breakthrough');
      for (var i = 0; i < 30; i++) {
        a.tick(0.05); // 1.5 s: the hub is still fading out (2 s)
      }
      expect(log, isNot(contains('stop loop mus_hub_day')));
      for (var i = 0; i < 20; i++) {
        a.tick(0.05);
      }
      expect(log, contains('stop loop mus_hub_day'));
      a.setScene(hub);
      expect(a.musicPlaying, 'mus_hub_day');
      for (var i = 0; i < 26; i++) {
        a.tick(0.05); // 1.3 s
      }
      expect(log, contains('stop loop mus_breakthrough'));
    });

    test('a scene change crossfades to the new track and stops the old one once silent', () {
      a.setScene(AudioScene.of('hub', ground: 'humble_hut'));
      expect(a.musicPlaying, 'mus_hub_day');
      a.setScene(AudioScene.of('battle', map: 1));
      expect(a.musicPlaying, 'mus_battle');
      expect(log.where((l) => l == 'stop loop mus_hub_day'), isEmpty); // still fading
      for (var i = 0; i < 100; i++) {
        a.tick(0.05);
      }
      expect(log, contains('stop loop mus_hub_day'));
      expect(log.where((l) => l == 'play loop mus_battle').length, 1);
    });

    test('nothing plays before the first tap, then the pending scene starts', () {
      final b = GameAudio(voices: (k) => _FakeVoice(k, log), clock: () => now, later: (ms, f) => later.add((ms, f)));
      b.setScene(AudioScene.of('hub', ground: 'humble_hut'));
      expect(log, isEmpty);
      b.sfx('ui_tap');
      b.forHit({'byPlayer': true, 'art': 'vine_bind', 'amount': 5.0});
      expect(log.where((l) => l.startsWith('play sfx')), isEmpty);
      expect(later, isEmpty, reason: 'no delayed sound is scheduled while silent');
    });

    test('suspend pauses the beds; resume picks them up again', () {
      a.setScene(AudioScene.of('hub', ground: 'humble_hut'));
      a.suspend();
      expect(log, containsAll(['pause loop mus_hub_day', 'pause loop amb_village']));
      a.sfx('ui_tap');
      expect(sfxPlays(), isEmpty);
      a.resumeAll();
      expect(log, contains('resume loop mus_hub_day'));
    });
  });

  group('voices', () {
    test('sounds ring side by side without stopping each other', () {
      a.sfx('ui_tap');
      a.sfx('ui_claim');
      a.sfx('prg_level');
      expect(sfxPlays(), ['ui_tap', 'ui_claim', 'prg_level']);
      expect(log.where((l) => l.startsWith('stop sfx')), isEmpty);
      expect(a.ringing, 3);
    });

    test('at most 4 voices: a lower-priority sound is dropped, a higher one takes the weakest voice', () {
      a.sfx('prg_level');
      a.sfx('loot_earth');
      a.sfx('ui_claim');
      a.sfx('ui_open');
      expect(a.ringing, GameAudio.maxVoices);
      a.sfx('ui_tab'); // same priority as the weakest: dropped
      expect(sfxPlays(), isNot(contains('ui_tab')));
      a.sfx('loot_heaven'); // outranks a UI sound: replaces it
      expect(sfxPlays().last, 'loot_heaven');
      expect(log.where((l) => l.startsWith('stop sfx ui_')).length, 1);
      expect(a.ringing, GameAudio.maxVoices);
    });

    test('a tap is never lost in a fight: it takes a voice from a plain hit', () {
      for (final id in ['hero_hit_1', 'enemy_hit_1', 'hero_hit_2', 'enemy_hit_2']) {
        a.sfx(id);
      }
      expect(a.ringing, GameAudio.maxVoices);
      a.sfx('ui_tap');
      expect(sfxPlays().last, 'ui_tap');
    });

    test('voices free up once their sound has ended', () {
      for (final id in ['prg_level', 'loot_earth', 'ui_claim', 'ui_open']) {
        a.sfx(id);
      }
      wait(3000);
      expect(a.ringing, 0);
      a.sfx('ui_tab');
      expect(sfxPlays().last, 'ui_tab');
    });

    test('the same sound repeats no faster than its gap', () {
      a.forTap();
      a.forTap();
      expect(sfxPlays().length, 1);
      wait(150);
      a.forTap();
      expect(sfxPlays().length, 2);
    });

    test('every new id is bundled, and the toast ids exist', () {
      for (final id in ['ui_stamp', 'gain_arrive', 'ui_confirm', 'ui_page', 'ui_appear', 'ui_unlock', 'ui_tick',
        for (var i = 1; i <= 3; i++) ...['hero_hit_$i', 'enemy_hit_$i']]) {
        a.sfx(id);
        expect(sfxPlays().last, id);
        wait(3000);
      }
    });
  });

  group('every hit sounds', () {
    test('each hero hit and each enemy hit plays, the hero in three variants in turn, the enemy in its own', () {
      for (var i = 0; i < 6; i++) {
        a.forHit({'byPlayer': true, 'amount': 10.0});
        wait(400);
      }
      expect(sfxPlays(), ['hero_hit_1', 'hero_hit_2', 'hero_hit_3', 'hero_hit_1', 'hero_hit_2', 'hero_hit_3']);
      log.clear();
      for (var i = 0; i < 4; i++) {
        a.forHit({'byPlayer': false, 'amount': 10.0});
        wait(400);
      }
      expect(sfxPlays(), ['enemy_hit_1', 'enemy_hit_2', 'enemy_hit_3', 'enemy_hit_1']);
    });

    test('crits, misses and dodges each have their own sound', () {
      a.forHit({'byPlayer': true, 'amount': 30.0, 'crit': true});
      wait(400);
      a.forHit({'byPlayer': true, 'amount': 0.0, 'miss': true});
      wait(400);
      a.forHit({'byPlayer': false, 'amount': 0.0, 'dodged': true});
      expect(sfxPlays(), ['hit_crit', 'miss', 'dodge']);
    });

    test('a burst of hits in one instant is thinned to one per side, never silenced', () {
      for (var i = 0; i < 10; i++) {
        a.forHit({'byPlayer': true, 'amount': 1.0});
        a.forHit({'byPlayer': false, 'amount': 1.0});
      }
      expect(sfxPlays(), ['hero_hit_1', 'enemy_hit_1']);
    });

    test('fast combat widens the cooldown and lowers the level, but both sides still sound', () {
      final played = <String>[];
      for (var i = 0; i < 20; i++) {
        a.forHit({'byPlayer': true, 'amount': 1.0}, fast: true);
        a.forHit({'byPlayer': false, 'amount': 1.0}, fast: true);
        wait(100);
      }
      played.addAll(sfxPlays());
      final hero = played.where((s) => s.startsWith('hero_hit')).length;
      final enemy = played.where((s) => s.startsWith('enemy_hit')).length;
      expect(hero, inInclusiveRange(4, 7)); // ~ one per 330 ms over 2 s
      expect(enemy, inInclusiveRange(4, 6)); // ~ one per 420 ms
      expect(voices.where((v) => v.kind == VoiceKind.sfx && v.id != null).every((v) => v.volume < .85 * .31), isTrue);
    });

    test('an art plays its element cast at once and its impact when the recipe lands, then the status', () {
      a.forHit({'byPlayer': true, 'art': 'vine_bind', 'amount': 12.0, 'status': 'root'});
      expect(sfxPlays(), ['cast_wood']);
      expect(later.map((l) => l.$1), [GameAudio.artHitAt['vine_bind'], GameAudio.artHitAt['vine_bind']! + 120]);
      runLater();
      expect(sfxPlays(), ['cast_wood', 'hit_wood']); // Root's creak is the impact itself: not played twice
      log.clear();
      wait(1000);
      a.forHit({'byPlayer': true, 'art': 'flame_palm', 'amount': 12.0, 'status': 'burn'});
      runLater();
      expect(sfxPlays(), ['cast_fire', 'hit_fire', 'st_burn']);
      log.clear();
      wait(1000);
      a.forHit({'byPlayer': true, 'art': 'verdant_heal', 'amount': 0.0, 'support': 'heal'});
      runLater();
      expect(sfxPlays(), ['cast_wood', 'heal']);
    });
  });

  group('kills and spawns', () {
    test('an enemy steps in softly; a boss roars, a human boss with a war cry', () {
      a.forSpawn(_enemy('wild_boar'));
      a.forSpawn(_enemy('viper_king', boss: true));
      a.forSpawn(_enemy('chief_zhao', boss: true));
      expect(sfxPlays(), ['enemy_spawn', 'boss_roar_beast', 'boss_roar_human']);
    });

    test('a kill falls, then one pickup: common loot clinks, rarer loot chimes, stones alone tink', () {
      a.forKill({'enemy': _enemy('wild_boar'), 'stones': 3.0, 'loot': [{'r': 0}]});
      runLater();
      expect(sfxPlays(), ['enemy_death', 'loot_common']);
      wait(2000);
      a.forKill({'enemy': _enemy('bamboo_rats'), 'stones': 3.0, 'loot': [{'r': 0}, {'r': 2}]});
      runLater();
      expect(sfxPlays().sublist(2), ['swarm_death', 'loot_earth']);
      wait(2000);
      a.forKill({'enemy': _enemy('wild_boar'), 'stones': 3.0, 'loot': const <Map<String, dynamic>>[]}, fast: true);
      runLater();
      expect(sfxPlays().sublist(4), ['enemy_death', 'gain_arrive']);
    });

    test('an Immortal drop rings the rare-drop stinger', () {
      a.forKill({'enemy': _enemy('wild_boar'), 'stones': 0.0, 'loot': [{'r': 4}]});
      expect(stingers(), ['stg_rare_drop']);
    });
  });

  group('every other event', () {
    test('every event the sim emits has a sound', () {
      final emitted = <String>{};
      for (final f in Directory('lib/core').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
        emitted.addAll(RegExp(r"emit\('([a-zA-Z0-9_]+)'").allMatches(f.readAsStringSync()).map((m) => m[1]!));
      }
      expect(emitted.length, greaterThan(100));
      const routed = {'hit', 'kill', 'spawn', 'notice', 'tapGained'}; // forHit, forKill, forSpawn, forNotice, forTap
      final silent = <String>[];
      for (final type in emitted.difference(routed)) {
        final before = a.requests;
        a.forEvent(type, {});
        if (a.requests == before) silent.add(type);
      }
      expect(silent, isEmpty);
    });

    test('big moments are stingers; the rest are soft one-shots', () {
      a.forEvent('realmUp', {});
      a.forEvent('equip', {});
      a.forEvent('brewed', {});
      a.forEvent('enhance', {'ok': false});
      expect(stingers(), ['stg_realm']);
      expect(sfxPlays(), ['ui_equip', 'alc_success', 'forge_fail']);
    });

    test('modals sound as they open and close; cards with their own moment stay quiet', () {
      a.forModal('F03', true);
      wait(200);
      a.forModal('F03', false);
      a.forModal('F06', true);
      wait(300);
      a.forModal('tip', true);
      expect(sfxPlays(), ['ui_open', 'ui_close', 'ui_appear']);
    });

    test('a notice merges with the seal-stamp toast; lifeToast info stays with its action sound', () {
      a.forNotice('resume');
      wait(2000);
      a.forNotice('loot');
      wait(2000);
      a.forNotice('somethingNew');
      a.sfx('ui_stamp'); // the toast's own stamp in the same frame: merged
      a.forNotice('info');
      expect(sfxPlays(), ['ui_badge', 'loot_spirit', 'ui_stamp']);
    });
  });

  group('kit default sounds', () {
    late GameAudio k;
    setUp(() {
      k = a;
      KitSound.play = (id) => k.sfx(id);
      KitSound.count = () => k.requests;
    });
    tearDown(() {
      KitSound.play = null;
      KitSound.count = null;
    });

    Widget host(Widget child) => Directionality(textDirection: TextDirection.ltr, child: Center(child: child));

    testWidgets('a button with no sound of its own plays the soft tap', (tester) async {
      await tester.pumpWidget(host(Pressable(onTap: () {}, child: const SizedBox(width: 40, height: 40))));
      await tester.tap(find.byType(Pressable));
      await tester.pumpAndSettle();
      expect(sfxPlays(), ['ui_tap']);
    });

    testWidgets('a button that plays its own sound is not doubled', (tester) async {
      await tester.pumpWidget(host(Pressable(onTap: () => k.sfx('ui_error'), child: const SizedBox(width: 40, height: 40))));
      await tester.tap(find.byType(Pressable));
      await tester.pumpAndSettle();
      expect(sfxPlays(), ['ui_error']);
    });

    testWidgets('round back / close buttons sound like a panel closing; sound: null is silent', (tester) async {
      await tester.pumpWidget(host(Row(mainAxisSize: MainAxisSize.min, children: [
        Pressable(onTap: () {}, sound: 'ui_close', child: const SizedBox(width: 40, height: 40)),
        Pressable(onTap: () {}, sound: null, child: const SizedBox(width: 40, height: 40)),
      ])));
      await tester.tap(find.byType(Pressable).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Pressable).last);
      await tester.pumpAndSettle();
      expect(sfxPlays(), ['ui_close']);
    });
  });

  test('a stinger ducks the music and lets it back up after it ends', () {
    a.setScene(AudioScene.of('hub', ground: 'humble_hut'));
    for (var i = 0; i < 60; i++) {
      a.tick(0.05);
    }
    final music = voices.firstWhere((v) => v.id == 'mus_hub_day');
    final full = music.volume;
    a.stinger('stg_unlock');
    for (var i = 0; i < 10; i++) {
      a.tick(0.05);
    }
    expect(music.volume, closeTo(full * 0.55, 0.01));
    wait(7000);
    for (var i = 0; i < 40; i++) {
      a.tick(0.05);
    }
    expect(music.volume, closeTo(full, 0.01));
  });

  test('the boss entrance (stg_boss_intro) ducks the music to 20%; a skip fades it out and the music comes back', () {
    a.setScene(AudioScene.of('battle', map: 1));
    for (var i = 0; i < 60; i++) {
      a.tick(0.05);
    }
    final music = voices.firstWhere((v) => v.id == 'mus_battle');
    final full = music.volume;
    a.stinger('stg_boss_intro', duck: .2);
    expect(stingers(), ['stg_boss_intro']);
    for (var i = 0; i < 10; i++) {
      a.tick(0.05);
    }
    expect(music.volume, closeTo(full * 0.2, 0.01));
    a.cutStinger('stg_boss_intro');
    for (final (_, f) in later) {
      f();
    }
    expect(log.last, 'stop oneShot stg_boss_intro');
    for (var i = 0; i < 40; i++) {
      a.tick(0.05);
    }
    expect(music.volume, closeTo(full, 0.01));
  });
}
