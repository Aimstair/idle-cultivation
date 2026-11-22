// Local notification planning (services/notifications.dart; 14-UI-Tutorial §7, M1-PLAN §6): when each
// event is due, quiet hours, at most 2 a day, and the Routine projection on a copy of the save.
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/services/notifications.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

void main() {
  group('quiet hours', () {
    test('22:00 - 08:00 covers the night, either side of midnight', () {
      expect(NotificationPlanner.inQuiet(DateTime(2026, 11, 23, 21, 59), 22, 8), false);
      expect(NotificationPlanner.inQuiet(DateTime(2026, 11, 23, 22), 22, 8), true);
      expect(NotificationPlanner.inQuiet(DateTime(2026, 11, 24, 3, 30), 22, 8), true);
      expect(NotificationPlanner.inQuiet(DateTime(2026, 11, 24, 8), 22, 8), false);
      expect(NotificationPlanner.inQuiet(DateTime(2026, 11, 24, 3), 0, 0), false, reason: 'from == to: quiet hours off');
      expect(NotificationPlanner.inQuiet(DateTime(2026, 11, 24, 3), 1, 7), true, reason: 'a same-day window');
      expect(NotificationPlanner.inQuiet(DateTime(2026, 11, 24, 7), 1, 7), false);
    });

    test('a time in quiet hours moves to their end', () {
      expect(NotificationPlanner.outOfQuiet(DateTime(2026, 11, 23, 23, 15), 22, 8), DateTime(2026, 11, 24, 8));
      expect(NotificationPlanner.outOfQuiet(DateTime(2026, 11, 24, 2), 22, 8), DateTime(2026, 11, 24, 8));
      expect(NotificationPlanner.outOfQuiet(DateTime(2026, 11, 24, 14), 22, 8), DateTime(2026, 11, 24, 14));
    });
  });

  group('plan', () {
    final now = DateTime(2026, 11, 23, 12);

    test('in time order, quiet-hour events moved to 08:00, past ones dropped', () {
      final plan = NotificationPlanner.plan({
        NotifyKind.offlineCap: DateTime(2026, 11, 23, 20),
        NotifyKind.routineStopped: DateTime(2026, 11, 23, 15),
        NotifyKind.dungeonRefresh: DateTime(2026, 11, 23, 11), // already past
      }, now: now);
      expect([for (final p in plan) p.kind], [NotifyKind.routineStopped, NotifyKind.offlineCap]);
      expect(plan.first.at, DateTime(2026, 11, 23, 15));

      final night = NotificationPlanner.plan({NotifyKind.offlineCap: DateTime(2026, 11, 23, 23, 40)}, now: now);
      expect(night.single.at, DateTime(2026, 11, 24, 8));
    });

    test('at most 2 a day: the earliest two win', () {
      final plan = NotificationPlanner.plan({
        NotifyKind.offlineCap: DateTime(2026, 11, 23, 20),
        NotifyKind.routineStopped: DateTime(2026, 11, 23, 13),
        NotifyKind.dungeonRefresh: DateTime(2026, 11, 23, 14),
      }, now: now);
      expect([for (final p in plan) p.kind], [NotifyKind.routineStopped, NotifyKind.dungeonRefresh]);
    });

    test('events pushed past midnight count for the next day', () {
      final plan = NotificationPlanner.plan({
        NotifyKind.offlineCap: DateTime(2026, 11, 23, 23), // -> 24th 08:00
        NotifyKind.routineStopped: DateTime(2026, 11, 23, 13),
        NotifyKind.dungeonRefresh: DateTime(2026, 11, 23, 14),
      }, now: now);
      expect(plan.length, 3);
      expect(plan.last.kind, NotifyKind.offlineCap);
      expect(plan.last.at, DateTime(2026, 11, 24, 8));
    });
  });

  group('due times', () {
    final now = DateTime(2026, 11, 23, 12);

    test('offline cap: 8 h after leaving; toggles off leave it out', () {
      final s = GameState();
      final due = NotificationPlanner.dueTimes(s, now: now, capSeconds: offlineCapSeconds);
      expect(due[NotifyKind.offlineCap], now.add(const Duration(hours: 8)));
      expect(due.containsKey(NotifyKind.routineStopped), false);
      expect(due.containsKey(NotifyKind.dungeonRefresh), false, reason: 'no entry used today');
      expect(NotificationPlanner.dueTimes(s, now: now, capSeconds: offlineCapSeconds, offlineCap: false), isEmpty);
    });

    test('Routine stopped: only when it stops before the cap', () {
      final s = GameState();
      final due = NotificationPlanner.dueTimes(s, now: now, capSeconds: 8 * 3600.0, routineStopSeconds: 2 * 3600.0);
      expect(due[NotifyKind.routineStopped], now.add(const Duration(hours: 2)));
      expect(NotificationPlanner.dueTimes(s, now: now, capSeconds: 8 * 3600.0, routineStopSeconds: 9 * 3600.0)
          .containsKey(NotifyKind.routineStopped), false);
      expect(NotificationPlanner.dueTimes(s, now: now, capSeconds: 8 * 3600.0, routineStopSeconds: 3600.0, routine: false)
          .containsKey(NotifyKind.routineStopped), false);
    });

    test('dungeon entries: the next daily reset, if an entry was used today', () {
      final ms = now.millisecondsSinceEpoch;
      final s = GameState()..daily = {'day': dayIndex(ms), 'dun.d1.used': 1};
      final due = NotificationPlanner.dueTimes(s, now: now, capSeconds: offlineCapSeconds);
      final reset = due[NotifyKind.dungeonRefresh]!;
      expect(reset.isAfter(now), true);
      expect(reset.difference(now).inHours, lessThan(24));
      expect(reset.toUtc().hour, dailyResetHourUtc);
      expect(dayIndex(reset.millisecondsSinceEpoch), dayIndex(ms) + 1);
      // yesterday's counters (not reset yet) don't count
      s.daily = {'day': dayIndex(ms) - 1, 'dun.d1.used': 2};
      expect(NotificationPlanner.dungeonsUsedToday(s, ms), false);
    });
  });

  group('Routine projection (isolate job)', () {
    GameState fe() {
      final s = GameState()
        ..realm = 3
        ..level = 2
        ..bodyStage = 1
        ..bodyLayer = 1
        ..bestLadder = ladderPos(3, 2)
        ..activity = Activity.meditate;
      s.qiMax = s.qi = qiCap(3, 2);
      s.hpMax = s.hp = hpCap(1, 1);
      return s;
    }

    const nowMs = 1760000000000;

    test('no Routine running: nothing to project', () {
      expect(projectRoutineStop({'state': fe().toJson(), 'horizon': 8 * 3600.0, 'nowMs': nowMs}), isNull);
    });

    test('a one-pass Routine stops after its steps; a looping one keeps running', () {
      final s = fe();
      final sim = Sim(s)..clock = () => nowMs;
      expect(sim.saveRoutine(RoutineDef('Short', [RoutineStep(Activity.meditate.index, 'minutes', v: 30)], loop: false)), true);
      expect(sim.startRoutine(), true);
      final stop = projectRoutineStop({'state': s.toJson(), 'horizon': 8 * 3600.0, 'nowMs': nowMs, 'step': 600});
      expect(stop, isNotNull);
      expect(stop!, greaterThanOrEqualTo(30 * 60));
      expect(stop, lessThanOrEqualTo(40 * 60), reason: 'found within one 10-minute slice of the real stop');

      final l = fe();
      final sl = Sim(l)..clock = () => nowMs;
      sl.saveRoutine(RoutineDef('Loop', [RoutineStep(Activity.meditate.index, 'minutes', v: 30), RoutineStep(Activity.train.index, 'minutes', v: 30)]));
      sl.startRoutine();
      expect(projectRoutineStop({'state': l.toJson(), 'horizon': 3 * 3600.0, 'nowMs': nowMs}), isNull);
    });
  });
}
