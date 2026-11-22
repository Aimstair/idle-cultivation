// Local notifications (14-UI-Tutorial §7, M1-PLAN §6; Settings F67): Android only, a no-op on web,
// desktop and in tests.
//
// - M1 types: Offline gains capped (8 h, 12 h with the Immortal Cave), Routine stopped, Dungeon entries
//   refreshed. Spirit Fields come with M2; the two "ready" types are gone under Vessel v2.
// - Planning: when the app goes to the background, [NotificationPlanner] works out when each event will
//   happen (the offline cap from the away start; the Routine by projecting the offline run on a copy of
//   the save in an isolate; the dungeon refresh at the next daily reset if entries were used today),
//   moves anything that lands in quiet hours to their end, and keeps at most 2 a day. Everything is
//   cancelled when the app comes back (and at launch).
// - Scheduling is inexact (`inexactAllowWhileIdle`), so no exact-alarm permission is needed. Times are
//   absolute instants (UTC), so no time-zone database is needed either.
// - Permission (Android 13+ POST_NOTIFICATIONS) is never asked at launch: the minute-20 tip (vm/onboarding
//   .dart) offers it, and turning a Settings toggle on asks if it was not granted yet.
// - Copy comes from the ARB in the current language (services/locale.dart); the small icon is the 修仙
//   seal in white (android/app/src/main/res/drawable-*/ic_stat_seal.png).

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../../core/data.dart';
import '../../core/model.dart';
import '../../core/sim.dart';
import '../../l10n/app_localizations.dart';
import 'locale.dart';
import 'prefs.dart';
import 'telemetry.dart';

enum NotifyKind { offlineCap, routineStopped, dungeonRefresh }

/// One notification to schedule: its kind and the local time it shows.
class NotifyPlan {
  final NotifyKind kind;
  final DateTime at;
  const NotifyPlan(this.kind, this.at);
  @override
  String toString() => '${kind.name}@$at';
}

/// The planning rules, pure (test/app/notifications_test.dart).
abstract final class NotificationPlanner {
  /// 14-UI-Tutorial §7: at most 2 notifications a day.
  static const perDay = 2;

  /// Whether [t] (local) falls in quiet hours [from]:00 – [to]:00. from == to = no quiet hours.
  static bool inQuiet(DateTime t, int from, int to) {
    if (from == to) return false;
    final h = t.hour;
    return from > to ? (h >= from || h < to) : (h >= from && h < to);
  }

  /// [t], or the end of the quiet hours it falls in.
  static DateTime outOfQuiet(DateTime t, int from, int to) {
    if (!inQuiet(t, from, to)) return t;
    var end = DateTime(t.year, t.month, t.day, to);
    if (!end.isAfter(t)) end = DateTime(t.year, t.month, t.day + 1, to);
    return end;
  }

  /// The plan: each due event moved out of quiet hours, in time order, at most [perDay] on any day.
  /// Events not after [now] are dropped.
  static List<NotifyPlan> plan(Map<NotifyKind, DateTime> due, {required DateTime now, int quietFrom = 22, int quietTo = 8, int perDay = perDay}) {
    final out = <NotifyPlan>[
      for (final e in due.entries)
        if (e.value.isAfter(now)) NotifyPlan(e.key, outOfQuiet(e.value, quietFrom, quietTo)),
    ]..sort((a, b) => a.at.compareTo(b.at) != 0 ? a.at.compareTo(b.at) : a.kind.index.compareTo(b.kind.index));
    final perDayCount = <String, int>{};
    return [
      for (final p in out)
        if ((perDayCount.update('${p.at.year}-${p.at.month}-${p.at.day}', (n) => n + 1, ifAbsent: () => 1)) <= perDay) p,
    ];
  }

  /// When each enabled event will happen if the player leaves at [now] (local):
  ///  * offline cap: [capSeconds] after leaving;
  ///  * Routine stopped: [routineStopSeconds] after leaving (from [projectRoutineStop]; null = it keeps running);
  ///  * dungeon entries: the next daily reset (00:00 UTC), if any dungeon entry was used today.
  static Map<NotifyKind, DateTime> dueTimes(GameState s, {required DateTime now, required double capSeconds, double? routineStopSeconds,
      bool offlineCap = true, bool routine = true, bool dungeon = true}) {
    final out = <NotifyKind, DateTime>{};
    if (offlineCap && capSeconds > 0) out[NotifyKind.offlineCap] = now.add(Duration(seconds: capSeconds.round()));
    if (routine && routineStopSeconds != null && routineStopSeconds < capSeconds) {
      out[NotifyKind.routineStopped] = now.add(Duration(seconds: math.max(60, routineStopSeconds.round())));
    }
    if (dungeon && dungeonsUsedToday(s, now.millisecondsSinceEpoch)) out[NotifyKind.dungeonRefresh] = nextDailyReset(now);
    return out;
  }

  /// The next daily reset after [now] (00:00 UTC + dailyResetHourUtc), in local time.
  static DateTime nextDailyReset(DateTime now) {
    final day = dayIndex(now.millisecondsSinceEpoch);
    return DateTime.fromMillisecondsSinceEpoch((day + 1) * 86400000 + dailyResetHourUtc * 3600000);
  }

  /// Any dungeon entry spent since the last daily reset (sim/dungeon.dart keeps them in GameState.daily).
  static bool dungeonsUsedToday(GameState s, int nowMs) {
    if (s.daily['day'] != dayIndex(nowMs)) return false;
    for (final e in s.daily.entries) {
      if (e.key.startsWith('dun.') && e.key.endsWith('.used') && (e.value is num) && (e.value as num) > 0) return true;
    }
    return false;
  }
}

