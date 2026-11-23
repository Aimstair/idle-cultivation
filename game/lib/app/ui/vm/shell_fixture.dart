// Board fixtures for the shell boards (dev builds only, `?board=F50` ... `?board=F67`). The controller
// loads the boards' sample save (Lin Yue, Golden Core 4, 48.2K stones, 320 Jade) and hands over here;
// this sets what each board shows and opens its route or modal. The sim is frozen (timeScale 0; add
// `&live=1` to let it run). F64 starts a fresh Meridian Opening 1 save with the tutorial on.

import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../controller.dart';
import 'onboarding.dart';

abstract final class ShellFixture {
  static void apply(GameController g, String board) {
    final live = Uri.base.queryParameters['live'] == '1';
    final st = g.state;
    final sim = g.sim;
    g.timeScale = live ? 1 : 0;
    // past the guardrails: day 3 of play, an hour in (Daily Chest ready, offers allowed)
    st.installDay = sim.today - 2;
    st.playSeconds = 3600;
    switch (board) {
      case 'F50':
        g.initialRoute = '/shop/featured';
      case 'F51':
        g.initialRoute = '/shop/jade';
      case 'F57':
        sim.daily['pavRefresh'] = 1;
        g.initialRoute = '/shop/jadeshop';
      case 'F52':
        g.modals.open('F52');
      case 'F66':
        g.modals.open('F66');
      // F72 login calendar: Newcomer day 4 (days 1-3 claimed), Monthly cycle 2 day 12, Monthly day 28 (the choice)
      case 'F72A' || 'F72B' || 'F72C':
        final q = st.qst;
        q.lgDay = sim.today - 1;
        if (board == 'F72A') {
          q.lgN = 3;
          q.lgLastNewcomer = true;
        } else {
          q.lgN = 7;
          q.lgM = board == 'F72B' ? 11 : 27;
          q.lgCycle = board == 'F72B' ? 1 : 0;
        }
        g.modals.open('F72');
      case 'F67':
        st.autoBtOwned = true;
        st.autoBtOn = true;
        g.initialRoute = '/settings';
      case 'F63':
        g.initialRoute = '/create';
      case 'F64':
        final f = GameState()
          ..name = 'Lin Yue'
          ..activity = Activity.meditate;
        g.state = f;
        g.sim = Sim(f);
        f.qi = g.sim.qiCost * .3; // the first pool, not yet covering the first cost (board: 12 / 40)
        f
          ..tutorialSkipped = false
          ..tutorialStep = 0;
        ShellDirector.fixtureTutorial = true;
      // later tutorial steps: 4 Battle (MO 5, Hub), 5 the fighter bars (Battle), 6 Train (QC 1, Hub)
      case 'F64B' || 'F64C' || 'F64D':
        final f = GameState()
          ..name = 'Lin Yue'
          ..level = board == 'F64D' ? 1 : 5
          ..realm = board == 'F64D' ? 1 : 0
          ..activity = board == 'F64C' ? Activity.battle : Activity.meditate;
        if (board == 'F64D') {
          f.bodyStage = 0;
          f.bodyLayer = 1;
        }
        g.state = f;
        g.sim = Sim(f);
        f
          ..tutorialSkipped = false
          ..tutorialStep = board == 'F64B' ? 3 : board == 'F64C' ? 4 : 5;
        ShellDirector.fixtureTutorial = true;
    }
  }
}
