// The overlay queue (M1-PLAN §2.7): modals are entries in a priority queue fed by SimEvents through
// the controller, so cards never stack. Order: the player's own flow (F03/F04/F05/F07/F08 and the
// tribulation F21/F22, newest on top) -> realm reached F06 -> unlock card F69 -> ground card F70 ->
// tips (non-blocking, drawn in the F71 toast lane). The F71A seal strips and resource gains are a
// separate lane that never blocks ([toasts], toast_center.dart).

import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../vm/modal_vm.dart' show realmAt, bodyStageAt;
import 'toast_center.dart';

abstract final class ModalPri {
  static const flow = 0, realm = 1, unlock = 2, ground = 3, tip = 4;
  /// The login calendar (F72) opening by itself: after the cards above, before the tips.
  static const login = ground;
}

class ModalEntry {
  final String board; // F03 ... F70, or 'tip'
  final Map<String, dynamic> d;
  final int priority, seq;
  final DateTime at = DateTime.now();
  ModalEntry(this.board, Map<String, dynamic> d, this.priority, this.seq) : d = Map.of(d);
}

/// An info line for the toast lane (the older F71 row API; gains go through [ToastCenter.gainAll]).
class LaneRow {
  final String kind; // notice
  final String text;
  final String? icon;
  LaneRow(this.kind, this.text, {this.icon});
}

class ModalQueue {
  final List<ModalEntry> _q = [];
  int _seq = 0;
  /// The F71A toast lane: seal strips (progress, setback, info) and resource gains.
  final toasts = ToastCenter();

  static const tipSeconds = 8;

  List<ModalEntry> get entries => List.unmodifiable(_q);

  /// The entry shown now: lowest priority value; within the player's flow the newest, else the oldest.
  /// A tip goes once it has been on screen [tipSeconds] (time it waited behind a seal strip, a modal or
  /// a screen without a lane does not count: [tipSeen]).
  ModalEntry? get head {
    _q.removeWhere((e) => e.board == 'tip' && (e.d['seenMs'] as int? ?? 0) >= tipSeconds * 1000 && e.d['sticky'] != true);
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

  /// The toast lane drew [tip] this frame: adds the time since its last frame to its on-screen time (a
  /// gap over a second means it was hidden, so it only restarts the count). Returns when this
  /// showing began, for the strip's entrance.
  DateTime tipSeen(ModalEntry tip) {
    final now = DateTime.now();
    final last = tip.d['lastSeen'] as DateTime?;
    final gap = last == null ? 1 << 30 : now.difference(last).inMilliseconds;
    if (gap <= 1000) {
      tip.d['seenMs'] = (tip.d['seenMs'] as int? ?? 0) + gap;
    } else {
      tip.d['showFrom'] = now;
    }
    tip.d['lastSeen'] = now;
    return tip.d['showFrom'] as DateTime;
  }

  ModalEntry open(String board, {Map<String, dynamic> d = const {}, int pri = ModalPri.flow}) {
    final e = ModalEntry(board, d, pri, _seq++);
    _q.add(e);
    onChange?.call(board, true);
    return e;
  }

  /// Told when an entry opens or closes (the controller plays the open / close sound, 11-Audio §6).
  void Function(String board, bool opened)? onChange;

  void close(ModalEntry e) {
    if (_q.remove(e)) onChange?.call(e.board, false);
  }

  void closeBoards(Set<String> boards) {
    final n = _q.length;
    _q.removeWhere((e) => boards.contains(e.board));
    if (_q.length < n) onChange?.call(boards.first, false);
  }
  bool isOpen(String board) => _q.any((e) => e.board == board);
  ModalEntry? find(String board) {
    for (final e in _q.reversed) {
      if (e.board == board) return e;
    }
    return null;
  }

  void clear() {
    _q.clear();
    toasts.clear();
  }

  /// An info strip (seal 示); [LaneRow.icon] 'unlock' stamps 開 as progress, 'error' the muted 缺.
  void addRow(LaneRow r) => toasts.push(switch (r.icon) {
        'unlock' => SealToast(ToastTier.progress, '開', r.text),
        'error' => SealToast(ToastTier.setback, '缺', r.text),
        _ => SealToast(ToastTier.info, '示', r.text),
      });

  /// Level up (seal 升): "Golden Core 6"; chained breakthroughs merge into one ("Golden Core 4 → 6").
  void _levelUp(bool body, int track, int level, bool auto) {
    final name = body ? bodyStageAt(track).name : realmAt(track).name;
    toasts.push(SealToast(ToastTier.progress, '升', '$name $level', key: 'lv|$body|$track')..d['from'] = level - 1,
        merge: (x) => x.text = '$name ${x.d['from']} → $level');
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
            final name = unlockById(id).name;
            toasts.push(SealToast(ToastTier.progress, '開', '$name unlocked', textOf: (t) => t.toastUnlocked(name)));
          }
        }
      case 'groundUnlocked':
        open('F70', d: d, pri: ModalPri.ground);
      case 'tribulationPending':
        if (!isOpen('F21')) open('F21', d: d);
        final p = sim.tribulationPreview();
        if (p != null && p.bodyWeak) open('tip', d: {'kind': 'bodyWeak'}, pri: ModalPri.tip);
      // Tribulation IV, the Heart Demon Trial (F22 draws the duel from these): the mirror's bar, the
      // hits of both sides (sim fight time, for the floating numbers) and the phase beat
      case 'tribStart':
        final f = find('F22');
        if (f != null && d['mirror'] == true) {
          f.d['mirrorHp'] = d['mirrorHp'];
          f.d['mirrorHpMax'] = d['mirrorHpMax'];
          f.d['heartWard'] = d['heartWard'];
          f.d['hits'] = <Map<String, dynamic>>[];
          f.d['phase'] = 1;
        }
      case 'hit':
        final f = sim.trib?.def.mirror == true ? find('F22') : null;
        if (f != null) {
          final hits = (f.d['hits'] as List?) ?? (f.d['hits'] = <Map<String, dynamic>>[]);
          final n = (f.d['hitN'] as int? ?? 0) + 1;
          f.d['hitN'] = n;
          hits.add({'amount': d['amount'], 'mirror': d['mirror'] == true, 'crit': d['crit'] == true, 'dodged': d['dodged'] == true || d['miss'] == true,
            'at': sim.fightTime, 'k': n});
          while (hits.length > 10) {
            hits.removeAt(0);
          }
          f.d['mirrorHp'] = sim.trib?.mirror?.hp;
        }
      case 'tribPhase':
        final f = find('F22');
        if (f != null) {
          f.d['phase'] = d['phase'];
          f.d['phaseAt'] = sim.fightTime;
        }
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
