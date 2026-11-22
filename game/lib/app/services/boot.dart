// The launch (F00, design/screens/F00_Launch.dc.html): what the loading screen waits for and preloads.
//
// Progress is real work, in order:
//   1 save   (20%)  the save and device settings: GameController.init (AppPrefs.load, SaveStore,
//                   offline return), started by the app before the first frame (main.dart)
//   2 scene  (30%)  the asset manifest, then the launch screen's own art: the player's Meditation Site,
//                   the hero's meditate sprite (realm robe and dye), the qi rays/rings/glow and panel kit
//   3 screen (35%)  only what the FIRST screen draws: the Hub/Train ground and hero pose, the portrait,
//                   the Hub kit (top bar, rails, tiles); or the opening cutscene's first frame on a
//                   fresh install
//   4 sound  (15%)  the fonts, the first music track and bed of that screen and a few common SFX
// Everything else keeps loading lazily as before. On the web a required image that fails sets
// [failed] ("Can't reach the sect" + Retry); on a phone the art is in the APK, so a miss never blocks.

import 'dart:async';
import 'package:audioplayers/audioplayers.dart' show AudioCache;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../core/data.dart' show ContentText;
import '../../core/model.dart';
import '../../core/sim.dart';
import '../audio.dart' show AudioScene;
import '../controller.dart';
import '../env.dart';
import '../ui/kit/kit.dart';
import '../ui/vm/hero_look.dart';
import 'prefs.dart';

enum BootStep { save, scene, screen, sound, done }

/// One preload: an image, a font or a sound, and its share of the bar.
class _Job {
  final String key;
  final double weight;
  final bool required;
  final Future<bool> Function(BuildContext context) run;
  _Job(this.key, this.weight, this.run, {this.required = true});
}

class Boot extends ChangeNotifier {
  /// GameController.init, started by the app (main.dart) so the save loads while the splash shows.
  static Future<void>? init;

  /// The launch route (router/routes.dart).
  static const route = '/launch';

  /// The app opens on the launch screen, except for dev board states (`?board=` / `?demo=`), which open
  /// their screen at once; `?board=F00`, `F00A` (splash), `F00B` (loading), `F00C` (ready) show it frozen.
  static bool get showLaunch {
    if (!Env.current.debugTools) return true;
    final q = Uri.base.queryParameters;
    return board != null || (q['demo'] == null && q['board'] == null);
  }

  /// The frozen launch frame of a dev board state: 1 splash, 2 loading, 3 ready (null = live).
  static int? get board {
    if (!Env.current.debugTools) return null;
    return const {'F00': 2, 'F00A': 1, 'F00B': 2, 'F00C': 3}[Uri.base.queryParameters['board']?.toUpperCase()];
  }

  /// Whether the "tap to enter" frame shows: always on the web (the tap unlocks sound), and on the first
  /// launch after install; returning phone players fade straight into the game.
  static bool wantsReady({required bool web, required bool launchedBefore}) => web || !launchedBefore;

  /// Where the launch leads: the opening cutscene on a fresh install (GameController.init sets it), a dev
  /// state's screen, else the Hub.
  static String destination(GameController g) => g.initialRoute ?? '/';

  final GameController g;
  Boot(this.g);

  /// 0..1 of the real work done.
  double progress = 0;
  BootStep step = BootStep.save;
  /// The launch screen's own art is decoded: the loading frame can show.
  bool sceneReady = false;
  bool done = false, failed = false, slow = false;

  Timer? _slowTimer;
  bool _disposed = false;

  void _set(void Function() f) {
    if (_disposed) return;
    f();
    notifyListeners();
  }

