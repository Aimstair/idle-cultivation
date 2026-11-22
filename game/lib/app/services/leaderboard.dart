// Leaderboards (13-Sect-Events §3, board F56): Realm (all-time), Power (6-week seasons) and Trial Tower
// (weekly) from Supabase (tool/supabase/002_leaderboards.sql). Scores go up with the cloud save: every
// upload is `submit_save` with a summary of the save ([lbSummary]), which the server checks against the
// last accepted summary and its own clock before it touches a board (services/account.dart).
//
// Fetching: one `leaderboard(board)` call returns the period, the top 50 and your own rank. Each board is
// cached and asked for at most once per [Leaderboards.minRefreshMs] (5 min) while F56 is open, a failed
// call waits [Leaderboards.retryMs] before the next try, and the last answers are kept on the device so
// F56 opens with them offline (marked offline). Without Supabase (web, tests, a build without env keys)
// [Leaderboards.backend] is null and F56 shows only your own score.

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/data.dart';
import '../../core/rules/leaderboard_rules.dart';
import '../../core/sim.dart';

const lbBoardIds = ['realm', 'power', 'tower'];

/// The save summary sent with every cloud upload (checked by `lb_check`, 002_leaderboards.sql).
Map<String, Object?> lbSummary(Sim sim) {
  final s = sim.s;
  return {
    'realm': s.realm,
    'level': s.level,
    'best': math.max(s.bestLadder, ladderPos(s.realm, s.level)),
    'rebirths': s.rebirths,
    'play': s.playSeconds,
    'power': sim.combatPower,
    'towerWeek': s.tw.week,
    'towerFloor': s.tw.weekBest,
    'name': s.name,
    'female': s.female,
    'title': sim.equippedTitleName ?? '',
  };
}

/// A board's current period and when it ends, computed on the device (the server's lb_period /
/// lb_period_end): realm 0 / never, tower the week (Monday 00:00 UTC), power the season.
(int, int?) lbPeriodAt(String board, int nowMs) => switch (board) {
      'tower' => (weekIndex(nowMs), ((weekIndex(nowMs) + 1) * 7 - 3) * 86400000),
      'power' => () {
          final p = ((weekIndex(nowMs) - rankSeasonEpochWeek) / rankSeasonWeeks).floor();
          return (p, ((rankSeasonEpochWeek + (p + 1) * rankSeasonWeeks) * 7 - 3) * 86400000);
        }(),
      _ => (0, null),
    };

/// The client-side copy of the server's name rule (lb_name_problem without the word list): null = fine,
/// else 'empty' | 'length' | 'chars'. The server also refuses blocked words ('blocked').
String? lbNameProblem(String name) {
  final n = name.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (n.isEmpty) return 'empty';
  if (n.length < lbNameMin || n.length > lbNameMax) return 'length';
  if (!RegExp(r"^[A-Za-z][A-Za-z' \-]*$").hasMatch(n)) return 'chars';
  return null;
}

class LbRow {
  final int rank;
  final String name, title;
  final bool female, you;
  final int realm, level;
  final double score;
  /// Board fixtures only: the portrait art (real rows use the hero art by sex and realm).
  final String? art;
  const LbRow(this.rank, this.name, this.title, this.female, this.realm, this.level, this.score, {this.you = false, this.art});

  /// The round portrait: the Golden Core art from GC on, else the plain stand.
  String get sprite => art ?? '${female ? 'hero_f' : 'hero_m'}_${realm >= 4 ? 'golden_core' : 'stand'}';

  factory LbRow.fromJson(Map j) => LbRow(_i(j['rank']), '${j['name'] ?? ''}', '${j['title'] ?? ''}', j['female'] == true,
      _i(j['realm']), math.max(1, _i(j['level'], 1)), _d(j['score']), you: j['you'] == true, art: j['art'] as String?);
  Map<String, Object?> toJson() => {'rank': rank, 'name': name, 'title': title, 'female': female, 'realm': realm, 'level': level,
      'score': score, 'you': you, if (art != null) 'art': art};
}

class LbMe {
  final int? rank;
  final double? score;
  /// Your latest upload was flagged and is being re-checked ('pending'): the board keeps your last checked score.
  final bool pending;
  /// False when the server refused your name (the boards show "Cultivator XXXX").
  final bool nameOk;
  const LbMe({this.rank, this.score, this.pending = false, this.nameOk = true});
  factory LbMe.fromJson(Map j) => LbMe(rank: j['rank'] == null ? null : _i(j['rank']), score: j['score'] == null ? null : _d(j['score']),
      pending: j['status'] == 'pending', nameOk: j['name_ok'] != false);
  Map<String, Object?> toJson() => {'rank': rank, 'score': score, 'status': pending ? 'pending' : 'ok', 'name_ok': nameOk};
}

