// Firebase (M1-PLAN §6): Crashlytics, Analytics and Remote Config, Android only. Web builds (the board
// captures), desktop and tests never touch Firebase: every call here is a no-op until [Telemetry.init]
// succeeded. Config: android/app/google-services.json (both the prod and the .dev app).
//
// - Crashlytics: uncaught Flutter and platform errors as fatals; [nonFatal] for errors the game survives
//   (save fallback, purchase grants). Off in debug builds.
// - Analytics: a short event list mapped from SimEvents in one place ([onSimEvent]). Off in debug builds.
// - Remote Config: only the keys in core/content/tunables.dart. Launch activates what the PREVIOUS
//   launch fetched, then fetches in the background, so numbers never change mid-session.

import 'dart:async';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import '../../core/data.dart';
import '../../core/model.dart';
import '../../core/sim.dart';
import '../env.dart';

abstract final class Telemetry {
  static bool _on = false;
  static bool get enabled => _on;
  static FirebaseAnalytics? _fa;

  static Future<void> init() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint('Firebase unavailable: $e');
      return;
    }
    _on = true;
    final crash = FirebaseCrashlytics.instance;
    await crash.setCrashlyticsCollectionEnabled(!kDebugMode);
    await crash.setCustomKey('flavor', Env.current.flavor.name);
    FlutterError.onError = crash.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      crash.recordError(error, stack, fatal: true);
      return true;
    };

    _fa = FirebaseAnalytics.instance;
    await _fa!.setAnalyticsCollectionEnabled(!kDebugMode);
    unawaited(_fa!.setUserProperty(name: 'flavor', value: Env.current.flavor.name));

    await _remoteConfig();
  }

  static Future<void> _remoteConfig() async {
    try {
      final rc = FirebaseRemoteConfig.instance;
      await rc.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: Env.current.isDev ? Duration.zero : const Duration(hours: 12),
      ));
      await rc.setDefaults({for (final e in Tunables.defaults.entries) e.key: e.value});
      await rc.activate(); // the values the last launch fetched
      Tunables.apply({for (final k in Tunables.defaults.keys) k: rc.getDouble(k)});
      unawaited(rc.fetch().catchError((Object e) => nonFatal(e, StackTrace.current, 'remote config fetch')));
    } catch (e, st) {
      nonFatal(e, st, 'remote config');
    }
  }

  /// An error the game recovered from (save fallback, purchase grant, migration).
  static void nonFatal(Object error, StackTrace? stack, String reason) {
    if (!_on) return;
    FirebaseCrashlytics.instance.recordError(error, stack, reason: reason);
  }

  static void log(String name, [Map<String, Object>? params]) {
    final fa = _fa;
    if (fa == null) return;
    unawaited(fa.logEvent(name: name, parameters: params).catchError((_) {}));
  }

  static void _prop(String name, Object v) {
    final fa = _fa;
    if (fa == null) return;
    unawaited(fa.setUserProperty(name: name, value: '$v').catchError((_) {}));
  }

  // ------------------------------------------------------------------ sessions and the tutorial
  // Not SimEvents: the controller reports a play session (launch or return -> leaving), the shell
  // director (ui/vm/onboarding.dart) the tutorial's steps. Firebase reserves `session_start` and
  // `tutorial_*` are kept as Google's recommended names.

  /// The game is on screen (launch with a save, or back from the background).
  static void sessionStart(GameState s) => log('play_session_start', {'realm': s.realm, 'level': s.level, 'life': s.rebirths + 1});

  /// The game left the screen after [seconds] of play.
  static void sessionEnd(GameState s, double seconds) =>
      log('play_session_end', {'seconds': seconds.round(), 'realm': s.realm, 'level': s.level, 'activity': s.activity.name});

  /// Tutorial (F64) progress: step [step] reached (0 = the first breath ... 6 = done).
  static void tutorialStep(int step) {
    if (step <= 0) {
      log('tutorial_begin');
    } else if (step >= 6) {
      log('tutorial_complete');
    } else {
      log('tutorial_step', {'step': step});
    }
  }

  /// Skip tutorial at [step].
  static void tutorialSkip(int step) => log('tutorial_skip', {'step': step});

  /// The analytics event list (06-Tech), from the sim's events. Everything else is not logged.
  static void onSimEvent(SimEvent e) {
    if (_fa == null) return;
    final d = e.d;
    switch (e.type) {
      case 'levelUp':
        log('level_up', {'realm': d['realm'] as int, 'level': d['level'] as int, 'auto': d['auto'] == true ? 1 : 0});
      case 'realmUp':
        log('realm_up', {'realm': d['realm'] as int});
        _prop('realm', d['realm'] as int);
      case 'btFail':
        log('breakthrough_fail', {'kind': '${d['kind']}'});
      case 'bodyStageUp':
        log('body_stage_up', {'stage': d['stage'] as int});
      case 'tribulationWon' || 'tribulationLost':
        log('tribulation_result', {'id': '${d['id']}', 'won': e.type == 'tribulationWon' ? 1 : 0});
      case 'rebirth':
        log('rebirth', {'life': d['life'] as int});
        _prop('rebirths', d['life'] as int);
      case 'bossDefeated':
        log('map_boss_kill', {'map': '${d['map']}', 'first': d['first'] == true ? 1 : 0});
      case 'adGranted':
        log('ad_watched', {'placement': '${d['placement']}'});
      case 'purchase':
        if (d['ok'] == true) {
          log('iap_purchase', {'product': '${d['product']}'});
          _prop('payer', 1);
        }
    }
  }
}