/// Isolate job (compute): {'state': GameState.toJson(), 'horizon': seconds, 'nowMs': clock, 'step': seconds}
/// -> seconds until the running Routine stops while away, or null (no Routine, or it runs past the
/// horizon). Runs the offline simulation on a copy in [step]-second slices and watches routineOn.
double? projectRoutineStop(Map<String, dynamic> job) {
  final s = GameState.fromJson(Map<String, dynamic>.from(job['state'] as Map));
  final now = (job['nowMs'] as num).toInt();
  final horizon = (job['horizon'] as num).toDouble();
  final step = (job['step'] as num?)?.toDouble() ?? 900;
  var t = 0.0;
  final sim = Sim(s)..clock = () => now + (t * 1000).round();
  if (!sim.routineRunning) return null;
  while (t < horizon - 1e-6) {
    final dt = math.min(step, horizon - t);
    sim.simulateOffline(dt);
    t += dt;
    if (!s.routineOn) return t;
  }
  return null;
}

class Notifications {
  static final i = Notifications();

  /// Android only (web, desktop and tests: every call is a no-op).
  static bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  /// Bumped on every leave / return, so a projection that finishes after the player came back
  /// schedules nothing.
  int _epoch = 0;

  static const _icon = 'ic_stat_seal';
  static const _accent = Color(0xFFC8503A); // the seal's vermilion
  static const _ids = {NotifyKind.offlineCap: 1, NotifyKind.routineStopped: 2, NotifyKind.dungeonRefresh: 3};

  Future<void> init() async {
    if (!supported) return;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(android: AndroidInitializationSettings(_icon)),
        onDidReceiveNotificationResponse: (r) => Telemetry.log('notif_open', {'kind': r.payload ?? ''}),
      );
      _ready = true;
      await _plugin.cancelAll(); // a launch is a return too
    } catch (e, st) {
      Telemetry.nonFatal(e, st, 'notifications init');
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  /// Asks for the Android 13+ permission (a no-op below 13 and once denied for good). [from] = 'tip' |
  /// 'settings' (analytics). Returns whether notifications can show.
  Future<bool> requestPermission(String from) async {
    if (!AppPrefs.i.notifyAsked) AppPrefs.i.update((p) => p.notifyAsked = true);
    if (!_ready) return false;
    try {
      final ok = await _android?.requestNotificationsPermission() ?? false;
      Telemetry.log('notif_permission', {'granted': ok ? 1 : 0, 'from': from});
      return ok;
    } catch (e, st) {
      Telemetry.nonFatal(e, st, 'notifications permission');
      return false;
    }
  }

  /// The app came back (or launched): nothing scheduled should fire any more.
  Future<void> onReturn() async {
    _epoch++;
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  /// The app went to the background: plan and schedule (at most 2 a day, outside quiet hours).
  Future<void> onLeave(GameState state, Sim sim) async {
    if (!_ready) return;
    final epoch = ++_epoch;
    final p = AppPrefs.i;
    if (!p.notifyOfflineCap && !p.notifyRoutine && !p.notifyDungeon) return;
    final now = DateTime.now();
    final cap = sim.offlineCapNow;
    final routineName = sim.routineRunning ? state.routine?.name : null;
    final json = state.toJson();
    double? stopIn;
    if (p.notifyRoutine && routineName != null) {
      try {
        stopIn = await compute(projectRoutineStop, <String, dynamic>{'state': json, 'horizon': cap, 'nowMs': now.millisecondsSinceEpoch});
      } catch (e, st) {
        Telemetry.nonFatal(e, st, 'routine projection');
      }
    }
    if (epoch != _epoch) return; // back already
    final due = NotificationPlanner.dueTimes(state, now: now, capSeconds: cap, routineStopSeconds: stopIn,
        offlineCap: p.notifyOfflineCap, routine: p.notifyRoutine, dungeon: p.notifyDungeon);
    final plan = NotificationPlanner.plan(due, now: now, quietFrom: p.quietFrom, quietTo: p.quietTo);
    final t = l10nNow();
    try {
      await _plugin.cancelAll();
      for (final n in plan) {
        if (epoch != _epoch) return;
        final (title, body) = _text(t, n.kind, capHours: (cap / 3600).round(), routine: routineName ?? '');
        await _plugin.zonedSchedule(
          id: _ids[n.kind]!,
          scheduledDate: tz.TZDateTime.from(n.at.toUtc(), tz.UTC),
          notificationDetails: NotificationDetails(android: _details(t, n.kind)),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: title,
          body: body,
          payload: n.kind.name,
        );
      }
    } catch (e, st) {
      Telemetry.nonFatal(e, st, 'notifications schedule');
    }
  }

  (String, String) _text(L10n t, NotifyKind k, {required int capHours, required String routine}) => switch (k) {
        NotifyKind.offlineCap => (t.ntCapTitle, t.ntCapBody('$capHours')),
        NotifyKind.routineStopped => (t.ntRoutineTitle, t.ntRoutineBody(routine)),
        NotifyKind.dungeonRefresh => (t.ntDungeonTitle, t.ntDungeonBody(d1.name)),
      };

  AndroidNotificationDetails _details(L10n t, NotifyKind k) {
    final (id, name, desc) = switch (k) {
      NotifyKind.offlineCap => ('offline_cap', t.ntChannelOffline, t.ntChannelOfflineDesc),
      NotifyKind.routineStopped => ('routine', t.ntChannelRoutine, t.ntChannelRoutineDesc),
      NotifyKind.dungeonRefresh => ('dungeons', t.ntChannelDungeon, t.ntChannelDungeonDesc),
    };
    return AndroidNotificationDetails(id, name, channelDescription: desc, icon: _icon, color: _accent);
  }
}
