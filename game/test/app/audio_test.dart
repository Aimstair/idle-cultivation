// The mixer (lib/app/audio.dart): scene -> music and bed, voices that ring side by side, priority
// dropping, the soft-and-sparse combat rules, and the stinger duck.

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/audio.dart';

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

class _Enemy {
  final bool boss;
  _Enemy(this.boss);
}

void main() {
  late List<String> log;
  late List<_FakeVoice> voices;
  late DateTime now;
  late GameAudio a;

  setUp(() {
    log = [];
    voices = [];
    now = DateTime(2026, 1, 1);
    a = GameAudio(voices: (k) {
      final v = _FakeVoice(k, log);
      voices.add(v);
      return v;
    }, clock: () => now)
      ..unlocked = true;
  });

  List<String> sfxPlays() => log.where((l) => l.startsWith('play sfx')).map((l) => l.split(' ').last).toList();

  group('scenes', () {
    test('hub music is day or night by ground, with the ground bed', () {
      final s = AudioScene.of('hub', ground: 'moonlit_lake_pavilion');
      expect(s.music, 'mus_hub_night');
      expect(s.bed, 'amb_lake_night');
      expect(AudioScene.of('hub', ground: 'bamboo_hermitage').music, 'mus_hub_day');
      expect(AudioScene.of('hub', ground: 'bamboo_hermitage').bed, 'amb_bamboo');
    });

    test('battle picks boss and dungeon music and a lower map bed', () {
      expect(AudioScene.of('battle', map: 4).music, 'mus_battle');
      expect(AudioScene.of('battle', map: 4).bed, 'amb_fire');
      expect(AudioScene.of('battle', map: 4).bedGain, lessThan(1));
      expect(AudioScene.of('battle', map: 4, boss: true).music, 'mus_boss');
      expect(AudioScene.of('battle', dungeon: true).music, 'mus_dungeon');
      expect(AudioScene.of('battle', map: 2).bed, isNull);
      expect(AudioScene.of('map').music, 'mus_map');
      expect(AudioScene.of('title').music, 'mus_title');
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
      final b = GameAudio(voices: (k) => _FakeVoice(k, log), clock: () => now);
      b.setScene(AudioScene.of('hub', ground: 'humble_hut'));
      expect(log, isEmpty);
      b.unlocked = false;
      b.sfx('ui_tap');
      expect(log, isEmpty);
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

    test('voices free up once their sound has ended', () {
      for (final id in ['prg_level', 'loot_earth', 'ui_claim', 'ui_open']) {
        a.sfx(id);
      }
      now = now.add(const Duration(seconds: 3));
      expect(a.ringing, 0);
      a.sfx('ui_tab');
      expect(sfxPlays().last, 'ui_tab');
    });

    test('the same sound repeats no faster than its gap', () {
      a.forTap();
      a.forTap();
      expect(sfxPlays().length, 1);
      now = now.add(const Duration(milliseconds: 150));
      a.forTap();
      expect(sfxPlays().length, 2);
    });
  });

  group('soft and sparse combat', () {
    test('one plain hero hit in three makes a sound; enemy hits one in four', () {
      for (var i = 0; i < 9; i++) {
        a.forHit({'byPlayer': true});
        now = now.add(const Duration(seconds: 1));
      }
      expect(sfxPlays().where((s) => s == 'atk_light').length, 3);
      for (var i = 0; i < 8; i++) {
        a.forHit({'byPlayer': false});
        now = now.add(const Duration(seconds: 1));
      }
      expect(sfxPlays().where((s) => s == 'hit_earth').length, 2);
    });

    test('a combat art plays only its cast sound', () {
      a.forHit({'byPlayer': true, 'art': 'vine_bind'});
      expect(sfxPlays(), ['cast_wood']);
    });

    test('common loot is silent; rarer loot chimes; fast mode keeps only rare loot', () {
      a.forKill({'enemy': _Enemy(false), 'loot': [{'r': 0}]});
      expect(sfxPlays(), ['enemy_death']);
      now = now.add(const Duration(seconds: 2));
      a.forKill({'enemy': _Enemy(false), 'loot': [{'r': 0}, {'r': 2}]});
      expect(sfxPlays().last, 'loot_earth');
      now = now.add(const Duration(seconds: 2));
      log.clear();
      a.forKill({'enemy': _Enemy(false), 'loot': [{'r': 1}]}, fast: true);
      expect(sfxPlays(), isEmpty);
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
    now = now.add(const Duration(seconds: 7));
    for (var i = 0; i < 40; i++) {
      a.tick(0.05);
    }
    expect(music.volume, closeTo(full, 0.01));
  });
}