  /// Runs the whole launch; [context] is the launch screen's (image configuration, mounted checks).
  Future<void> run(BuildContext context) async {
    _slowTimer = Timer(const Duration(seconds: 12), () {
      if (!done && !failed) _set(() => slow = true);
    });
    try {
      await (init ?? Future<void>.value());
    } catch (_) {
      // the controller reports storage problems itself (storageError); the game can still start
    }
    _set(() {
      progress = .2;
      step = BootStep.scene;
    });
    if (!context.mounted) return;
    final manifest = await _manifest();
    if (manifest == null && kIsWeb) return _set(() => failed = true);
    if (!context.mounted) return;
    await _runAll(context, _sceneJobs(manifest), .3);
    if (!context.mounted || failed) return;
    _set(() {
      sceneReady = true;
      step = BootStep.screen;
    });
    await _runAll(context, _screenJobs(manifest), .35);
    if (!context.mounted || failed) return;
    _set(() => step = BootStep.sound);
    await _runAll(context, _soundJobs(), .15);
    if (!context.mounted || failed) return;
    _finish();
  }

  /// The Retry button: runs the launch again; what already loaded comes straight from the image cache.
  Future<void> retry(BuildContext context) {
    _slowTimer?.cancel();
    _set(() {
      failed = false;
      slow = false;
      progress = 0;
      step = BootStep.save;
    });
    return run(context);
  }

  void _finish() {
    _slowTimer?.cancel();
    _set(() {
      progress = 1;
      step = BootStep.done;
      done = true;
      slow = false;
    });
  }

  /// Runs [jobs] side by side; each adds its weight (scaled to [share] of the bar) when it ends.
  Future<void> _runAll(BuildContext context, List<_Job> jobs, double share) async {
    if (jobs.isEmpty) {
      _set(() => progress += share);
      return;
    }
    final total = jobs.fold<double>(0, (a, j) => a + j.weight);
    await Future.wait(jobs.map((j) async {
      bool ok;
      try {
        ok = context.mounted ? await j.run(context) : true;
      } catch (_) {
        ok = false;
      }
      if (!ok && j.required && kIsWeb) return _set(() => failed = true);
      _set(() => progress = (progress + j.weight / total * share).clamp(0.0, 1.0));
    }));
  }

