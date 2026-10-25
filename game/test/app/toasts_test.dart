// F71A toasts (ui/modals/toast_center.dart): tiers and seals, merges, gains, and short lines.

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/app/ui/modals/modal_queue.dart';
import 'package:idle_cultivation/app/ui/modals/toast_center.dart';
import 'package:idle_cultivation/core/model.dart';
import 'package:idle_cultivation/core/sim.dart';

void main() {
  late ToastCenter c;
  final sounds = <String>[];
  setUp(() {
    c = ToastCenter()..sound = sounds.add;
    sounds.clear();
  });

  test('progress: zone cleared stamps the zone number, repeats merge into "×2"', () {
    c.notice({'kind': 'zone', 'text': 'Zone cleared', 'zone': 3, 'label': 'Zone 3 cleared', 'detail': 'Bamboo Edge cleared · onward'});
    c.notice({'kind': 'zone', 'text': 'Zone cleared', 'zone': 3});
    expect(c.queue.length, 1);
    final s = c.current!;
    expect((s.tier, s.seal, s.text, s.count, s.muted), (ToastTier.progress, '三', 'Zone cleared', 2, false));
    expect(s.semantics, 'Zone 3 cleared');
    expect(sounds, ['ui_stamp']);
    expect(c.log.first.text, 'Bamboo Edge cleared · onward', reason: 'the detail goes to the log');
  });

  test('setback: a failed breakthrough takes the muted seal and shows Insight +1 as its chip', () {
    c.notice({'kind': 'btFail', 'text': 'Breakthrough failed', 'gains': {'insight': 1}});
    final s = c.current!;
    expect((s.tier, s.seal, s.muted, s.chipIcon, s.chipText), (ToastTier.setback, '破', true, 'insight', '+1'));
    expect(c.gains, isEmpty, reason: 'the chip carries the gain');
  });

  test('resource gains: no strip, icon + number flying to the counter', () {
    c.notice({'kind': 'loot', 'text': '', 'gains': {'stones': 1200.0, 'jade': 5}});
    expect(c.current, isNull);
    expect([for (final g in c.gains) (g.amount, g.target)], [('+1.2K', 'stones'), ('+5', 'jade')]);
  });

  test('log only: a repeat boss kill and back-to-battle make no strip', () {
    c.notice({'kind': 'boss', 'text': 'Boss defeated'});
    c.notice({'kind': 'resume', 'text': 'Back to battle'});
    expect(c.current, isNull);
    expect(c.log.length, 2);
  });

  test('info strips stay quiet (their action plays its own sound); errors take the muted seal', () {
    c.notice({'kind': 'info', 'text': 'Queue full (5)', 'tone': 'error'});
    final s = c.current!;
    expect((s.tier, s.seal, s.muted), (ToastTier.setback, '缺', true));
    c.dismiss(s);
    c.notice({'kind': 'info', 'text': 'Sorted by tier'});
    expect(c.current!.tier, ToastTier.info);
    expect(sounds, ['ui_stamp'], reason: 'only the error strip stamped');
  });

  test('one strip at a time: the next starts when the first ran out; stale ones are dropped', () {
    c.notice({'kind': 'unlock', 'text': 'Copper Skin unlocked'});
    c.notice({'kind': 'heal', 'text': 'Injuries healed'});
    expect(c.current!.text, 'Copper Skin unlocked');
    c.current!.shown = DateTime.now().subtract(const Duration(milliseconds: ToastCenter.showMs + 10));
    expect(c.current!.text, 'Injuries healed');
  });

  test('chained level ups merge into one strip: "Golden Core 4 → 6"', () {
    final q = ModalQueue();
    final sim = Sim(GameState());
    q.onEvent(SimEvent('levelUp', {'realm': 4, 'level': 5}), sim);
    q.onEvent(SimEvent('levelUp', {'realm': 4, 'level': 6}), sim);
    expect(q.toasts.queue.single.text, 'Golden Core 4 → 6');
    expect(q.toasts.queue.single.seal, '升');
  });

  test('every toast line the sim emits is short (at most 4 words)', () {
    final long = <String>[];
    for (final f in Directory('lib/core').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      for (final m in RegExp(r"notice\('\w+', '([^']*)'").allMatches(f.readAsStringSync())) {
        final words = m[1]!.replaceAll(RegExp(r'\$\{[^}]*\}'), 'x').replaceAll('·', ' ').split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
        if (words > 4) long.add(m[1]!);
      }
    }
    expect(long, isEmpty);
  });
}