class LbBoard {
  final String board;
  final int period, total, fetchedMs;
  final int? endsMs;
  final List<LbRow> rows;
  final LbMe? me;
  const LbBoard(this.board, this.period, this.rows, {this.endsMs, this.total = 0, this.me, this.fetchedMs = 0});

  factory LbBoard.fromJson(Map j, {int? fetchedMs}) {
    final ends = j['ends_at'];
    return LbBoard('${j['board']}', _i(j['period']), [for (final r in (j['rows'] as List? ?? const [])) LbRow.fromJson(r as Map)],
        endsMs: ends is num ? ends.toInt() : ends is String ? DateTime.tryParse(ends)?.millisecondsSinceEpoch : null,
        total: _i(j['total']), me: j['me'] is Map ? LbMe.fromJson(j['me'] as Map) : null, fetchedMs: fetchedMs ?? _i(j['fetched']));
  }
  Map<String, Object?> toJson() => {'board': board, 'period': period, 'ends_at': endsMs, 'total': total, 'fetched': fetchedMs,
      'rows': [for (final r in rows) r.toJson()], if (me != null) 'me': me!.toJson()};
}

int _i(Object? v, [int d = 0]) => v is num ? v.toInt() : int.tryParse('$v') ?? d;
double _d(Object? v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;

/// What F56 shows for a board.
class LbView {
  final LbBoard? data;
  /// A fetch is on its way.
  final bool loading;
  /// The last fetch failed (data, if any, is the last good answer).
  final bool failed;
  /// No server in this build (web, tests, no env keys).
  final bool off;
  const LbView(this.data, {this.loading = false, this.failed = false, this.off = false});
}

/// The server calls (a fake in tests).
abstract class LbBackend {
  Future<Map<String, dynamic>> board(String board, {int limit = 50});
  Future<Map<String, dynamic>> setName(String name);
}

class SupabaseLbBackend implements LbBackend {
  SupabaseClient get _db => Supabase.instance.client;
  @override
  Future<Map<String, dynamic>> board(String board, {int limit = 50}) async =>
      Map<String, dynamic>.from(await _db.rpc('leaderboard', params: {'p_board': board, 'p_limit': limit}) as Map);
  @override
  Future<Map<String, dynamic>> setName(String name) async =>
      Map<String, dynamic>.from(await _db.rpc('set_display_name', params: {'p_name': name}) as Map);
}

class Leaderboards extends ChangeNotifier {
  static final i = Leaderboards();

  /// Null = no server in this build: F56 shows your own score and an offline card.
  LbBackend? backend;
  int Function() clock = () => DateTime.now().millisecondsSinceEpoch;
  static const minRefreshMs = 5 * 60 * 1000, retryMs = 60 * 1000, limit = 50;
  static const _prefsKey = 'idle_cultivation_ranks_v1';

  final _cache = <String, LbBoard>{};
  final _failedAt = <String, int>{};
  final _inflight = <String, Future<void>>{};
  /// The first rank seen on each board today: (dayIndex, rank), for "▲36 today".
  final _dayRank = <String, (int, int)>{};
  bool _loaded = false, _fixture = false;

  /// From the last upload's answer: 'ok' | 'pending' (flagged, re-checked on the next upload) | 'unranked'.
  String status = 'ok';
  bool nameOk = true;

  LbView view(String board) {
    final d = _cache[board];
    final live = d != null && (d.endsMs == null || clock() < d.endsMs!) ? d : null; // a finished week/season is not shown
    return LbView(live, loading: _inflight.containsKey(board), failed: _failedAt.containsKey(board), off: backend == null && !_fixture);
  }

  /// Whether [board] may be fetched now: never twice within 5 min, a minute after a failure.
  bool due(String board) {
    if (backend == null || _fixture || _inflight.containsKey(board)) return false;
    final now = clock();
    final f = _failedAt[board];
    if (f != null && now - f < retryMs) return false;
    final c = _cache[board];
    return c == null || now - c.fetchedMs >= minRefreshMs || (c.endsMs != null && now >= c.endsMs!);
  }

  /// Fetches [board] if [due]; joins a fetch already on its way.
  Future<void> refresh(String board) {
    final on = _inflight[board];
    if (on != null) return on;
    if (!due(board)) return Future.value();
    final f = _fetch(board);
    _inflight[board] = f;
    notifyListeners();
    return f;
  }

  Future<void> _fetch(String board) async {
    try {
      final j = await backend!.board(board, limit: limit);
      final b = LbBoard.fromJson(j, fetchedMs: clock());
      _cache[board] = b;
      _failedAt.remove(board);
      final me = b.me;
      if (me != null) {
        nameOk = me.nameOk;
        if (me.rank != null) _noteRank(board, me.rank!);
      }
      unawaited(_persist());
    } catch (e) {
      debugPrint('leaderboard $board: $e');
      _failedAt[board] = clock();
    } finally {
      _inflight.remove(board);
      notifyListeners();
    }
  }

  void _noteRank(String board, int rank) {
    final day = dayIndex(clock());
    final d = _dayRank[board];
    if (d == null || d.$1 != day) _dayRank[board] = (day, rank);
  }

  /// Places gained on [board] since the first look today (0 when none or lost).
  int gainToday(String board) {
    final d = _dayRank[board];
    final now = view(board).data?.me?.rank;
    if (d == null || now == null || d.$1 != dayIndex(clock())) return 0;
    return math.max(0, d.$2 - now);
  }

  /// The upload's answer (submit_save): {status, name, name_ok}.
  void onSubmitted(Object? res) {
    if (res is! Map) return;
    status = '${res['status'] ?? 'ok'}';
    if (res['name_ok'] is bool) nameOk = res['name_ok'] as bool;
    notifyListeners();
  }

  /// Sets the name the boards show. Null when accepted, else why not: 'empty' | 'length' | 'chars' |
  /// 'blocked' | 'offline'. Cached boards are fetched again on the next look.
  Future<String?> setName(String name) async {
    final local = lbNameProblem(name);
    if (local != null) return local;
    if (backend == null || _fixture) return null;
    try {
      final r = await backend!.setName(name.trim().replaceAll(RegExp(r'\s+'), ' '));
      if (r['ok'] != true) return '${r['reason'] ?? 'blocked'}';
      nameOk = true;
      for (final k in _cache.keys.toList()) {
        final b = _cache[k]!;
        _cache[k] = LbBoard(b.board, b.period, b.rows, endsMs: b.endsMs, total: b.total, me: b.me, fetchedMs: 0); // due again
      }
      notifyListeners();
      return null;
    } catch (e) {
      debugPrint('set_display_name: $e');
      return 'offline';
    }
  }

  // ---------------------------------------------------------------- device cache
  /// Restores the last answers (once). Boards of a finished period are dropped.
  Future<void> load() async {
    if (_loaded || _fixture) return;
    _loaded = true;
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_prefsKey);
      if (raw == null) return;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      for (final e in (j['boards'] as Map? ?? const {}).entries) {
        final b = LbBoard.fromJson(e.value as Map);
        if (!_cache.containsKey(e.key) && (b.endsMs == null || clock() < b.endsMs!)) _cache[e.key as String] = b;
      }
      for (final e in (j['day'] as Map? ?? const {}).entries) {
        final v = e.value as List;
        _dayRank.putIfAbsent(e.key as String, () => (_i(v[0]), _i(v[1])));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('leaderboard cache: $e');
    }
  }

  Future<void> _persist() async {
    if (_fixture) return;
    try {
      await (await SharedPreferences.getInstance()).setString(_prefsKey, jsonEncode({
        'boards': {for (final e in _cache.entries) e.key: e.value.toJson()},
        'day': {for (final e in _dayRank.entries) e.key: [e.value.$1, e.value.$2]},
      }));
    } catch (_) {}
  }

  /// Forgets everything (account deleted or switched).
  Future<void> clear() async {
    _cache.clear();
    _failedAt.clear();
    _dayRank.clear();
    status = 'ok';
    nameOk = true;
    notifyListeners();
    try {
      await (await SharedPreferences.getInstance()).remove(_prefsKey);
    } catch (_) {}
  }

  // ---------------------------------------------------------------- board fixtures (ui/vm/quests_fixture.dart)
  /// Shows [boards] as if fetched (no server calls, nothing stored); [dayStart] = the first ranks of the day.
  void debugFixture(List<LbBoard> boards, {Map<String, int> dayStart = const {}}) {
    debugReset();
    _fixture = true;
    for (final b in boards) {
      _cache[b.board] = b;
    }
    final day = dayIndex(clock());
    dayStart.forEach((k, v) => _dayRank[k] = (day, v));
    notifyListeners();
  }

  /// Back to an empty, unloaded service (tests, fixtures).
  void debugReset() {
    _cache.clear();
    _failedAt.clear();
    _inflight.clear();
    _dayRank.clear();
    _loaded = false;
    _fixture = false;
    status = 'ok';
    nameOk = true;
  }
}
