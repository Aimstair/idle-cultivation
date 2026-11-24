// F71A toasts (design/canvas/F71A_ToastSeal.dc.html), the model. Importance tiers:
//  - progress (zone cleared, level up, unlocks, quest complete, rare loot): one ink strip under the top
//    bar with a vermilion seal stamped on its left, one short line, one at a time; repeats merge ("×2");
//  - setback (failed breakthrough, defeat, fallback): the same strip with the muted seal and an optional
//    reward chip (icon + number);
//  - info (tips, "not enough ..."): the same strip, short; errors take the muted seal;
//  - resource gains (Spirit Stones, Jade, Qi, items): no text, icon + "+N" flying from the hero to its
//    counter; ambient gains (taps, ticks, common loot) get nothing.
// The detail sentences the old toasts carried go to [ToastCenter.log]. Drawn by f71_toasts.dart.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../l10n/app_localizations.dart';
import '../kit/art.dart';
import '../kit/tokens.dart' show fmtGain;

enum ToastTier { progress, setback, info }

/// One seal-stamp strip.
class SealToast {
  final ToastTier tier;
  final String seal; // one hanzi
  String text;
  final String Function(L10n t)? textOf; // a localised line, resolved when drawn
  String? semantics;
  final String Function(L10n t)? semanticsOf;
  final String key; // repeats with the same key merge
  final bool muted;
  String? chipIcon, chipText; // the optional reward chip (setbacks)
  final String? action; // a small action pill (tips)
  final String Function(L10n t)? actionOf;
  final void Function(BuildContext context)? onTap; // a tappable strip (quest complete: claim; tips: the action)
  int count = 1;
  final Map<String, Object?> d = {}; // what a merge needs (a level chain's first level)
  final DateTime queued = DateTime.now();
  DateTime? shown;
  bool sticky = false; // board fixtures keep it on screen
  /// How long it shows (ms): [ToastCenter.showMs], longer for a strip that rides a screen change (the retreat).
  final int ms;
  SealToast(this.tier, this.seal, this.text,
      {this.textOf, this.semantics, this.semanticsOf, String? key, bool? muted, this.chipIcon, this.chipText, this.action, this.actionOf, this.onTap,
      this.ms = ToastCenter.showMs})
      : key = key ?? '$seal|$text',
        muted = muted ?? tier == ToastTier.setback;

  String line(L10n t) => textOf?.call(t) ?? text;
  String? label(L10n t) => semanticsOf?.call(t) ?? semantics;
  String? actionLine(L10n t) => actionOf?.call(t) ?? action;
}

/// One resource gain: [icon] + "+N", flying from the hero to its counter ([target]: stones | jade | qi),
/// or rising in place when the screen has no counter for it.
class GainFly {
  final String icon, amount, label;
  final String? target;
  final Color color;
  final DateTime at;
  final int slot; // stagger and spread within a batch
  bool sticky = false;
  double? frozen; // board fixtures: the flight's progress 0..1, held still
  bool arrived = false;
  GainFly(this.icon, this.amount, this.label, {this.target, required this.color, required this.at, this.slot = 0});
}

class ToastCenter {
  final List<SealToast> _queue = [];
  final List<GainFly> gains = [];
  /// Every notice with its detail line, newest last (the toasts themselves stay short).
  final List<({DateTime at, String kind, String text})> log = [];
  /// The sound hook (wired by the controller): 'ui_stamp' when a seal lands, 'gain_arrive' at a counter.
  void Function(String id)? sound;

  /// A strip shows 2.5 s; one waiting longer than [staleMs] (no lane on screen) is dropped.
  static const showMs = 2500, staleMs = 8000, flyMs = 1400, staggerMs = 160;

  List<SealToast> get queue => List.unmodifiable(_queue);

  void clear() {
    _queue.clear();
    gains.clear();
  }

  void addLog(String kind, String text) {
    if (text.isEmpty) return;
    log.add((at: DateTime.now(), kind: kind, text: text));
    if (log.length > 60) log.removeAt(0);
  }

