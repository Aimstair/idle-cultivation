// The leaderboard client (services/leaderboard.dart): parsing the server's answers, the 5-minute cache,
// retries after a failure, "▲ today", the name rule and the device cache. No Supabase: a fake backend.

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/services/leaderboard.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeBackend implements LbBackend {
  int calls = 0;
  bool fail = false;
  int rank = 40;
  Map<String, dynamic> nameAnswer = {'ok': true, 'name': 'Lin Yue'};
  bool nameThrows = false;
  final names = <String>[];

  @override
  Future<Map<String, dynamic>> board(String board, {int limit = 50}) async {
    calls++;
    if (fail) throw Exception('offline');
    return {
      'board': board,
      'period': 2969,
      'ends_at': '2026-11-30T00:00:00+00:00',
      'total': 120,
      'rows': [
        {'rank': 1, 'name': 'Xue Qingyan', 'title': 'Elder', 'female': true, 'realm': 5, 'level': 4, 'score': 48920.0, 'you': false},
        {'rank': 2, 'name': 'Bai Wuchen', 'title': '', 'female': false, 'realm': 3, 'level': 2, 'score': 45310, 'you': false},
      ],
      'me': {'rank': rank, 'score': 1200.5, 'status': 'ok', 'name': 'Lin Yue', 'name_ok': true},
    };
  }

  @override
  Future<Map<String, dynamic>> setName(String name) async {
    names.add(name);
    if (nameThrows) throw Exception('offline');
    return nameAnswer;
  }
}

