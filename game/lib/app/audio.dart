// The mixer (11-Audio §6): music and ambience beds that crossfade per scene, stingers that duck the
// music, and an SFX pool where sounds ring out side by side (at most 4 voices, priority decides who
// is dropped). Every player mixes with the others: no audio focus is taken, so a new sound never
// pauses the music or another sound. Idle-game rule: soft and sparse; most combat hits stay silent.

import 'dart:async';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'audio_lengths.g.dart';

/// The audio ships as OGG Vorbis in assets/m1/audio/ (`py tool/build_assets.py`; gapless loops on Android).
String _src(String id) => 'm1/audio/$id.ogg';

/// One playback channel (an [AudioPlayer] in the app, a fake in tests).
abstract class Voice {
  Future<void> play(String id, {required double volume, double rate = 1});
  Future<void> setVolume(double v);
  Future<void> stop();
  Future<void> pause();
  Future<void> resume();
}

enum VoiceKind { loop, oneShot, sfx }

typedef VoiceFactory = Voice Function(VoiceKind kind);

/// Mix with others: no audio focus is requested, so a new sound never pauses the music or another
/// sound (Android's default focus "gain" pauses whatever played before). iOS: the ambient category.
final _mixContext = AudioContext(
  android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification, usageType: AndroidUsageType.game, audioFocus: AndroidAudioFocus.none),
  iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient, options: const {AVAudioSessionOptions.mixWithOthers}),
);

class _PlayerVoice implements Voice {
  final AudioPlayer p = AudioPlayer();
  final VoiceKind kind;
  _PlayerVoice(this.kind) {
    p.setAudioContext(_mixContext).catchError((_) {}); // set on every player: the global default only reaches later ones
    // No position stream: the default one asks the platform for the position on every frame while a player
    // plays, and a lowLatency (SoundPool) player never reports its end, so after a few minutes ~10 calls a
    // frame flooded the main thread until every sound stopped.
    p.positionUpdater = null;
    p.setReleaseMode(kind == VoiceKind.loop ? ReleaseMode.loop : ReleaseMode.stop).catchError((_) {});
    if (kind == VoiceKind.sfx) p.setPlayerMode(PlayerMode.lowLatency).catchError((_) {});
  }
  @override
  Future<void> play(String id, {required double volume, double rate = 1}) async {
    try {
      _sent = volume;
      await p.play(AssetSource(_src(id)), volume: volume);
      if (rate != 1) await p.setPlaybackRate(rate);
    } catch (_) {}
  }

  double _sent = -1;
  @override
  Future<void> setVolume(double v) async {
    if ((v - _sent).abs() < .002) return; // fades call this 20x a second: only real changes cross the channel
    _sent = v;
    await p.setVolume(v).catchError((_) {});
  }
  @override
  Future<void> stop() => p.stop().catchError((_) {});
  @override
  Future<void> pause() => p.pause().catchError((_) {});
  @override
  Future<void> resume() => p.resume().catchError((_) {});
}

/// What plays under a screen: a music loop and an optional ambience bed.
class AudioScene {
  final String music;
  final String? bed;
  final double bedGain;
  const AudioScene(this.music, [this.bed, this.bedGain = 1]);
  String get key => '$music|$bed|$bedGain';

  /// Grounds whose music is the night hub (11-Audio §2).
  static const nightGrounds = {'moonlit_lake_pavilion', 'yin_altar', 'observatory'};

  /// Ambience bed per Cultivation Ground (11-Audio §4).
  static const groundBeds = {
    'humble_hut': 'amb_village', 'village_courtyard': 'amb_village', 'pass_fort_drill_yard': 'amb_village',
    'bamboo_hermitage': 'amb_bamboo', 'moonlit_lake_pavilion': 'amb_lake_night', 'ember_hot_springs': 'amb_fire',
    'ruined_meditation_hall': 'amb_eerie', 'thunderstruck_summit': 'amb_storm', 'venom_steeped_pools': 'amb_marsh',
    'glacial_cave_of_stillness': 'amb_ice',
  };

  /// Ambience bed per combat map number (1-based; Bandit Pass has none).
  static const mapBeds = {1: 'amb_bamboo', 3: 'amb_lake_night', 4: 'amb_fire', 5: 'amb_eerie', 6: 'amb_storm', 7: 'amb_marsh', 8: 'amb_ice'};

