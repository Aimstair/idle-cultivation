// Board fixtures of the modal boards (dev only, `?board=F03` ... `?board=F71`): the nearest real M1
// state to each board's sample. The boards' sample runs at GC 9 -> Nascent Soul with Tribulation II
// (six strikes), which is past the M1 ceiling; the fixtures use the M1 equivalent, FE 9 -> Golden Core
// with Tribulation I (three strikes), so every number on screen comes from the sim.

import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../controller.dart';
import '../modals/modal_queue.dart';
import '../modals/toast_center.dart';
import 'quests_vm.dart' show pushQuestToast;

/// Sets [st] (already the controller's state) up for modal board [board] and queues its modal.
void applyModalFixture(GameController g, GameState st, String board) {
  final sim = g.sim;
  final q = g.modals;
  st
    ..stones = 48200
    ..jade = 320
    ..activity = Activity.meditate;
  switch (board) {
    case 'F03':
      _feGate(st, sim, qiCover: 1.06);
      st.insight = 1;
      sim.addItem('golden_core_pill', stats: {'grade': 2});
      sim.addItem('heart_calming_pill', count: 2);
      sim.setChancePill(0, 'heart_calming_pill');
      q.open('F03');
    case 'F03Q': // a gate without a roll (QC 9 -> Qi Sea): the compact scroll
      st
        ..realm = 1
        ..level = 9
        ..qi = 11.6e3 * Balance.unit;
      q.open('F03');
    // F09 breakthrough run states (the run is slowed 1000x so a capture holds still): F09 charging at
    // 45%, F09H hot at 93%, F09W success, F09F running dry, F09R a gate's roll, F09B body track
    case 'F09' || 'F09H' || 'F09W' || 'F09F' || 'F09R' || 'F09B':
      _gc4(st);
      st.realm = 1;
      st.level = 4;
      st.qiMax = qiCap(1, 4) * 2.4;
      st.qi = st.qiMax * .9;
      sim.addItem('swift_breath_pill', count: 3);
      sim.addItem('surging_qi_pill');
      sim.addItem('minor_qi_recovery_pill', count: 2);
      sim.addItem('healing_pill', count: 5);
      if (board == 'F09R') {
        _feGate(st, sim, qiCover: 1.4);
        sim.addItem('golden_core_pill', stats: {'grade': 2});
      }
      if (board == 'F09B') {
        st.bodyStage = 0;
        st.bodyLayer = 3;
        st.hpMax = hpCap(0, 3) * 2.4;
        st.hp = st.hpMax * .9;
      }
      if (board == 'F09F') {
        st.activity = Activity.battle; // base regen only, so the run really runs dry
        st.qi = qiCap(1, 4) * .05;
      }
      Tunables.apply({'bt_time_mult': board == 'F09W' || board == 'F09F' || board == 'F09R' ? 1 : 1000});
      sim.startBreakthrough(body: board == 'F09B');
      final r = sim.btRun!;
      if (board == 'F09W' || board == 'F09R') {
        r.p = 1 - 1e-6;
        r.paid = r.cost * r.p;
        if (board == 'F09W') st.qi -= r.paid;
        sim.step(combatTick);
      } else if (board == 'F09F') {
        sim.advance(btDuration(body: false, tier: 1, level: 4));
      } else {
        r.p = board == 'F09H' ? .93 : .45;
        r.paid = r.cost * r.p;
        if (board == 'F09H') sim.useBtPill('swift_breath_pill');
      }
      g.initialRoute = '/breakthrough';
    case 'F05':
      st
        ..realm = 4
        ..level = 6
        ..bodyStage = 1
        ..bodyLayer = 9
        ..activity = Activity.train
        ..trainGround = 'ember_hot_springs'
        ..unlockedGrounds = [...st.unlockedGrounds, 'ember_hot_springs'];
      st.hpMax = hpCap(1, 9) / sim.masteryMult('hp');
      st.hp = .91 * sim.bodyCost;
      sim.addItem('spirit_crystal', count: 20);
      sim.addItem('thunder_hawk_blood', count: 2);
      sim.addItem('marrow_pill');
      sim.addItem('healing_pill', count: 3);
      q.open('F05');
    case 'F06':
      st
        ..realm = 4
        ..level = 1
        ..bodyStage = 1
        ..bodyLayer = 9
        ..tribCleared = ['trib1'];
      st.qiMax = qiStartMax(4) * 1.4;
      st.qi = st.qiMax * .06;
      q.open('F06', d: {'kind': 'realm', 'realm': 4, 'from': 3, 'trib': 'trib1', 'firstClear': true, 'essence': 3, 'jade': 50}, pri: ModalPri.realm);
    case 'F07':
      _gc4(st);
      st.qi = 0;
      st.injuries.add(Injury(InjuryType.qiDeviation, 298));
      sim.addItem('mending_pill', count: 2);
      sim.addItem('qi_recovery_pill', count: 4);
      q.open('F07', d: {'track': 'qi', 'had': 290e3 * Balance.unit, 'need': sim.qiCost, 'realm': 4, 'level': 4, 'qiMax': st.qiMax, 'stacks': 1});
    case 'F08':
      _feGate(st, sim, qiCover: .5);
      st.insight = 2;
      sim.addItem('golden_core_pill', stats: {'grade': 2});
      sim.addItem('qi_recovery_pill', count: 4);
      final cost = sim.qiCost;
      q.open('F08', d: {'kind': 'roll', 'lost': .5 * cost, 'need': cost, 'insight': 2, 'pillsSpent': ['heart_calming_pill'], 'realm': 3});
    case 'F21':
    case 'F22':
      _feGate(st, sim, qiCover: .22 * 1.29 / 1.06);
      st.tribPending = 'trib1';
      // the body Tribulation I is tuned for (Iron Bone 5, ~12K Max HP), so the estimate is not a formality
      st.bodyLayer = 5;
      st.hpMax = 12.4e3 * Balance.unit / sim.masteryMult('hp');
      st.qi = .22 * st.qiMax;
      sim.addItem('lightning_ward_pill');
      // the board's 'Fair' estimate: current HP just above the expected damage, full HP comfortably above it
      final dmg = sim.tribulationPreview()?.totalDamage ?? 0;
      var best = dmg;
      for (var k = .25; k <= 1.3; k += .002) {
        final p = sim.tribulationPreview(hp: dmg * k)?.survival ?? 0;
        if ((p - .61).abs() < ((sim.tribulationPreview(hp: best)?.survival ?? 0) - .61).abs()) best = dmg * k;
      }
      st.hp = best;
      sim.addItem('healing_pill', count: 3);
      q.open('F21');
      if (board == 'F22') {
        st.hp = .82 * sim.hpMaxEff;
        sim.startTribulation();
        // run to 0.2 s after the second strike, then hold the frame (the sim is paused)
        var guard = 0;
        while (sim.trib != null && guard++ < 1000 && !(sim.trib!.strike >= 2 && sim.trib!.timer <= tribStrikeSeconds - .2)) {
          sim.step(combatTick);
        }
        sim.events.clear();
        final f = q.open('F22');
        f.d['lastDamage'] = sim.trib?.damage.last;
        g.timeScale = 0;
      }
    case 'F69':
      st
        ..realm = 3
        ..level = 1
        ..stones = 3100
        ..jade = 85;
      q.open('F69', d: {
        'card': 'routines',
        'ids': ['routines', 'loadouts', 'forging', 'dungeon_1', 'art_slot_2', 'woodcutting', 'daily_quests'],
        'realm': 3,
        'level': 1,
      }, pri: ModalPri.unlock);
    case 'F70':
      st
        ..realm = 1
        ..level = 3
        ..unlockedGrounds = [...st.unlockedGrounds, 'bamboo_hermitage']
        ..meditateGround = 'humble_hut';
      q.open('F70', d: {'id': 'bamboo_hermitage', 'usable': true, 'from': 'humble_hut'}, pri: ModalPri.ground);
    // F71A (design/canvas/F71A_ToastSeal.dc.html), held still: 1 progress, B resources mid-flight,
    // C setback with its reward chip, D a quest strip with Claim over a tip
    case 'F71' || 'F71B' || 'F71C' || 'F71D':
      _gc4(st);
      st.level = 5;
      st.qi = st.qiMax * .64;
      final c = q.toasts;
      void hold(Map<String, dynamic> d) {
        c.notice(d);
        for (final x in c.queue) {
          x.sticky = true;
        }
      }
      switch (board) {
        case 'F71':
          hold({'kind': 'zone', 'text': 'Zone cleared', 'zone': 3, 'label': 'Zone 3 cleared'});
        case 'F71B':
          c.gainAll(gainsOf({'jade': 5, 'stones': 1200, 'qi': 96 * Balance.unit}));
          for (final (i, x) in c.gains.indexed) {
            x
              ..sticky = true
              ..frozen = const [.36, .42, .5][i];
          }
        case 'F71C':
          hold({'kind': 'btFail', 'text': 'Breakthrough failed', 'gains': {'insight': 1}});
        default:
          pushQuestToast(g, {'kind': 'daily', 'id': 'dq_kill'});
          for (final x in c.queue) {
            x.sticky = true;
          }
          q.open('tip', d: {'kind': 'site', 'id': 'moonlit_lake_pavilion', 'sticky': true}, pri: ModalPri.tip);
      }
  }
}

