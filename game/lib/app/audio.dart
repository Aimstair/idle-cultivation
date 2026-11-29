// The mixer (11-Audio §6): music and ambience beds that crossfade per scene, stingers that duck the
// music, and an SFX pool where sounds ring out side by side (at most 4 voices, priority decides who
// is dropped). Every player mixes with the others: no audio focus is taken, so a new sound never
// pauses the music or another sound.
//
// Idle-game rule (2026-10-25, user: "everything should have a sound effect"): every action, softly.
// Every hero and enemy attack, spawn, kill, unlock, panel, screen change and tap makes a sound, but the
// frequent ones sit low in the mix, rotate between variants, and thin out through cooldowns (per sound
// and per category) instead of falling silent. Fast combat (above 10x) widens the cooldowns.

import 'dart:async';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import '../core/data.dart';
import '../core/model.dart';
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

/// Runs [f] after [ms] (a Timer in the app; tests run it at once or collect it).
typedef Later = void Function(int ms, void Function() f);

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

  /// The breakthrough run's loop (F09, 11-Audio §2): intense, so it leaves quickly when the run ends.
  static const breakthroughMusic = 'mus_breakthrough';

  /// Grounds whose music is the night hub (11-Audio §2).
  static const nightGrounds = {'moonlit_lake_pavilion', 'yin_spirit_altar', 'starlight_observatory'};

  /// Ambience bed per Cultivation Ground (11-Audio §4).
  static const groundBeds = {
    'humble_hut': 'amb_village', 'village_courtyard': 'amb_village', 'pass_fort_drill_yard': 'amb_village',
    'bamboo_hermitage': 'amb_bamboo', 'moonlit_lake_pavilion': 'amb_lake_night', 'ember_hot_springs': 'amb_fire',
    'ruined_meditation_hall': 'amb_eerie', 'thunderstruck_summit': 'amb_storm', 'venom_steeped_pools': 'amb_marsh',
    'glacial_cave_of_stillness': 'amb_ice',
    // M2 grounds (11-Audio §3; Sunscorch Dunes, Tidal Reef and Demon-Slaying Wall share the nearest bed)
    'sunscorch_dunes': 'amb_fire', 'yin_spirit_altar': 'amb_eerie', 'tidal_reef_platform': 'amb_lake_night', 'cloud_sea_peak': 'amb_storm',
    'volcano_crater_forge': 'amb_fire', 'primal_spirit_spring': 'amb_bamboo', 'void_rift_edge': 'amb_eerie',
    'starlight_observatory': 'amb_lake_night', 'demon_slaying_wall': 'amb_fire',
  };

  /// Ambience bed per combat map number (1-based). Bandit Pass shares the drill yard's village bed.
  static const mapBeds = {1: 'amb_bamboo', 2: 'amb_village', 3: 'amb_lake_night', 4: 'amb_fire', 5: 'amb_eerie', 6: 'amb_storm', 7: 'amb_marsh',
    8: 'amb_ice', 9: 'amb_fire', 10: 'amb_eerie', 11: 'amb_lake_night', 12: 'amb_storm', 13: 'amb_fire', 14: 'amb_bamboo', 15: 'amb_eerie',
    16: 'amb_lake_night', 17: 'amb_fire'};

  /// kind: hub | battle | map | title | tower | tribulation | breakthrough. Battle beds sit lower, under
  /// the busier battle music. The breakthrough run (F09) drives its own war-drum loop over the ground's
  /// bed, kept low. Every other screen (menus, shop, bag...) keeps the scene of the current activity.
  static AudioScene of(String kind, {String? ground, int map = 0, bool boss = false, bool dungeon = false}) {
    switch (kind) {
      case 'title':
        return const AudioScene('mus_title');
      case 'map':
        return const AudioScene('mus_map');
      case 'tower':
        return const AudioScene('mus_dungeon', 'amb_eerie', 0.5);
      case 'tribulation':
        return const AudioScene('mus_tribulation', 'amb_storm', 0.7);
      case 'breakthrough':
        return AudioScene(breakthroughMusic, groundBeds[ground], 0.5);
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
  /// Each player's fade time (s): [fade], or a quicker [switchTo] `out` for the track leaving.
  late final List<double> fades = [fade, fade];
  _Deck(this.v, this.fade);

  String? get playing => track[cur];

  void switchTo(String? id, double g, {double? out}) {
    if (id == track[cur]) {
      gain[cur] = g;
      return;
    }
    target[cur] = 0; // the old track fades out, then stops (tick)
    fades[cur] = out ?? fade;
    if (id == null) return;
    cur = 1 - cur;
    track[cur] = id;
    gain[cur] = g;
    lvl[cur] = 0;
    target[cur] = 1;
    fades[cur] = fade;
    v[cur].play(id, volume: 0);
  }
}

class GameAudio {
  GameAudio({VoiceFactory? voices, DateTime Function()? clock, Later? later})
      : _make = voices ?? ((k) => _PlayerVoice(k)),
        _now = clock ?? DateTime.now,
        _later = later ?? ((ms, f) => Timer(Duration(milliseconds: ms), f));

  final VoiceFactory _make;
  final DateTime Function() _now;
  final Later _later;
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

  /// Sound requests so far (played or not). The kit's buttons compare it before and after a tap's
  /// callback: when the callback asked for no sound of its own, the button plays its default (KitSound).
  int requests = 0;

  /// Max SFX voices ringing at once (11-Audio §6).
  static const maxVoices = 4;

  /// Per-sound gain on top of the Effects slider: every action, softly. The most frequent sounds sit
  /// lowest (plain hits, ticks, gains); rare rewards ring louder.
  static const mix = <String, double>{
    // taps and panels
    'tap_qi': .5, 'ui_tap': .45, 'ui_tab': .45, 'ui_toggle': .45, 'ui_open': .4, 'ui_close': .4, 'ui_back': .45, 'ui_tick': .22,
    'ui_page': .3, 'ui_appear': .32, 'ui_confirm': .45, 'ui_stamp': .45, 'gain_arrive': .3, 'ui_unlock': .5,
    'ui_claim': .55, 'ui_error': .4, 'ui_equip': .5, 'ui_coin': .4, 'ui_jade': .45, 'ui_badge': .4, 'ui_purchase': .5,
    'ui_levelup_small': .45,
    // combat: plain hits lowest (they are the most heard), arts and crits a little above
    'hero_hit_1': .3, 'hero_hit_2': .3, 'hero_hit_3': .3, 'enemy_hit_1': .3, 'enemy_hit_2': .3, 'enemy_hit_3': .3,
    'atk_light': .28, 'atk_heavy': .32, 'miss': .24, 'dodge': .28, 'hit_crit': .4,
    'hit_wood': .34, 'hit_metal': .3, 'hit_water': .34, 'hit_fire': .34, 'hit_earth': .3,
    'cast_wood': .38, 'cast_metal': .35, 'cast_water': .38, 'cast_fire': .38, 'cast_earth': .38,
    'st_poison': .22, 'st_burn': .2, 'st_bleed': .22, 'st_freeze': .26, 'st_stun': .26,
    'shield_up': .35, 'shield_break': .38, 'heal': .38,
    'enemy_spawn': .28, 'enemy_death': .36, 'swarm_death': .32, 'boss_death': .6, 'boss_phase2': .5, 'boss_roar_beast': .45,
    'boss_roar_human': .45,
    'loot_common': .28, 'loot_spirit': .4, 'loot_earth': .45, 'loot_heaven': .55, 'loot_immortal': .6, 'chest_open': .45,
    // progression, crafting, pets, world
    'prg_level': .45, 'prg_meditate_start': .4, 'prg_train_start': .45, 'prg_injury': .45, 'prg_qi_full': .38,
    'prg_bt_charge': .4, 'prg_bt_flash': .45, 'prg_bt_release': .5, 'prg_fail_crack': .45, 'prg_rebirth_whoosh': .5,
    'alc_success': .45, 'alc_fail': .4, 'alc_bubble': .3, 'forge_hammer': .38, 'forge_success': .45, 'forge_fail': .38,
    'mine_pick': .34, 'harvest': .4, 'pet_cute': .38, 'pet_evolve': .5,
    'map_gong': .32, 'map_seal_slam': .45, 'trib_thunder_small': .45, 'trib_thunder_big': .55,
  };

  /// The shortest gap (ms) before the same sound may play again, when the caller gives none.
  static const gaps = <String, int>{
    'tap_qi': 120, 'ui_tick': 70, 'ui_page': 250, 'ui_appear': 250, 'ui_open': 120, 'ui_close': 120, 'ui_unlock': 400, 'ui_stamp': 150,
    'gain_arrive': 180, 'ui_coin': 120, 'ui_badge': 300, 'ui_claim': 300, 'ui_error': 150, 'ui_equip': 150,
  };

  /// Sounds not built yet play a stand-in.
  static const _alias = <String, String>{'tap_qi': 'ui_tap'};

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
    // the breakthrough loop leaves in 1.2 s, so the run's result (release, realm stinger) lands clean
    _music.switchTo(s.music, 1, out: _music.playing == AudioScene.breakthroughMusic ? 1.2 : null);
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
        final step = dt / d.fades[i];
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
  /// A big-moment cue: the music dips to [duck] (55%) while it plays and comes back gently. The boss
  /// entrance's war drums take the music lower (20%), so the drums carry the build.
  void stinger(String id, {double duck = 0.55}) {
    requests++;
    if (!_live) return;
    final i = _nextStinger;
    final v = _stingers[i];
    _nextStinger = (_nextStinger + 1) % _stingers.length;
    _stingerId[i] = id;
    v.play(id, volume: (0.85 * math.max(sfxVol, 0.35)).clamp(0.0, 1.0));
    _duckTarget = math.min(_duckTarget, duck);
    final len = audioLengths[id] ?? 4000;
    final until = _now().add(Duration(milliseconds: math.min(len, 6000)));
    if (until.isAfter(_duckUntil)) _duckUntil = until;
    _kick();
  }

  late final List<String?> _stingerId = List.filled(_stingers.length, null);

  /// Cuts a stinger short (a skipped boss entrance): a quick 250 ms fade, then it stops, and the music
  /// comes back up.
  void cutStinger(String id) {
    for (var i = 0; i < _stingers.length; i++) {
      if (_stingerId[i] != id) continue;
      _stingerId[i] = null;
      final v = _stingers[i];
      final from = (0.85 * math.max(sfxVol, 0.35)).clamp(0.0, 1.0);
      for (var k = 1; k <= 5; k++) {
        _later(k * 50, () => k == 5 ? v.stop() : v.setVolume(from * (1 - k / 5)));
      }
    }
    _duckUntil = _now().subtract(const Duration(milliseconds: 1));
    _kick();
  }

  // ------------------------------------------------------------------ effects
  static const _background = {'miss', 'dodge', 'ui_tick', 'gain_arrive', 'loot_common'};

  /// UI < hits < kills < loot < progression, except that the busiest combat sounds (plain hits,
  /// misses, status ticks, elemental impacts) rank under a tap, so a tap is never lost in a fight.
  static int priorityOf(String id) {
    if (id.startsWith('hero_hit') || id.startsWith('enemy_hit') || id.startsWith('atk_') || id.startsWith('st_') ||
        (id.startsWith('hit_') && id != 'hit_crit') || _background.contains(id)) {
      return 1;
    }
    if (id.startsWith('tap_') || id.startsWith('ui_') || id.startsWith('cast_') || id == 'hit_crit' || id == 'enemy_spawn') return 2;
    if (id == 'enemy_death' || id == 'swarm_death') return 3;
    if (id.startsWith('loot_')) return 4;
    return 5;
  }

  /// Plays a sound beside whatever is ringing. When [maxVoices] are busy, the new sound replaces the
  /// lowest-priority one only if it matters more; otherwise it is dropped.
  void sfx(String id, {double vol = 1.0, int? minGapMs}) {
    requests++;
    if (!_live) return;
    if (!audioLengths.containsKey(id)) id = _alias[id] ?? id;
    final now = _now();
    final last = _lastPlayed[id];
    if (last != null && now.difference(last).inMilliseconds < (minGapMs ?? gaps[id] ?? 60)) return;
    final prio = priorityOf(id);
    final slot = _pickVoice(now, prio);
    if (slot < 0) return;
    _lastPlayed[id] = now;
    final stealing = now.isBefore(_busyUntil[slot]);
    final len = math.min(audioLengths[id] ?? 800, 2500);
    _busyUntil[slot] = now.add(Duration(milliseconds: len));
    _busyPrio[slot] = prio;
    final v = (sfxVol * vol * (mix[id] ?? .5) * (0.85 + 0.15 * _rng.nextDouble())).clamp(0.0, 1.0);
    final rate = prio <= 2 ? 0.95 + 0.1 * _rng.nextDouble() : 1.0; // ±5% pitch on repeated sounds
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

  /// A category cooldown: true (and the clock restarts) when [key] last passed more than [ms] ago.
  bool _gate(String key, int ms) {
    final now = _now();
    final last = _lastPlayed['#$key'];
    if (last != null && now.difference(last).inMilliseconds < ms) return false;
    _lastPlayed['#$key'] = now;
    return true;
  }

  final Map<String, int> _rot = {};

  /// The next of [n] variants of [base] (`base_1`, `base_2`...), in turn, so no two hits in a row match.
  String variant(String base, int n) {
    final i = _rot[base] = ((_rot[base] ?? -1) + 1) % n;
    return '${base}_${i + 1}';
  }

  // ------------------------------------------------------------------ combat
  /// When an art's impact lands after its cast (ms, the `hitAt` of `art/vfx/recipes/<art>.json`).
  static const artHitAt = {
    'flying_sword': 340, 'golden_bell_guard': 360, 'lightning_spear': 320, 'vine_bind': 260, 'verdant_heal': 240, 'poison_mist': 520,
    'water_mirror_shield': 400, 'frost_needle': 340, 'flame_palm': 270, 'mountain_fist': 330, 'thousand_blades': 300, 'tidal_wave': 440,
  };

  static const _statusSfx = {
    'freeze': 'st_freeze', 'stun': 'st_stun', 'burn': 'st_burn', 'poison': 'st_poison', 'bleed': 'st_bleed', 'root': 'hit_wood',
    'slow': 'st_freeze', 'armorBreak': 'shield_break',
  };

  /// Every hit makes a sound (2026-10-25): the hero's plain hits rotate three soft swish-and-tap
  /// variants; the enemy's are lower and duller (three felt-drum thuds). Crits ring, misses whiff,
  /// dodges swish, an art plays its element's cast and, when it lands, its element's impact. The
  /// per-side cooldown thins a fast exchange (wider in [fast] mode) rather than silencing a side.
  void forHit(Map<String, dynamic> d, {bool fast = false}) {
    final k = fast ? 3 : 1;
    final vol = fast ? .7 : 1.0;
    final status = d['status'] as String?;
    if (d['byPlayer'] == true) {
      final art = d['art'] as String?;
      if (art != null) return _art(art, d, vol, k);
      if (d['miss'] == true || d['dodged'] == true) {
        if (_gate('heroMiss', 200 * k)) sfx('miss', vol: vol, minGapMs: 0);
      } else if (d['crit'] == true) {
        if (_gate('heroHit', 90 * k)) sfx('hit_crit', vol: vol, minGapMs: 0);
      } else if (_gate('heroHit', 110 * k)) {
        sfx(variant('hero_hit', 3), vol: vol, minGapMs: 0);
      }
      if (status != null) _status(status, 140, vol, k);
    } else {
      if (d['dodged'] == true) {
        if (_gate('enemyMiss', 200 * k)) sfx('dodge', vol: vol, minGapMs: 0);
        return;
      }
      if (_gate('enemyHit', 140 * k)) sfx(variant('enemy_hit', 3), vol: vol, minGapMs: 0);
      if (d['poison'] == true) _status('poison', 160, vol, k);
      if (status != null) _status(status, 160, vol, k);
    }
  }

  void _art(String art, Map<String, dynamic> d, double vol, int k) {
    final def = arts[art];
    final elem = def == null || def.element == Elem.none ? 'metal' : def.element.name;
    sfx('cast_$elem', vol: vol, minGapMs: 300 * k);
    final at = artHitAt[art] ?? 320;
    final support = d['support'] as String?;
    final status = d['status'] as String?;
    String? impact;
    if (support == 'heal') {
      impact = 'heal';
    } else if (support != null) {
      impact = 'shield_up';
    } else if (d['miss'] == true || d['dodged'] == true) {
      impact = 'miss';
    } else if ((d['amount'] as num? ?? 0) > 0) {
      impact = d['crit'] == true ? 'hit_crit' : 'hit_$elem';
    }
    if (impact != null) _sfxLater(at, impact, vol: vol, minGapMs: 150 * k);
    if (status != null) _status(status, at + 120, vol, k);
  }

  void _status(String status, int afterMs, double vol, int k) {
    final id = _statusSfx[status];
    if (id == null) return;
    _sfxLater(afterMs, id, vol: vol * .9, minGapMs: 600 * k);
  }

  /// [sfx] after [ms] (an art's impact lands after its cast). Nothing is scheduled while silent.
  void _sfxLater(int ms, String id, {double vol = 1, int? minGapMs}) {
    if (!_live) return;
    _later(ms, () => sfx(id, vol: vol, minGapMs: minGapMs));
  }

  static const _humanBosses = {'chief_zhao', 'fallen_elder'};

  /// An enemy steps in: a soft whoosh; a boss roars (a war cry for the human ones).
  void forSpawn(Enemy e, {bool fast = false}) {
    if (e.boss) {
      sfx(_humanBosses.contains(e.def.id) ? 'boss_roar_human' : 'boss_roar_beast', minGapMs: 3000);
    } else {
      sfx('enemy_spawn', vol: e.elite ? 1.3 : (fast ? .6 : 1), minGapMs: fast ? 1500 : 400);
    }
  }

  DateTime _lastKill = DateTime(0);

  /// A kill: a soft fall (a scatter for swarms), quieter when kills come fast; then one pickup sound,
  /// pitched by the best drop (Common loot clinks softly; stones alone give a small tink).
  void forKill(Map<String, dynamic> d, {bool fast = false}) {
    final e = d['enemy'] as Enemy;
    final now = _now();
    final quick = now.difference(_lastKill).inMilliseconds < 1500;
    _lastKill = now;
    if (e.boss) {
      sfx('boss_death');
    } else {
      sfx(e.def.archetype == 'Swarm' ? 'swarm_death' : 'enemy_death', vol: quick || fast ? .6 : 1, minGapMs: fast ? 600 : 250);
    }
    final loot = (d['loot'] as List).cast<Map<String, dynamic>>();
    final k = fast ? 3 : 1;
    if (loot.isEmpty) {
      if ((d['stones'] as num? ?? 0) > 0) _sfxLater(150, 'gain_arrive', vol: .7, minGapMs: 900 * k);
      return;
    }
    final best = loot.map((l) => l['r'] as int).reduce(math.max);
    final id = best >= 4 ? 'loot_immortal' : best == 3 ? 'loot_heaven' : best == 2 ? 'loot_earth' : best == 1 ? 'loot_spirit' : 'loot_common';
    _sfxLater(150, id, minGapMs: best == 0 ? 700 * k : 500);
    if (best >= 4) stinger('stg_rare_drop');
  }

  // ------------------------------------------------------------------ everything else
  /// Sim events that make one plain sound: (id, volume, gap ms).
  static const _eventSfx = <String, (String, double, int)>{
    'levelUp': ('prg_level', 1, 300), 'bodyUp': ('prg_level', 1, 300), 'phase2': ('boss_phase2', 1, 1000),
    'questDone': ('ui_claim', .6, 800), 'achievementDone': ('ui_claim', .6, 800), 'questClaimed': ('ui_claim', 1, 300), 'loginClaimed': ('ui_claim', 1, 300),
    'dailyAllDone': ('ui_unlock', 1, 1000), 'mailClaimed': ('ui_claim', 1, 300), 'mailRead': ('ui_open', .8, 200),
    'mailReceived': ('ui_badge', 1, 2000),
    'purchase': ('ui_purchase', 1, 500), 'entitlement': ('ui_purchase', 1, 500), 'pavilionBuy': ('ui_purchase', 1, 300), 'pavilionRefresh': ('ui_page', 1, 300),
    'eventShopBuy': ('ui_purchase', 1, 300), 'jadeSpent': ('ui_jade', 1, 300), 'jadeGranted': ('ui_jade', 1, 300),
    'adGranted': ('ui_claim', 1, 500), 'eventToken': ('gain_arrive', 1, 400), 'lanterns': ('gain_arrive', 1, 400),
    'equip': ('ui_equip', 1, 150), 'cosmeticEquipped': ('ui_equip', 1, 150), 'titleEquipped': ('ui_equip', 1, 150),
    'loadoutSwitched': ('ui_equip', 1, 150), 'loadoutSaved': ('ui_claim', 1, 150), // F30 Loadouts (sim/loadouts.dart)
    'method2': ('ui_equip', 1, 150), // the second cultivation-method slot (VB 1)
    'tribPhase': ('boss_phase2', 1, 800), // the Heart Demon Trial: one of its three bars breaks
    'cosmeticOwned': ('ui_unlock', 1, 500), 'titleEarned': ('ui_unlock', 1, 800), 'artLearned': ('ui_unlock', 1, 500),
    'methodLearned': ('ui_unlock', 1, 500), 'perkLearned': ('ui_unlock', 1, 500), 'autoBtOwned': ('ui_unlock', 1, 500),
    'nameTalismanBought': ('ui_confirm', .8, 400), 'renamed': ('ui_confirm', .8, 400), // F56 name sheet, F57 Name Talisman
    'autoSalvageUnlocked': ('ui_unlock', 1, 500), 'bagExpanded': ('ui_unlock', 1, 500), 'plotBought': ('ui_unlock', 1, 500),
    'soilUpgraded': ('ui_levelup_small', 1, 300), 'furnaceUp': ('ui_levelup_small', 1, 300), 'techLevel': ('ui_levelup_small', 1, 300),
    'masteryUp': ('ui_levelup_small', 1, 600), 'skillUp': ('ui_levelup_small', 1, 600), 'comprehension': ('ui_levelup_small', 1, 600),
    'petLevelUp': ('ui_levelup_small', 1, 300), 'manualCombined': ('ui_levelup_small', 1, 300), 'wheelMilestone': ('ui_unlock', 1, 500),
    'perkRespec': ('ui_toggle', 1, 200), 'petRole': ('ui_toggle', 1, 200), 'questRerolled': ('ui_toggle', 1, 200),
    'routineSaved': ('ui_confirm', 1, 300), 'routineStarted': ('ui_confirm', 1, 300), 'routineStep': ('ui_page', .8, 1500),
    'routineLoop': ('ui_badge', .8, 3000), 'routinePaused': ('ui_close', 1, 500), 'routineDone': ('ui_claim', .8, 1000),
    'jobQueued': ('ui_confirm', 1, 200), 'jobSet': ('ui_confirm', 1, 200), 'jobDone': ('ui_badge', 1, 1500),
    'workerIdle': ('ui_badge', .8, 3000), 'workerSpedUp': ('ui_jade', 1, 300),
    'brewed': ('alc_success', 1, 400), 'brewFailed': ('alc_fail', 1, 400), 'forged': ('forge_success', 1, 400),
    'cooked': ('cook_sizzle', .8, 1500), 'cookBurnt': ('alc_fail', .7, 1500), 'mealEaten': ('prg_qi_full', 1, 400), // v1.0 Cooking
    'reforge': ('forge_hammer', 1, 200), 'enhanceTransfer': ('forge_success', 1, 400), 'salvage': ('forge_fail', .8, 150),
    'salvagedPile': ('ui_coin', 1, 300), 'autoSalvaged': ('ui_coin', .7, 1500),
    'pillUsed': ('prg_qi_full', 1, 400), 'buffStarted': ('prg_qi_full', 1, 600), 'buffEnded': ('ui_badge', .7, 2000),
    'bathStarted': ('heal', 1, 500), 'bathEnded': ('ui_badge', .7, 2000), 'bloodBurst': ('prg_bt_flash', 1, 500),
    'injuryHealed': ('heal', 1, 500), 'refillDone': ('heal', .8, 1500), 'tribHeal': ('heal', 1, 500), 'mirrorPill': ('heal', .7, 500),
    'petCaptured': ('pet_cute', 1, 500), 'petGained': ('pet_cute', 1, 500), 'petFed': ('pet_cute', .7, 300),
    'petEvolved': ('pet_evolve', 1, 1000), 'eggIncubating': ('ui_confirm', 1, 300), 'eggHatched': ('pet_cute', 1, 500), 'petAssist': ('atk_light', .8, 700), 'petHit': ('atk_light', .6, 900),
    'planted': ('harvest', .7, 200), 'tended': ('harvest', .6, 200), 'fertilized': ('harvest', .6, 200), 'harvested': ('harvest', 1, 300),
    'wheelSpun': ('ui_claim', 1, 500), 'treasureMap': ('loot_earth', 1, 500), 'manual': ('loot_spirit', 1, 500),
    'shieldBroken': ('shield_break', 1, 400), 'interrupt': ('hit_crit', 1, 400), 'enrage': ('boss_phase2', 1, 1500),
    'bossChannel': ('prg_bt_charge', 1, 1000), 'bossRespawned': ('enemy_spawn', 1, 1000), 'zoneCleared': ('ui_claim', 1, 800),
    'zoneReset': ('prg_injury', 1, 2000), 'bossLost': ('prg_injury', 1, 2000), 'retreat': ('dodge', 1, 1000),
    'fallback': ('ui_back', 1, 1000), 'travel': ('ui_page', 1, 500), 'mapUnlocked': ('ui_unlock', 1, 800), 'firstClear': ('ui_unlock', 1, 800),
    'bossUnlocked': ('boss_roar_beast', 1, 2000),
    'unlocked': ('ui_unlock', 1, 600), 'dungeonEntry': ('ui_jade', 1, 300), 'dungeonStart': ('map_gong', 1, 3000),
    'dungeonWave': ('ui_appear', 1, 600), 'dungeonFork': ('ui_appear', 1, 600), 'dungeonPath': ('ui_tap', .8, 400), 'tribulationPending': ('trib_thunder_small', .7, 5000), 'tribStart': ('trib_thunder_small', 1, 1000),
    'btStart': ('prg_bt_charge', 1, 500), 'btNode': ('prg_level', .55, 150), // the breakthrough run (F09)
    'tribPostponed': ('ui_close', 1, 500), 'eventEnded': ('ui_badge', 1, 2000), 'rebirth': ('prg_rebirth_whoosh', 1, 2000),
    'groundUpkeepUnpaid': ('ui_error', .7, 5000), // an SF+ ground's upkeep could not be paid: moved to a free ground
  };

  /// Sim events that open a big moment: a stinger that ducks the music.
  static const _eventStinger = {
    'realmUp': 'stg_realm', 'bodyStageUp': 'stg_breakthrough', 'btFail': 'stg_fail', 'bossDefeated': 'stg_boss_win',
    'groundUnlocked': 'stg_unlock', 'tribulationWon': 'stg_trib_win', 'tribulationLost': 'stg_trib_lose', 'legendary': 'stg_rare_drop',
  };

  /// The sound of any sim event other than hits, kills, spawns, notices and hero taps.
  void forEvent(String type, Map<String, dynamic> d, {bool fast = false}) {
    final st = _eventStinger[type];
    if (st != null) {
      if (type == 'legendary') sfx('loot_immortal');
      return stinger(st);
    }
    switch (type) {
      case 'enhance':
        return sfx(d['ok'] == true ? 'forge_hammer' : 'forge_fail', minGapMs: 120);
      case 'dungeonEnd':
        final won = _won(d['result']);
        return won ? sfx('chest_open', minGapMs: 1000) : sfx('prg_injury', minGapMs: 1000);
      case 'towerEnd':
        return sfx((d['cleared'] as num? ?? 0) > 0 ? 'chest_open' : 'prg_injury', minGapMs: 800);
      case 'tribStart': // the Heart Demon Trial has no lightning: its mirror steps out
        if (d['mirror'] == true) return sfx('boss_phase2', minGapMs: 1000);
      case 'tribStrike':
        final last = d['n'] == d['of'];
        return sfx(last ? 'trib_thunder_big' : 'trib_thunder_small', minGapMs: 300);
      case 'bossSkill':
        final name = d['name'] as String?;
        return sfx(switch (name) {
          'Summon' || 'Bloom' || 'Mirror Images' => 'enemy_spawn',
          'Emerge' => 'hit_water',
          'Burst' || 'Spore Cloud' => 'st_poison',
          'Teleport' => 'ui_appear',
          _ => 'atk_heavy',
        }, minGapMs: 600);
      case 'btEnd': // success: the release; a fail has its btFail stinger; a cancel closes softly
        final r = d['result'];
        if (r == 'cancel') return sfx('ui_close', minGapMs: 500);
        if (r == 'failPool' || r == 'failRoll') return;
        return sfx('prg_bt_release', minGapMs: 500);
      case 'dungeonWave':
        final kind = d['kind'] as String?;
        if (kind != null && kind != 'wave') return sfx('boss_roar_beast', vol: .7, minGapMs: 2000);
      case 'gatherRare': // a pearl reeled in, a rare herb under the bark (v1.0 Fishing / Woodcutting)
        return sfx(d['skill'] == 'fishing' ? 'fish_reel' : d['skill'] == 'woodcutting' ? 'wood_chop' : 'mine_pick', minGapMs: 800);
      case 'jobSet': // putting a worker on a gathering node or the stove sounds like the work itself
        final s = switch (d['skill']) { 'fishing' => 'fish_cast', 'woodcutting' => 'wood_chop', 'cooking' => 'cook_sizzle', _ => null };
        if (s != null) return sfx(s, vol: .8, minGapMs: 200);
    }
    final e = _eventSfx[type];
    if (e == null) return;
    sfx(e.$1, vol: e.$2 * (fast ? .7 : 1), minGapMs: e.$3 * (fast ? 2 : 1));
  }

  static bool _won(Object? result) {
    try {
      return (result as dynamic).won == true;
    } catch (_) {
      return false;
    }
  }

  /// A notice also shows as a toast (F71); its sound by kind.
  void forNotice(String kind) {
    switch (kind) {
      case 'zone':
      case 'gift':
        sfx('ui_claim', minGapMs: 800);
      case 'unlock':
        sfx('ui_unlock', minGapMs: 800);
      case 'bossUnlocked':
        sfx('boss_roar_beast', minGapMs: 2000);
      case 'firstClear':
        stinger('stg_unlock');
      case 'injury':
      case 'defeat':
        sfx('prg_injury', minGapMs: 2000);
      case 'bagFull':
        sfx('ui_error', minGapMs: 5000);
      case 'loot':
        sfx('loot_spirit', minGapMs: 600);
      case 'towerChest':
        sfx('chest_open', minGapMs: 1000);
      case 'heal':
        sfx('heal', minGapMs: 1500);
      case 'pet':
        sfx('pet_cute', minGapMs: 800);
      case 'petEvolved':
        sfx('pet_evolve', minGapMs: 1000);
      case 'tribulation':
        sfx('trib_thunder_small', vol: .7, minGapMs: 5000);
      case 'fallback':
        sfx('ui_back', minGapMs: 1000);
      case 'btFail': // the stinger of the btFail event speaks for it
        return;
      case 'claim' || 'harvest': // gains only, no strip: their own event sound plays, then gain_arrive
        return;
      case 'forge':
        sfx('forge_hammer', minGapMs: 800);
      case 'levelUp': // Rebirth's "Life n begins"
        sfx('prg_level', minGapMs: 800);
      case 'resume' || 'event' || 'fieldsReady' || 'workerIdle':
        sfx('ui_badge', vol: .8, minGapMs: 1500);
      case 'info': // lifeToast: the action that raised it plays its own sound (ui_confirm / ui_error)
        return;
      default: // the rest: the toast's seal lands (the same id the F71A seal-stamp toast plays, so the two merge)
        sfx('ui_stamp', vol: .8);
    }
  }

  /// A queued modal opens or closes (ui/modals/modal_queue.dart). The cards that open with their own
  /// event sound (realm, unlock, ground, tribulation) stay quiet here; tips appear with a breath.
  void forModal(String board, bool opened) {
    if (!opened) return sfx('ui_close');
    if (board == 'tip') return sfx('ui_appear', vol: .8);
    if (const {'F06', 'F69', 'F70', 'F21', 'F22'}.contains(board)) return;
    sfx('ui_open');
  }

  /// A full-screen view changed (route): one soft breath of paper.
  void forRoute() => sfx('ui_page', minGapMs: 250);

  /// A tap on the hero: a soft qi drop, never more than one every 120 ms. The hero tap widget asks for
  /// tap_qi itself too (play_common.dart, so a tap that gains nothing still drips); the gap merges the two.
  void forTap() => sfx('tap_qi');
}