  /// kind: hub | battle | map | title. Battle beds sit lower, under the busier battle music.
  static AudioScene of(String kind, {String? ground, int map = 0, bool boss = false, bool dungeon = false}) {
    switch (kind) {
      case 'title':
        return const AudioScene('mus_title');
      case 'map':
        return const AudioScene('mus_map');
      case 'battle':
        final music = dungeon ? 'mus_dungeon' : boss ? 'mus_boss' : 'mus_battle';
        return AudioScene(music, dungeon ? 'amb_eerie' : mapBeds[map], 0.6);
      default:
        return AudioScene(nightGrounds.contains(ground) ? 'mus_hub_night' : 'mus_hub_day', groundBeds[ground]);
    }
  }
}

/// Two loop players that crossfade into each other (music, ambience).
class _Deck {
  final List<Voice> v;
  final List<double> lvl = [0, 0], target = [0, 0];
  final List<String?> track = [null, null];
  final List<double> gain = [1, 1];
  int cur = 0;
  double fade;
  _Deck(this.v, this.fade);

  String? get playing => track[cur];

  void switchTo(String? id, double g) {
    if (id == track[cur]) {
      gain[cur] = g;
      return;
    }
    target[cur] = 0; // the old track fades out, then stops (tick)
    if (id == null) return;
    cur = 1 - cur;
    track[cur] = id;
    gain[cur] = g;
    lvl[cur] = 0;
    target[cur] = 1;
    v[cur].play(id, volume: 0);
  }
}

class GameAudio {
  GameAudio({VoiceFactory? voices, DateTime Function()? clock})
      : _make = voices ?? ((k) => _PlayerVoice(k)),
        _now = clock ?? DateTime.now;

  final VoiceFactory _make;
  final DateTime Function() _now;
  late final _Deck _music = _Deck([_make(VoiceKind.loop), _make(VoiceKind.loop)], 2.0);
  late final _Deck _amb = _Deck([_make(VoiceKind.loop), _make(VoiceKind.loop)], 3.0);
  late final List<Voice> _stingers = [_make(VoiceKind.oneShot), _make(VoiceKind.oneShot)];
  late final List<Voice> _pool = List.generate(8, (_) => _make(VoiceKind.sfx));
  late final List<DateTime> _busyUntil = List.filled(8, DateTime(0));
  late final List<int> _busyPrio = List.filled(8, 0);
  int _nextStinger = 0;

  AudioScene? _scene;
  bool unlocked = false;
  bool muted = false;
  bool _suspended = false;
  double musicVol = 0.42, sfxVol = 0.85, ambVol = 0.6;
  double _duck = 1, _duckTarget = 1;
  DateTime _duckUntil = DateTime(0);
  final _rng = math.Random();
  final Map<String, DateTime> _lastPlayed = {};
  Timer? _timer;

  /// Max SFX voices ringing at once (11-Audio §6).
  static const maxVoices = 4;

  /// Per-sound gain on top of the Effects slider: the calm mix (soft and sparse).
  static const mix = <String, double>{
    'tap_qi': .5, 'ui_tap': .5, 'ui_tab': .5, 'ui_toggle': .5, 'ui_open': .5, 'ui_close': .5, 'ui_back': .5,
    'ui_claim': .55, 'ui_error': .45, 'ui_equip': .55, 'ui_coin': .5, 'ui_jade': .5, 'ui_badge': .5,
    'atk_light': .3, 'atk_heavy': .35, 'miss': .25, 'dodge': .3, 'hit_crit': .4,
    'hit_wood': .4, 'hit_metal': .35, 'hit_water': .4, 'hit_fire': .4, 'hit_earth': .3,
    'cast_wood': .45, 'cast_metal': .4, 'cast_water': .45, 'cast_fire': .45, 'cast_earth': .45,
    'st_poison': .25, 'st_burn': .2, 'st_bleed': .25, 'st_freeze': .3, 'st_stun': .3,
    'enemy_death': .4, 'swarm_death': .35, 'boss_death': .6, 'boss_phase2': .55, 'boss_roar_beast': .5, 'boss_roar_human': .5,
    'loot_spirit': .4, 'loot_earth': .45, 'loot_heaven': .55, 'loot_immortal': .6,
    'prg_level': .45, 'prg_meditate_start': .4, 'prg_train_start': .45, 'prg_injury': .5,
  };

  /// Sounds not built yet play a stand-in.
  static const _alias = {'tap_qi': 'ui_tap'};

  // ------------------------------------------------------------------ lifecycle
  /// Browsers only allow sound after a user gesture; the first tap calls this.
  void unlock() {
    if (unlocked) return;
    unlocked = true;
    _restartScene();
  }

  bool get _live => unlocked && !muted && !_suspended;

  /// The app went to the background (or came back): nothing plays while away (11-Audio §6).
  void suspend() {
    if (_suspended) return;
    _suspended = true;
    for (final v in [..._music.v, ..._amb.v, ..._stingers]) {
      v.pause();
    }
    for (final v in _pool) {
      v.stop();
    }
  }