  /// Queues a strip; a repeat of the one showing or waiting merges into it ("×2").
  SealToast push(SealToast t, {void Function(SealToast into)? merge}) {
    for (final x in _queue) {
      if (x.key == t.key) {
        if (merge != null) {
          merge(x);
        } else {
          x.count++;
        }
        // keep a merged strip up for another full read, without replaying its entrance
        if (x.shown != null) x.shown = DateTime.now().subtract(const Duration(milliseconds: 450));
        return x;
      }
    }
    _queue.add(t);
    // a long backlog keeps the progress lines; info goes first
    while (_queue.length > 4) {
      final i = _queue.indexWhere((x) => x.shown == null && x.tier == ToastTier.info);
      _queue.removeAt(i >= 0 ? i : (_queue.first.shown != null ? 1 : 0));
    }
    return t;
  }

  /// The strip on screen now (starts the next one when the last ran out).
  SealToast? get current {
    final now = DateTime.now();
    while (_queue.isNotEmpty) {
      final h = _queue.first;
      final s = h.shown;
      if (s == null) {
        if (!h.sticky && now.difference(h.queued).inMilliseconds > staleMs) {
          _queue.removeAt(0);
          continue;
        }
        h.shown = now;
        // the seal lands (info strips stay quiet: the action that raised them plays its own sound)
        if (h.tier != ToastTier.info) sound?.call('ui_stamp');
        return h;
      }
      if (h.sticky || now.difference(s).inMilliseconds < h.ms) return h;
      _queue.removeAt(0);
    }
    return null;
  }

  void dismiss(SealToast t) => _queue.remove(t);

  // ------------------------------------------------------------------ sim notices

  /// The tier and seal of each notice kind (Sim.notice); kinds not listed are info (示). Kinds mapped to
  /// null are log only: a repeat boss kill, back to battle after a rest, gains-only notices.
  static const seals = <String, (ToastTier, String)?>{
    // progress
    'zone': (ToastTier.progress, '關'), 'bossUnlocked': (ToastTier.progress, '王'), 'firstClear': (ToastTier.progress, '勝'),
    'unlock': (ToastTier.progress, '開'), 'levelUp': (ToastTier.progress, '生'), 'gift': (ToastTier.progress, '贈'),
    'petEvolved': (ToastTier.progress, '化'), 'pet': (ToastTier.progress, '寵'), 'heal': (ToastTier.progress, '愈'),
    'loot': (ToastTier.progress, '寶'), 'forge': (ToastTier.progress, '鍛'),
    // setbacks (muted seal)
    'injury': (ToastTier.setback, '傷'), 'btFail': (ToastTier.setback, '破'), 'defeat': (ToastTier.setback, '敗'),
    'fallback': (ToastTier.setback, '退'), 'bagFull': (ToastTier.setback, '滿'), 'upkeep': (ToastTier.setback, '退'),
    'error': (ToastTier.setback, '缺'), // f33 / f34 'not enough'
    // info
    'tribulation': (ToastTier.info, '劫'), 'fieldsReady': (ToastTier.info, '田'), 'event': (ToastTier.info, '慶'),
    'workerIdle': (ToastTier.info, '閒'), 'path': (ToastTier.info, '岔'), // D5 Void Labyrinth's paths
    // log only
    'boss': null, 'resume': null,
  };

  static const _numerals = '一二三四五六七八九十';

  /// A sim notice {kind, text, detail?, gains?, zone?, label?, tone?}: its strip (when it has a line and is not log only)
  /// and its gains (flying; a setback or gift shows its first gain as the strip's chip instead).
  void notice(Map<String, dynamic> d) {
    final kind = '${d['kind']}', text = '${d['text'] ?? ''}';
    addLog(kind, '${d['detail'] ?? text}');
    final gm = d['gains'] is Map ? Map<String, num>.from(d['gains'] as Map) : const <String, num>{};
    final gains = gainsOf(gm);
    final known = seals.containsKey(kind);
    // tone (app notices): 'error' takes the muted 缺 seal, 'progress' the vermilion one
    final spec = switch (d['tone']) {
      'error' => (ToastTier.setback, '缺'),
      'progress' => (ToastTier.progress, kind == 'forge' ? '鍛' : '成'),
      _ => known ? seals[kind] : (ToastTier.info, '示'),
    };
    if (spec == null || text.isEmpty) {
      if (gains.isNotEmpty) gainAll(gains);
      return;
    }
    var seal = spec.$2;
    final z = d['zone'];
    if (kind == 'zone' && z is int && z >= 1 && z <= 10) seal = _numerals[z - 1];
    final t = SealToast(spec.$1, seal, text, semantics: d['label'] as String?);
    final chip = (kind == 'btFail' || kind == 'gift') && gains.isNotEmpty;
    if (chip) {
      final g = gains.first;
      t.chipIcon = gm.keys.first == 'insight' ? 'insight' : g.icon;
      t.chipText = g.amount;
    }
    push(t);
    if (gains.length > (chip ? 1 : 0)) gainAll(chip ? gains.sublist(1) : gains);
  }

