// What a tap on the Hub's Breakthrough plaque (F01) and the Train screen's Breakthrough plaque (F02)
// does (14-UI-Tutorial §2.1 / §2.2, F09): levels 1-8 start a breakthrough run at once on F09 (it drains
// the pool; there is no affordability check, the player finds out); level 9 opens the gate modal (F03 /
// F05) first; a pending tribulation opens F21; a run left within its grace is resumed.

import '../../../core/sim.dart';
import '../../controller.dart';

/// Starts a run (or resumes the one left within its grace) and shows F09. False when blocked.
bool startBreakthroughRun(GameController g, {required bool body, bool ad = false}) {
  final r = g.sim.btRun;
  if (r != null && r.running) {
    if (r.body != body) {
      g.audio.sfx('ui_error');
      return false;
    }
  } else {
    late String? why;
    g.act((sm) => why = sm.startBreakthrough(body: body, ad: ad));
    if (why != null) {
      g.audio.sfx('ui_error');
      return false;
    }
  }
  g.router?.push('/breakthrough');
  return true;
}

void openQiBreakthrough(GameController g) {
  final sim = g.sim;
  if (sim.btRun?.running == true) {
    startBreakthroughRun(g, body: sim.btRun!.body);
    return;
  }
  switch (sim.qiStatus) {
    case BtStatus.tribulation:
      if (!g.modals.isOpen('F21')) g.modals.open('F21');
    case BtStatus.ready || BtStatus.short when g.state.level < 9:
      startBreakthroughRun(g, body: false);
      return;
    default:
      g.modals.open('F03'); // the gate (pills, ad, chance) or the sealed gate at the M1 ceiling
  }
  g.act((_) {}, sfx: 'ui_tap');
}

void openBodyBreakthrough(GameController g) {
  final sim = g.sim;
  if (sim.btRun?.running == true) {
    startBreakthroughRun(g, body: sim.btRun!.body);
    return;
  }
  final st = sim.bodyStatus;
  if (st == BtStatus.locked) {
    g.audio.sfx('ui_error');
    return;
  }
  if (g.state.bodyLayer < 9) {
    startBreakthroughRun(g, body: true);
    return;
  }
  g.modals.open('F05');
  g.act((_) {}, sfx: 'ui_tap');
}