  void resumeAll() {
    if (!_suspended) return;
    _suspended = false;
    if (!unlocked || muted) return;
    for (final d in [_music, _amb]) {
      if (d.playing != null) d.v[d.cur].resume();
    }
    if (_pending) _apply();
  }

  void toggleMute() {
    muted = !muted;
    if (muted) {
      for (final v in [..._music.v, ..._amb.v, ..._stingers, ..._pool]) {
        v.stop();
      }
      _music.track.fillRange(0, 2, null);
      _amb.track.fillRange(0, 2, null);
    } else {
      _restartScene();
    }
  }

  void _restartScene() {
    if (_live) _apply();
  }

  /// Settings (F67): the Music, Effects and Ambience sliders (0..1, as stored in AppPrefs).
  void setVolumes({required double music, required double sfx, required double ambience}) {
    musicVol = (music * 0.6).clamp(0.0, 1.0);
    sfxVol = sfx.clamp(0.0, 1.0);
    ambVol = (ambience * 1.2).clamp(0.0, 1.0);
    _kick();
  }

  // ------------------------------------------------------------------ music and ambience
  /// The scene that should be playing; crossfades when it changes.
  void setScene(AudioScene scene) {
    if (_scene?.key == scene.key) return;
    _scene = scene;
    _pending = true;
    if (_live) _apply();
  }

  bool _pending = false;

  void _apply() {
    final s = _scene;
    _pending = false;
    if (s == null) return;
    _music.switchTo(s.music, 1);
    _amb.switchTo(s.bed, s.bedGain);
    _kick();
  }

  AudioScene? get scene => _scene;
  String? get musicPlaying => _music.playing;
  String? get bedPlaying => _amb.playing;

  void _kick() {
    _timer ??= Timer.periodic(const Duration(milliseconds: 50), (_) => tick(0.05));
  }

  /// Moves fades and the duck one step (public for tests).
  void tick(double dt) {
    var busy = false;
    final now = _now();
    if (_duckTarget < 1 && now.isAfter(_duckUntil)) _duckTarget = 1;
    if (_duck != _duckTarget) {
      final rate = _duckTarget < _duck ? dt / 0.3 : dt / 1.5;
      _duck = _duck < _duckTarget ? math.min(_duckTarget, _duck + rate) : math.max(_duckTarget, _duck - rate);
      busy = true;
    }
    busy = _step(_music, musicVol * _duck, dt) | busy;
    busy = _step(_amb, ambVol, dt) | busy;
    if (!busy && _duckTarget == 1) {
      _timer?.cancel();
      _timer = null;
    }
  }

  bool _step(_Deck d, double bus, double dt) {
    var moving = false;
    for (var i = 0; i < 2; i++) {
      if (d.track[i] == null) continue;
      final t = d.target[i];
      if (d.lvl[i] != t) {
        final step = dt / d.fade;
        d.lvl[i] = d.lvl[i] < t ? math.min(t, d.lvl[i] + step) : math.max(t, d.lvl[i] - step);
        moving = true;
      }
      // equal-power curve so a crossfade has no dip in the middle
      final shaped = math.sin(d.lvl[i] * math.pi / 2);
      if (!_suspended && !muted) d.v[i].setVolume((shaped * d.gain[i] * bus).clamp(0.0, 1.0));
      if (d.lvl[i] == 0 && t == 0) {
        d.v[i].stop();
        d.track[i] = null;
      }
    }
    return moving;
  }

  // ------------------------------------------------------------------ stingers
  /// A big-moment cue: the music dips to 55% while it plays and comes back gently.
  void stinger(String id) {
    if (!_live) return;
    final v = _stingers[_nextStinger];
    _nextStinger = (_nextStinger + 1) % _stingers.length;
    v.play(id, volume: (0.85 * math.max(sfxVol, 0.35)).clamp(0.0, 1.0));
    _duckTarget = 0.55;
    final len = audioLengths[id] ?? 4000;
    final until = _now().add(Duration(milliseconds: math.min(len, 6000)));
    if (until.isAfter(_duckUntil)) _duckUntil = until;
    _kick();
  }

  // ------------------------------------------------------------------ effects
  static int priorityOf(String id) {
    if (id.startsWith('tap_') || id.startsWith('ui_')) return 1;
    if (id.startsWith('atk_') || id.startsWith('hit_') || id.startsWith('st_') || id.startsWith('cast_') || id == 'miss' || id == 'dodge') {
      return 2;
    }
    if (id == 'enemy_death' || id == 'swarm_death') return 3;
    if (id.startsWith('loot_')) return 4;
    return 5;
  }