  // ------------------------------------------------------------------ gains

  /// One batch of gains (they leave the hero one after another).
  void gainAll(List<({String icon, String amount, String label, String? target, Color color})> list) {
    final now = DateTime.now();
    gains.removeWhere((g) => !g.sticky && now.difference(g.at).inMilliseconds > flyMs + 1200);
    final busy = gains.where((g) => now.difference(g.at).inMilliseconds < staggerMs * 4).length;
    for (final (i, x) in list.indexed) {
      gains.add(GainFly(x.icon, x.amount, x.label, target: x.target, color: x.color,
          at: now.add(Duration(milliseconds: staggerMs * (i + busy))), slot: gains.length + i));
    }
    while (gains.length > 8) {
      gains.removeAt(0);
    }
  }

  /// Gains still flying (finished ones dropped).
  List<GainFly> liveGains(DateTime now) {
    gains.removeWhere((g) => !g.sticky && now.difference(g.at).inMilliseconds > flyMs + 200);
    return gains;
  }

  /// A gain reached its counter: the arrival sound, once per gain.
  void arrive(GainFly g) {
    if (g.arrived) return;
    g.arrived = true;
    sound?.call('gain_arrive');
  }
}


/// The screen-reader line of a gain ("+1.2K Spirit Stones"): [label] is gainsOf's '@stones' / '@jade' /
/// '@qi' / '@insight' / '@karma' / `@item:<id>`, resolved in the player's language when it is read.
String gainLabel(L10n t, String amount, String label) {
  final n = amount.startsWith('+') ? amount.substring(1) : amount;
  return switch (label) {
    '@stones' => t.shStonesGained(n),
    '@jade' => t.shJadeGained(n),
    '@qi' => t.nePlusQi(n),
    '@insight' => t.gnInsight(n),
    '@karma' => t.gnKarma(n),
    _ when label.startsWith('@item:') => t.gnItem(n, items[label.substring(6)]?.name ?? label.substring(6)),
    _ => label,
  };
}

/// Gains from a reward map (core keys: stones, jade, qi, insight, karma, or an item id); the label is a
/// language-free tag ([gainLabel]).
List<({String icon, String amount, String label, String? target, Color color})> gainsOf(Map<String, num> m) {
  String art(String p) => Art.ui(p);
  final out = <({String icon, String amount, String label, String? target, Color color})>[];
  m.forEach((k, v) {
    if (v <= 0) return;
    final n = '+${fmtGain(v.toDouble())}';
    switch (k) {
      case 'stones':
        out.add((icon: art('hub/cur_stone'), amount: n, label: '@stones', target: 'stones', color: const Color(0xFFFFF3D6)));
      case 'jade':
        out.add((icon: art('hub/cur_jade'), amount: n, label: '@jade', target: 'jade', color: const Color(0xFFB8FFE0)));
      case 'qi':
        out.add((icon: art('hub/cap_qi'), amount: n, label: '@qi', target: 'qi', color: const Color(0xFF9AF6FF)));
      case 'insight':
        out.add((icon: art('items/pills/pill_insight'), amount: n, label: '@insight', target: null, color: const Color(0xFFE6DCFF)));
      case 'karma':
        out.add((icon: art('hub/rebirth'), amount: n, label: '@karma', target: null, color: const Color(0xFFFFE7A0)));
      default:
        final d = items[k];
        if (d != null) out.add((icon: art(d.icon), amount: n, label: '@item:$k', target: null, color: const Color(0xFFFFF3D6)));
    }
  });
  return out;
}