/// Golden Core 4 at the Moonlit Lake Pavilion with the Water method (the boards' sample save).
void _gc4(GameState st) {
  st
    ..realm = 4
    ..level = 4
    ..qiMax = 462e3 * Balance.unit
    ..qi = 296e3 * Balance.unit
    ..bodyStage = 1
    ..bodyLayer = 6
    ..knownMethods = ['basic_breathing', 'azure_cloud']
    ..equippedMethod = 'azure_cloud'
    ..unlockedGrounds = [...st.unlockedGrounds, 'bamboo_hermitage', 'moonlit_lake_pavilion', 'ember_hot_springs']
    ..meditateGround = 'moonlit_lake_pavilion'
    ..trainGround = 'ember_hot_springs';
}

/// Foundation Establishment 9 at the gate to Golden Core, Iron Bone 9, current Qi = [qiCover] x the cost.
void _feGate(GameState st, Sim sim, {required double qiCover}) {
  st
    ..realm = 3
    ..level = 9
    ..bodyStage = 1
    ..bodyLayer = 9;
  st.hpMax = hpCap(1, 9) * .9;
  st.hp = .82 * sim.hpMaxEff;
  st.qiMax = qiCap(3, 9) * 1.06;
  st.qi = qiCover * qiCap(3, 9);
}