  /// Plays a sound beside whatever is ringing. When [maxVoices] are busy, the new sound replaces the
  /// lowest-priority one only if it matters more; otherwise it is dropped.
  void sfx(String id, {double vol = 1.0, int minGapMs = 60}) {
    if (!_live) return;
    if (!audioLengths.containsKey(id)) id = _alias[id] ?? id;
    final now = _now();
    final last = _lastPlayed[id];
    if (last != null && now.difference(last).inMilliseconds < minGapMs) return;
    final prio = priorityOf(id);
    final slot = _pickVoice(now, prio);
    if (slot < 0) return;
    _lastPlayed[id] = now;
    final stealing = now.isBefore(_busyUntil[slot]);
    final len = math.min(audioLengths[id] ?? 800, 2500);
    _busyUntil[slot] = now.add(Duration(milliseconds: len));
    _busyPrio[slot] = prio;
    final v = (sfxVol * vol * (mix[id] ?? .6) * (0.85 + 0.15 * _rng.nextDouble())).clamp(0.0, 1.0);
    final rate = prio <= 2 ? 0.95 + 0.1 * _rng.nextDouble() : 1.0; // ±5% pitch on repeated combat sounds
    final p = _pool[slot];
    if (stealing) p.stop();
    p.play(id, volume: v, rate: rate);
  }

  int _pickVoice(DateTime now, int prio) {
    var ringing = 0, free = -1, weakest = -1;
    for (var i = 0; i < _pool.length; i++) {
      if (now.isBefore(_busyUntil[i])) {
        ringing++;
        if (weakest < 0 || _busyPrio[i] < _busyPrio[weakest]) weakest = i;
      } else if (free < 0) {
        free = i;
      }
    }
    if (ringing < maxVoices && free >= 0) return free;
    if (weakest >= 0 && _busyPrio[weakest] < prio) return weakest;
    return -1;
  }

  /// Voices ringing right now (tests).
  int get ringing => _busyUntil.where((t) => _now().isBefore(t)).length;

  // ------------------------------------------------------------------ game events
  int _hitN = 0, _takenN = 0;
  DateTime _lastKill = DateTime(0);

  static const _castByArt = {'vine_bind': 'cast_wood', 'flying_sword': 'cast_metal'};

  /// Combat hits, soft and sparse: one in three of the hero's plain hits, one in four of the enemy's.
  void forHit(Map<String, dynamic> d) {
    if (d['byPlayer'] == true) {
      final art = d['art'] as String?;
      if (art != null) {
        sfx(_castByArt[art] ?? 'cast_metal', minGapMs: 400);
      } else if (d['crit'] == true) {
        sfx('hit_crit', minGapMs: 700);
      } else if (_hitN++ % 3 == 0) {
        sfx('atk_light', minGapMs: 250);
      }
    } else if (d['dodged'] == true) {
      sfx('miss', minGapMs: 800);
    } else if (_takenN++ % 4 == 0) {
      sfx('hit_earth', minGapMs: 500);
    }
  }

  /// A kill: a soft fall, quieter when kills come fast; loot chimes only above Common.
  void forKill(Map<String, dynamic> d, {bool fast = false}) {
    final boss = (d['enemy'] as dynamic).boss as bool;
    final now = _now();
    final quick = now.difference(_lastKill).inMilliseconds < 1500;
    _lastKill = now;
    if (boss) {
      sfx('boss_death');
    } else if (!fast) {
      sfx('enemy_death', vol: quick ? 0.6 : 1, minGapMs: 300);
    }
    final loot = (d['loot'] as List).cast<Map<String, dynamic>>();
    if (loot.isEmpty) return;
    final best = loot.map((l) => l['r'] as int).reduce(math.max);
    if (best <= 0 || (fast && best < 2)) return;
    sfx(best >= 3 ? 'loot_heaven' : best == 2 ? 'loot_earth' : 'loot_spirit', minGapMs: 600);
  }

  void forNotice(String kind) {
    switch (kind) {
      case 'zone':
      case 'gift':
      case 'unlock':
        sfx('ui_claim', minGapMs: 800);
      case 'bossUnlocked':
        sfx('boss_roar_beast');
      case 'firstClear':
        stinger('stg_unlock');
      case 'injury':
      case 'defeat':
        sfx('prg_injury', minGapMs: 2000);
      case 'bagFull':
        sfx('ui_error', minGapMs: 5000);
    }
  }

  /// A tap on the hero: a soft qi drop, never more than one every 120 ms.
  void forTap() => sfx('tap_qi', minGapMs: 120);
}
