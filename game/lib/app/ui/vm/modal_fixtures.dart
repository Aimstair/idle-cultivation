// Board fixtures of the modal boards (dev only, `?board=F03` ... `?board=F71`): the nearest real M1
// state to each board's sample. The boards' sample runs at GC 9 -> Nascent Soul with Tribulation II
// (six strikes), which is past the M1 ceiling; the fixtures use the M1 equivalent, FE 9 -> Golden Core
// with Tribulation I (three strikes), so every number on screen comes from the sim.

import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../controller.dart';
import '../kit/art.dart';
import '../modals/modal_queue.dart';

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
    case 'F04':
      _gc4(st);
      st.qi = 290e3;
      st.injuries.add(Injury(InjuryType.qiDeviation, 161));
      sim.addItem('qi_recovery_pill', count: 4);
      q.open('F04', d: {'track': 'qi'});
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
      q.open('F07', d: {'track': 'qi', 'had': 290e3, 'need': sim.qiCost, 'realm': 4, 'level': 4, 'qiMax': st.qiMax, 'stacks': 1});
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
      st.hpMax = 12.4e3 / sim.masteryMult('hp');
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
    case 'F71':
      _gc4(st);
      st.level = 5;
      st.qi = st.qiMax * .6;
      q.banner = LevelBanner(false, 4, 4, 5, true)..sticky = true;
      q.open('tip', d: {'kind': 'site', 'id': 'moonlit_lake_pavilion', 'sticky': true}, pri: ModalPri.tip);
      q.addRow(LaneRow('stones', '+<b>1,240</b> Spirit Stones', sticky: true));
      q.addRow(LaneRow('item', 'Earth Bracers T3', icon: Art.ui('items/armor/bracers_t3'), frame: Art.ui('kit/rarity/rarity_earth'), isNew: true, sticky: true));
      q.addRow(LaneRow('item', '+3 <b>Beast Core</b> T3', icon: Art.ui('items/materials/beast_core'), frame: Art.ui('kit/rarity/rarity_spirit'), count: '3',
          sticky: true));
      q.quest = {'text': 'Defeat 200 monsters', 'reward': '+2.5K'};
  }
}

/// Golden Core 4 at the Moonlit Lake Pavilion with the Water method (the boards' sample save).
void _gc4(GameState st) {
  st
    ..realm = 4
    ..level = 4
    ..qiMax = 462e3
    ..qi = 296e3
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
