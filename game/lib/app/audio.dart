// Music (one looping track per scene), stingers (duck the music), and a small SFX pool with
// ±5% pitch-like variation via volume and a 4-voice limit (11-Audio §6).

import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';

/// M1 builds bundle OGG in assets/m1/audio/ (`build_assets.py --m1`, run with --dart-define=M1_ASSETS=true);
/// the M0 build keeps WAV in assets/audio/.
const _m1Assets = bool.fromEnvironment('M1_ASSETS');
String _src(String id) => _m1Assets ? 'm1/audio/$id.ogg' : 'audio/$id.wav';

class GameAudio {
  final _music = AudioPlayer();
  final _stinger = AudioPlayer();
  final List<AudioPlayer> _pool = List.generate(6, (_) => AudioPlayer());
  int _next = 0;
  String? _scene;
  bool unlocked = false;
  bool muted = false;
  double musicVol = 0.45, sfxVol = 0.8;
  final _rng = math.Random();
  final Map<String, DateTime> _lastPlayed = {};

  GameAudio() {
    _music.setReleaseMode(ReleaseMode.loop);
    for (final p in _pool) {
      p.setPlayerMode(PlayerMode.lowLatency);
    }
  }

  /// Browsers only allow sound after a user gesture; the first tap calls this.
  void unlock() {
    if (unlocked) return;
    unlocked = true;
    final s = _scene;
    _scene = null;
    if (s != null) setScene(s);
  }

  Future<void> setScene(String scene) async {
    if (_scene == scene) return;
    _scene = scene;
    if (!unlocked || muted) return;
    final track = scene == 'battle' ? 'mus_battle' : 'mus_hub_day';
    try {
      await _music.stop();
      await _music.setVolume(musicVol);
      await _music.play(AssetSource(_src(track)));
    } catch (_) {}
  }

  void toggleMute() {
    muted = !muted;
    if (muted) {
      _music.pause();
    } else if (unlocked) {
      final s = _scene;
      _scene = null;
      setScene(s ?? 'hub');
    }
  }

  /// Settings (F67): the music and effects volumes (0..1).
  void setVolumes({required double music, required double sfx}) {
    musicVol = music.clamp(0.0, 1.0);
    sfxVol = sfx.clamp(0.0, 1.0);
    if (unlocked && !muted) _music.setVolume(musicVol).catchError((_) {});
  }

  void sfx(String id, {double vol = 1.0, int minGapMs = 40}) {
    if (!unlocked || muted) return;
    final now = DateTime.now();
    final last = _lastPlayed[id];
    if (last != null && now.difference(last).inMilliseconds < minGapMs) return;
    _lastPlayed[id] = now;
    final p = _pool[_next];
    _next = (_next + 1) % _pool.length;
    final v = (sfxVol * vol * (0.9 + 0.1 * _rng.nextDouble())).clamp(0.0, 1.0);
    p.stop().then((_) => p.play(AssetSource(_src(id)), volume: v)).catchError((_) {});
  }

  void stinger(String id) {
    if (!unlocked || muted) return;
    _music.setVolume(musicVol * 0.6);
    _stinger.stop().then((_) => _stinger.play(AssetSource(_src(id)), volume: 0.9)).catchError((_) {});
    Future.delayed(const Duration(seconds: 4), () {
      if (!muted) _music.setVolume(musicVol);
    });
  }

  static const _hitByElement = {'vine_bind': 'hit_wood', 'flying_sword': 'hit_metal'};

  void forHit(Map<String, dynamic> d) {
    if (d['byPlayer'] == true) {
      final art = d['art'] as String?;
      if (art != null) {
        sfx(art == 'vine_bind' ? 'cast_wood' : 'cast_metal', vol: 0.7);
        sfx(_hitByElement[art] ?? 'hit_metal', vol: 0.9);
      } else if (d['crit'] == true) {
        sfx('hit_crit', vol: 0.9);
      } else {
        sfx('atk_light', vol: 0.55);
      }
    } else if (d['dodged'] == true) {
      sfx('miss', vol: 0.6);
    } else {
      sfx('hit_earth', vol: 0.45);
      if (d['poison'] == true) sfx('st_poison', vol: 0.6);
    }
  }

  void forKill(Map<String, dynamic> d) {
    final boss = (d['enemy'] as dynamic).boss as bool;
    sfx(boss ? 'boss_death' : 'enemy_death', vol: 0.8);
    final loot = (d['loot'] as List).cast<Map<String, dynamic>>();
    if (loot.isEmpty) return;
    final best = loot.map((l) => l['r'] as int).reduce(math.max);
    sfx(best >= 3 ? 'loot_heaven' : best == 2 ? 'loot_earth' : best == 1 ? 'loot_spirit' : 'loot_common', vol: 0.7);
  }

  void forNotice(String kind) {
    switch (kind) {
      case 'zone':
        sfx('ui_claim');
      case 'bossUnlocked':
        sfx('boss_roar_beast', vol: 0.7);
      case 'firstClear':
        stinger('stg_unlock');
      case 'injury':
      case 'defeat':
        sfx('prg_injury');
      case 'gift':
      case 'unlock':
        sfx('ui_claim');
      case 'bagFull':
        sfx('ui_error');
    }
  }
}