void main() {
  late Leaderboards lb;
  late FakeBackend be;
  var now = DateTime.utc(2026, 11, 25, 12).millisecondsSinceEpoch;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    now = DateTime.utc(2026, 11, 25, 12).millisecondsSinceEpoch;
    be = FakeBackend();
    lb = Leaderboards()
      ..backend = be
      ..clock = () => now;
  });

  test('parses a board: rows, period end (ISO), your rank, portraits by sex and realm', () async {
    await lb.refresh('tower');
    final b = lb.view('tower').data!;
    expect(b.period, 2969);
    expect(b.endsMs, DateTime.utc(2026, 11, 30).millisecondsSinceEpoch);
    expect(b.rows.length, 2);
    expect(b.rows[0].sprite, 'hero_f_golden_core');
    expect(b.rows[1].sprite, 'hero_m_stand');
    expect(b.rows[1].score, 45310);
    expect(b.me!.rank, 40);
    expect(b.me!.score, 1200.5);
    expect(b.total, 120);
  });

  test('at most one fetch per board per 5 minutes; joins a fetch on its way', () async {
    final f1 = lb.refresh('power');
    final f2 = lb.refresh('power');
    await Future.wait([f1, f2]);
    expect(be.calls, 1);
    now += 4 * 60 * 1000;
    await lb.refresh('power');
    expect(be.calls, 1, reason: 'still fresh');
    await lb.refresh('realm');
    expect(be.calls, 2, reason: 'each board has its own cache');
    now += 61 * 1000;
    await lb.refresh('power');
    expect(be.calls, 3, reason: '5 minutes later');
  });

  test('a failure keeps the last answer, marks it, and waits a minute before trying again', () async {
    await lb.refresh('power');
    now += 6 * 60 * 1000;
    be.fail = true;
    await lb.refresh('power');
    expect(be.calls, 2);
    final v = lb.view('power');
    expect(v.failed, true);
    expect(v.data, isNotNull, reason: 'the last good answer stays');
    now += 30 * 1000;
    await lb.refresh('power');
    expect(be.calls, 2, reason: 'no retry within a minute');
    now += 31 * 1000;
    be.fail = false;
    await lb.refresh('power');
    expect(be.calls, 3);
    expect(lb.view('power').failed, false);
  });

  test('a finished week is not shown and is fetched again', () async {
    await lb.refresh('tower');
    now = DateTime.utc(2026, 11, 30, 0, 1).millisecondsSinceEpoch;
    expect(lb.view('tower').data, isNull);
    expect(lb.due('tower'), true);
  });

  test('no server: nothing is fetched, the view says off', () async {
    lb.backend = null;
    await lb.refresh('power');
    expect(lb.view('power').off, true);
    expect(lb.view('power').data, isNull);
  });

  test('"▲ today": places gained since the first look of the day', () async {
    be.rank = 1320;
    await lb.refresh('power');
    expect(lb.gainToday('power'), 0);
    now += 6 * 60 * 1000;
    be.rank = 1284;
    await lb.refresh('power');
    expect(lb.gainToday('power'), 36);
    now += 6 * 60 * 1000;
    be.rank = 1300;
    await lb.refresh('power');
    expect(lb.gainToday('power'), 20, reason: 'still against the morning rank');
    now += 24 * 3600 * 1000;
    expect(lb.gainToday('power'), 0, reason: 'a new day');
  });

  test('the upload answer: pending and refused names', () {
    lb.onSubmitted({'status': 'pending', 'name': 'Cultivator 0A1B', 'name_ok': false});
    expect(lb.status, 'pending');
    expect(lb.nameOk, false);
    lb.onSubmitted({'status': 'ok', 'name_ok': true});
    expect(lb.status, 'ok');
    expect(lb.nameOk, true);
    lb.onSubmitted('garbage');
    expect(lb.status, 'ok');
  });

  test('names: the hero name rule locally, the word list on the server, offline kept apart', () async {
    expect(lbNameProblem('Lin Yue'), isNull);
    expect(lbNameProblem(" Mo  O'Neil-Lan "), isNull);
    expect(lbNameProblem('X'), 'length');
    expect(lbNameProblem('Abcdefghijklmnopq'), 'length');
    expect(lbNameProblem('Lin2'), 'chars');
    expect(lbNameProblem('   '), 'empty');
    expect(await lb.setName('L'), 'length');
    expect(be.names, isEmpty, reason: 'checked before asking the server');
    expect(await lb.setName('  Bai   Wuchen '), isNull);
    expect(be.names.last, 'Bai Wuchen');
    be.nameAnswer = {'ok': false, 'reason': 'blocked'};
    expect(await lb.setName('Rude Word'), 'blocked');
    be.nameThrows = true;
    expect(await lb.setName('Gu Feiyang'), 'offline');
  });

  test('a new name makes the cached boards due again', () async {
    await lb.refresh('power');
    expect(lb.due('power'), false);
    await lb.setName('Bai Wuchen');
    expect(lb.due('power'), true);
  });

  test('the device cache: the last answers come back after a restart; clear() forgets them', () async {
    await lb.refresh('power');
    await Future<void>.delayed(const Duration(milliseconds: 20)); // the write is not awaited by refresh
    final again = Leaderboards()
      ..backend = null
      ..clock = () => now;
    await again.load();
    expect(again.view('power').data?.me?.rank, 40);
    expect(again.view('power').data?.rows.length, 2);
    await again.clear();
    final third = Leaderboards()..clock = () => now;
    await third.load();
    expect(third.view('power').data, isNull);
  });

  test('periods on the device match the server: Monday 00:00 UTC weeks, 6-week seasons', () {
    final t = DateTime.utc(2026, 11, 25, 12).millisecondsSinceEpoch;
    final (w, wEnd) = lbPeriodAt('tower', t);
    expect(w, 2969);
    expect(wEnd, DateTime.utc(2026, 11, 30).millisecondsSinceEpoch);
    final (s, sEnd) = lbPeriodAt('power', t);
    expect(s, 0, reason: 'season 1 started on 2026-11-23');
    expect(sEnd, DateTime.utc(2027, 1, 4).millisecondsSinceEpoch, reason: '6 weeks later');
    expect(lbPeriodAt('power', DateTime.utc(2027, 1, 4).millisecondsSinceEpoch).$1, 1);
    expect(lbPeriodAt('realm', t), (0, null));
  });

  test('the upload summary carries what lb_check reads', () {
    final st = GameState()
      ..realm = 4
      ..level = 3
      ..bestLadder = 50
      ..name = 'Lin Yue'
      ..female = true;
    st.tw
      ..week = 2969
      ..weekBest = 14;
    final sim = Sim(st);
    final m = lbSummary(sim);
    expect(m.keys, containsAll(['realm', 'level', 'best', 'rebirths', 'play', 'power', 'towerWeek', 'towerFloor', 'name', 'female', 'title']));
    expect(m['best'], 50);
    expect(m['towerFloor'], 14);
    expect(m['power'], sim.combatPower);
    st.bestLadder = 0;
    expect(lbSummary(sim)['best'], ladderPos(4, 3), reason: 'never below the current realm');
  });
}