  // ------------------------------------------------------------------ what each step loads
  Future<Set<String>?> _manifest() async {
    try {
      final m = await AssetManifest.loadFromAssetBundle(rootBundle);
      final all = m.listAssets().toSet();
      MonsterArt.setAssets(all); // M2 sprites still to come draw their stand-ins (kit/monster_art.dart)
      return all;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> _image(String path, BuildContext context) async {
    var ok = true;
    await precacheImage(kitProvider(path), context, onError: (e, s) => ok = false);
    return ok;
  }

  /// An image job, skipped when the build does not ship [path] (KitImage draws an empty box for those).
  _Job? _img(Set<String>? manifest, String path, [double weight = 1]) {
    if (manifest != null && !manifest.contains(plainPath(path))) return null;
    return _Job(path, weight, (c) => _image(path, c));
  }

  /// The launch screen's art (F00 frames 2 and 3).
  List<_Job> _sceneJobs(Set<String>? m) => [
        _img(m, launchGround(g), 4),
        _img(m, launchHero(g).path, 3),
        for (final p in launchKit) _img(m, p),
      ].whereType<_Job>().toList();

  /// What the destination screen draws first.
  List<_Job> _screenJobs(Set<String>? m) {
    final dest = destination(g);
    final s = g.state;
    final paths = <String>[];
    if (dest.startsWith('/intro')) {
      // F62 frame 1 (the strongest under heaven) and frame 3's hut
      paths.addAll([Art.char('hero_${s.female ? 'f' : 'm'}_golden_core'), Art.bg('grounds/ground00a_humble_hut')]);
    } else {
      final train = s.activity == Activity.train; // a retreat recovers on Train too (play_view.dart)
      if (train) {
        paths.add(Art.bg(g.sim.activeGround('train').art.replaceFirst('bg/', '')));
        paths.add(heroLook(g.sim, 'train').path);
        paths.addAll(['ex_iron_sand_palm', 'ex_stone_lifting', 'ex_waterfall_endurance'].map((e) => Art.ui('screens/$e')));
      }
      paths.add(heroLook(g.sim, 'portrait').path);
      paths.addAll(hubKit.map(Art.ui));
    }
    return [for (final p in paths) _img(m, p, p.contains('/bg/') ? 4 : 1)].whereType<_Job>().toList();
  }

  /// Fonts (bundled; on the web this confirms they arrived) and the first sounds.
  List<_Job> _soundJobs() {
    final dest = destination(g);
    final s = g.state;
    final scene = dest.startsWith('/intro')
        ? AudioScene.of('title')
        : AudioScene.of('hub', ground: s.activity == Activity.train ? s.trainGround : s.meditateGround);
    final sounds = {
      'mus_title',
      scene.music,
      ?scene.bed,
      'ui_tap',
      'prg_level',
      'prg_meditate_start',
      if (g.pendingOffline != null) 'stg_offline',
    };
    return [
      for (final f in [...fonts, if (ContentText.lang == 'zh') ...cjkFonts]) _Job(f, 1, (_) async => (await rootBundle.load(f)).lengthInBytes > 0, required: false),
      for (final id in sounds) _Job(id, 1, (_) => _sound(id), required: false),
    ];
  }

  /// Warms the audio cache the players use (a temp file on Android, the browser cache on the web).
  static Future<bool> _sound(String id) async {
    try {
      await AudioCache.instance.load('m1/audio/$id.ogg').timeout(const Duration(seconds: 8));
      return true;
    } catch (_) {
      return false; // sound is never required to start
    }
  }

  static const fonts = [
    'assets/fonts/Baloo2-Bold.ttf', 'assets/fonts/Baloo2-ExtraBold.ttf', 'assets/fonts/Nunito-Bold.ttf',
    'assets/fonts/Nunito-ExtraBold.ttf', 'assets/fonts/MaShanZheng-M1.ttf',
  ];

  /// The Chinese fallback faces, preloaded when the game shows Chinese (services/locale.dart).
  static const cjkFonts = [
    'assets/fonts/ZCOOLKuaiLe-M1.ttf', 'assets/fonts/NotoSansSC-Bold-M1.ttf',
  ];

  /// F00's kit: the qi rays, ripple rings, glow and sparks, the bar cap, the ledges, the panel, banner,
  /// name plate and the gold button.
  static final launchKit = [
    'kit/rewards/burst_levelup', 'kit/vfx/fx_ring', 'kit/vfx/fx_glow', 'kit/vfx/fx_spark', 'hub/cap_qi', 'hub/plate_name',
    'hub/ledge_divider', 'kit/controls/panel_window', 'kit/controls/header_banner', 'kit/controls/btn_gold',
  ].map(Art.ui).toList();

  /// The Hub's own kit (top bar, goal bubble, rails, tiles, plaque, ribbon).
  static const hubKit = [
    'hub/plate_profile', 'hub/frame_portrait', 'hub/bar_currency', 'hub/cur_stone', 'hub/cur_jade', 'hub/btn_plus', 'hub/menu',
    'hub/bubble_goal', 'hub/btn_go', 'hub/bar_progress', 'hub/ribbon_location', 'hub/btn_breakthrough', 'hub/act_cultivate',
    'hub/act_train', 'hub/act_battle', 'hub/act_auto', 'hub/quests', 'hub/shop', 'hub/gear', 'hub/map', 'hub/pets', 'hub/mail',
    'hub/event', 'hub/ranks', 'hub/alchemy', 'hub/rebirth', 'hub/starter', 'kit/map/lock_badge', 'kit/controls/divider_small',
  ];

  /// The launch backdrop: the player's current Meditation Site (Humble Hut on a fresh install).
  static String launchGround(GameController g) => Art.bg(g.sim.activeGround('meditate').art.replaceFirst('bg/', ''));

  /// The meditating hero in the realm robe and worn dye (the Mortal clothes on a fresh install).
  static HeroLook launchHero(GameController g) => heroLook(g.sim, 'meditate');

  /// The player has entered the game on this device before (device setting, services/prefs.dart).
  static bool get launchedBefore => AppPrefs.i.launchedBefore;

  /// Leaves the launch for [destination] and remembers the first launch.
  static void enter(GameController g, GoRouter router) {
    if (!AppPrefs.i.launchedBefore) AppPrefs.i.update((p) => p.launchedBefore = true);
    router.go(destination(g));
    g.syncAudioScene();
  }

  @override
  void dispose() {
    _disposed = true;
    _slowTimer?.cancel();
    super.dispose();
  }
}
