// The overlay queue (M1-PLAN §2.7): modals are entries in a priority queue fed by SimEvents through
// the controller, so cards never stack. Order: the player's own flow (F03/F04/F05/F07/F08 and the
// tribulation F21/F22, newest on top) -> realm reached F06 -> unlock card F69 -> ground card F70 ->
// tips (non-blocking, drawn in the F71 toast lane). The level-up banner and the loot rows of F71 are
// a separate lane that never blocks.

import '../../../core/data.dart';
import '../../../core/sim.dart';

abstract final class ModalPri {
  static const flow = 0, realm = 1, unlock = 2, ground = 3, tip = 4;
}

class ModalEntry {
  final String board; // F03 ... F70, or 'tip'
  final Map<String, dynamic> d;
  final int priority, seq;
  final DateTime at = DateTime.now();
  ModalEntry(this.board, Map<String, dynamic> d, this.priority, this.seq) : d = Map.of(d);
}

/// F71 level-up banner: chained breakthroughs merge into one ("Golden Core 4 → 6").
class LevelBanner {
  final bool body; // Temper Through (body layer) instead of a Qi level
  final int track; // realm index (Qi) or body stage index (body)
  final int from;
  int to;
  bool auto;
  /// Board fixtures keep it on screen for the screenshot.
  bool sticky = false;
  DateTime at = DateTime.now();
  LevelBanner(this.body, this.track, this.from, this.to, this.auto);
}

/// F71 loot / notice row ("+1,240 Spirit Stones", "Earth Bracers T3", "+3 Beast Core T3").
class LaneRow {
  final String kind; // stones | item | notice
  final String text;
  final String? icon, frame, count;
  final bool isNew, sticky;
  final DateTime at = DateTime.now();
  LaneRow(this.kind, this.text, {this.icon, this.frame, this.count, this.isNew = false, this.sticky = false});
}

class ModalQueue {
  final List<ModalEntry> _q = [];
  int _seq = 0;
  LevelBanner? banner;
  final List<LaneRow> rows = [];
  /// The F71 quest-complete toast (no quest system in the core yet: fixtures only).
  Map<String, dynamic>? quest;

  static const tipSeconds = 8, bannerSeconds = 4, rowSeconds = 5;

  List<ModalEntry> get entries => List.unmodifiable(_q);

  /// The entry shown now: lowest priority value; within the player's flow the newest, else the oldest.
  ModalEntry? get head {
    final now = DateTime.now();
    _q.removeWhere((e) => e.board == 'tip' && now.difference(e.at).inSeconds >= tipSeconds && e.d['sticky'] != true);
    ModalEntry? best;
    for (final e in _q) {
      if (best == null || e.priority < best.priority ||
          (e.priority == best.priority && (e.priority == ModalPri.flow ? e.seq > best.seq : e.seq < best.seq))) {
        best = e;
      }
    }
    return best;
  }

  /// The blocking modal to draw (null when only a tip, or nothing, is queued).
  ModalEntry? get modal {
    final h = head;
    return h == null || h.board == 'tip' ? null : h;
  }

  /// The tip to show in the toast lane (only when nothing blocks).
  ModalEntry? get tip {
    final h = head;
    return h != null && h.board == 'tip' ? h : null;
  }

  ModalEntry open(String board, {Map<String, dynamic> d = const {}, int pri = ModalPri.flow}) {
    final e = ModalEntry(board, d, pri, _seq++);
    _q.add(e);
    return e;
  }

  void close(ModalEntry e) => _q.remove(e);
  void closeBoards(Set<String> boards) => _q.removeWhere((e) => boards.contains(e.board));
  bool isOpen(String board) => _q.any((e) => e.board == board);
  ModalEntry? find(String board) {
    for (final e in _q.reversed) {
      if (e.board == board) return e;
    }
    return null;
  }

  void clear() {
    _q.clear();
    banner = null;
    rows.clear();
    quest = null;
  }

  void addRow(LaneRow r) {
    rows.add(r);
    while (rows.length > 3) {
      rows.removeAt(0);
    }
  }

  /// Live lane rows (expired ones dropped).
  List<LaneRow> get liveRows {
    final now = DateTime.now();
    rows.removeWhere((r) => !r.sticky && now.difference(r.at).inSeconds >= rowSeconds);
    return rows;
  }

  LevelBanner? get liveBanner {
    final b = banner;
    if (b == null) return null;
    if (!b.sticky && DateTime.now().difference(b.at).inMilliseconds > bannerSeconds * 1000) banner = null;
    return banner;
  }

  void _levelUp(bool body, int track, int level, bool auto) {
    final b = liveBanner;
    if (b != null && b.body == body && b.track == track && b.to == level - 1) {
      b.to = level;
      b.auto = b.auto && auto;
      b.at = DateTime.now();
    } else {
      banner = LevelBanner(body, track, level - 1, level, auto);
    }
  }

  /// Called by GameController._route for every SimEvent (before its own audio / battle routing).
  void onEvent(SimEvent e, Sim sim) {
    final d = e.d;
    switch (e.type) {
      case 'levelUp':
        _levelUp(false, d['realm'] as int, d['level'] as int, d['auto'] == true);
      case 'bodyUp':
        _levelUp(true, d['stage'] as int, d['layer'] as int, d['auto'] == true);
      case 'realmUp':
        open('F06', d: {...d, 'kind': 'realm', 'qiMax': sim.s.qiMax}, pri: ModalPri.realm);
      case 'bodyStageUp':
        open('F06', d: {...d, 'kind': 'body'}, pri: ModalPri.realm);
      case 'btFail':
        switch (d['kind']) {
          case 'pool':
            open('F07', d: {...d, 'track': 'qi', 'realm': sim.s.realm, 'level': sim.s.level, 'qiMax': sim.s.qiMax});
          case 'body':
            open('F07', d: {...d, 'track': 'hp', 'stage': sim.s.bodyStage, 'layer': sim.s.bodyLayer, 'hpMax': sim.hpMaxEff});
          case 'roll':
            open('F08', d: {...d, 'realm': sim.s.realm});
        }
      case 'unlocked':
        final ids = (d['ids'] as List).cast<String>();
        if (d['card'] != null) {
          open('F69', d: d, pri: ModalPri.unlock);
        } else {
          for (final id in ids) {
            addRow(LaneRow('notice', unlockById(id).name, icon: 'unlock'));
          }
        }
      case 'groundUnlocked':
        open('F70', d: d, pri: ModalPri.ground);
      case 'tribulationPending':
        if (!isOpen('F21')) open('F21', d: d);
        final p = sim.tribulationPreview();
        if (p != null && p.bodyWeak) open('tip', d: {'kind': 'bodyWeak'}, pri: ModalPri.tip);
      case 'tribStrike':
        final f = find('F22');
        if (f != null) {
          f.d['lastDamage'] = d['damage'];
          f.d['strike'] = d['n'];
        }
      case 'tribulationWon':
      case 'tribulationLost':
        final f = find('F22');
        if (f != null) {
          f.d['result'] = e.type == 'tribulationWon' ? 'won' : 'lost';
          f.d['resultAt'] = DateTime.now().millisecondsSinceEpoch;
          f.d.addAll(d);
        }
      case 'tribPostponed':
        closeBoards({'F21', 'F22'});
    }
  }
}
