// `?board=` states of the M2 long-arc boards (F19 Trial Tower, F24 Past-Life Perks, F62 opening
// cutscene frames, F65 Memory Fragments) on the boards' sample save (Lin Yue, Golden Core 4, Iron
// Bone 6: the LifeFixture base). Screens show live numbers; only the inputs are set here:
//   F19  floor 37 this week, best 37, checkpoint 10, floors ever cleared 41.
//   F24  Life 3 (2 rebirths), 4 Karma of 11 earned, Merchant's Memory 2 · Steady Palm 1 · Lingering Qi 2,
//        the Fortune branch with Disciplined Routine selected.
//   F62  F62 / F62A = frame 1, F62B = frame 2, F62C = frame 3, F62D = frame 4 (the title card).
//   F65  Golden Core reached: fragments I-IV remembered, IV open.
//   F65V Void Breaking reached: fragments I-VII remembered, VII open (the v1.0 story's last fragment).

import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../controller.dart';
import 'life_fixture.dart';

abstract final class ArcFixture {
  static const demos = {
    'F19': 'arc:F19', 'F24': 'arc:F24', 'F65': 'arc:F65', 'F65V': 'arc:F65V',
    'F62': 'arc:F62A', 'F62A': 'arc:F62A', 'F62B': 'arc:F62B', 'F62C': 'arc:F62C', 'F62D': 'arc:F62D',
  };

  static void apply(GameController g, String demo) {
    final board = demo.substring(4);
    LifeFixture.apply(g, 'life:F40'); // the sample save (time stands still: g.timeScale = 0)
    final st = g.state;
    final sim = g.sim;
    switch (board) {
      case 'F19':
        st.tw
          ..week = weekIndex(DateTime.now().millisecondsSinceEpoch)
          ..weekBest = 37
          ..checkpoint = 10
          ..bestEver = 41;
        st.towerFloor = 37;
        g.initialRoute = '/tower';
      case 'F24':
        st.rebirths = 2;
        st.km
          ..karma = 4
          ..earned = 11;
        st.km.perks.addAll({'merchants_memory': 2, 'steady_palm': 1, 'lingering_qi': 2});
        g.initialRoute = '/karma?branch=fortune&sel=disciplined_routine';
      case 'F65':
        st.km.memSeen = 4;
        g.initialRoute = '/memory';
      case 'F65V':
        st
          ..realm = 7
          ..level = 2
          ..bestLadder = ladderPos(7, 2);
        st.km.memSeen = 7;
        g.initialRoute = '/memory';
      default: // F62A-D
        st.realm = 0;
        st.level = 1;
        g.initialRoute = '/intro?frame=${'ABCD'.indexOf(board.substring(3)) + 1}';
    }
    sim.invalidateGear();
  }
}
