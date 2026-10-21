// What a tap on the Hub's Breakthrough plaque (F01) and the Train screen's Temper Through plaque
// (F02) does (14-UI-Tutorial §2.1 / §2.2, VESSEL-V2): levels 1-8 break through at once when the pool
// covers the cost (tap again to chain); a short attempt shows F04 first (the cost is revealed only
// there); level 9 opens the gate modal (F03 / F05); a pending tribulation opens F21.

import '../../../core/sim.dart';
import '../../controller.dart';

void openQiBreakthrough(GameController g) {
  final sim = g.sim;
  switch (sim.qiStatus) {
    case BtStatus.tribulation:
      if (!g.modals.isOpen('F21')) g.modals.open('F21');
    case BtStatus.ready when g.state.level < 9:
      g.act((sm) => sm.attemptQi());
      return;
    case BtStatus.short when g.state.level < 9:
      g.modals.open('F04', d: {'track': 'qi'});
    default:
      g.modals.open('F03'); // gate (ready, short, pill missing) or the sealed gate at the M1 ceiling
  }
  g.act((_) {}, sfx: 'ui_tap');
}

void openBodyBreakthrough(GameController g) {
  final sim = g.sim;
  final st = sim.bodyStatus;
  if (st == BtStatus.locked) {
    g.audio.sfx('ui_error');
    return;
  }
  if (g.state.bodyLayer < 9) {
    if (st == BtStatus.ready) {
      g.act((sm) => sm.attemptBody());
      return;
    }
    g.modals.open('F04', d: {'track': 'hp'});
  } else {
    g.modals.open('F05');
  }
  g.act((_) {}, sfx: 'ui_tap');
}
