// `?board=` states of the v1.0 ascent (realms 6-8, Nascent Soul -> Void Breaking; Jade Flesh and Golden
// Body) on the boards' sample save (Lin Yue: the LifeFixture base, time standing still). Only the inputs
// are set here; every number on screen is live:
//   NS     Hub at Nascent Soul 3, Silver Marrow 4, pets owned (Jade Rabbit active, Frost Qilin Cub passive).
//   VB     Hub at Void Breaking 5, Jade Flesh 7, three arts, a second method in slot 2.
//   VB9    Void Breaking 9: the sealed Mahayana gate (F03).
//   F03SF  Nascent Soul 9 at the Soul Formation gate: Soul Nurturing Pill (High) + Soul Lotus x3.
//   F05JF  Jade Flesh 9 at the Golden Body gate (Starsilver 30/30, Roc Blood 1/3, Salamander Heart 2/2).
//   F05GB  Golden Body 9: the sealed Diamond Vajra Body gate.
//   F06NS / F06SF / F06VB  realm reached after Tribulations II / III / IV.  F06JF  Jade Flesh reached.
//   F21T2 / F21T3 / F21T4  the pre-fight screens of Tribulations II, III (Paralysis), IV (Heart Demon).
//   F22T3  Tribulation III after its 5th strike (paralysed).  F22T4  the Heart Demon Trial in its 2nd bar.
//   F02GB  Train at Golden Body 3 with the six exercises.  F33VB  Techniques at Void Breaking (method slot 2).

import 'dart:math' as math;
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../controller.dart';
import '../modals/modal_queue.dart';
import 'life_fixture.dart';

abstract final class AscentFixture {
  static const demos = {
    'NS': 'asc:NS', 'VB': 'asc:VB', 'VB9': 'asc:VB9', 'F03SF': 'asc:F03SF', 'F05JF': 'asc:F05JF', 'F05GB': 'asc:F05GB',
    'F06NS': 'asc:F06NS', 'F06SF': 'asc:F06SF', 'F06VB': 'asc:F06VB', 'F06JF': 'asc:F06JF', 'F21T2': 'asc:F21T2', 'F21T3': 'asc:F21T3',
    'F21T4': 'asc:F21T4', 'F22T3': 'asc:F22T3', 'F22T4': 'asc:F22T4', 'F02GB': 'asc:F02GB', 'F33VB': 'asc:F33VB',
  };

  static void apply(GameController g, String demo) {
    final board = demo.substring(4);
    LifeFixture.apply(g, 'life:F40'); // the sample save (g.timeScale = 0)
    g.initialRoute = null;
    final st = g.state;
    final sim = g.sim;
    final q = g.modals;
    void setCount(String id, int n) {
      final have = sim.count(id);
      if (have > n) sim.removeItem(id, have - n);
      if (have < n) sim.addItem(id, count: n - have);
    }

    /// Realm [r] level [l] with Qi at [qiFill] of a Max that grew [grow] x past the realm's start.
    void realm(int r, int l, {double grow = 2.2, double qiFill = .7}) {
      st
        ..realm = r
        ..level = l
        ..bestLadder = math.max(st.bestLadder, ladderPos(r, l));
      st.qiMax = qiCap(r, l) * grow;
      st.qi = st.qiMax * qiFill;
    }

    /// Body stage [stage] layer [layer], Max HP ~[hpMax] (effective), HP at [hpFill].
    void body(int stage, int layer, {double? hpMax, double hpFill = .85}) {
      st
        ..bodyStage = stage
        ..bodyLayer = layer;
      final target = hpMax ?? hpCap(stage, layer) * 1.6;
      st.hpMax = target;
      for (var i = 0; i < 3; i++) {
        st.hpMax *= target / math.max(1, sim.hpMaxEff);
      }
      sim.invalidateGear();
      st.hp = sim.hpMaxEff * hpFill;
    }

    void arts(List<String> ids) {
      for (final a in ids) {
        if (!st.knownArts.contains(a)) st.knownArts.add(a);
      }
      for (var i = 0; i < ids.length && i < st.artSlots.length; i++) {
        st.artSlots[i] = ids[i];
      }
    }

    void methods(String first, [String? second]) {
      for (final m in [first, ?second]) {
        if (!st.knownMethods.contains(m)) st.knownMethods.add(m);
      }
      st.equippedMethod = first;
      st.method2 = second;
    }

    void pets() {
      for (final id in ['p02', 'p08', 'p01', 'p07']) {
        if (sim.ownedPet(id) == null) sim.grantPet(id);
      }
      st.pets.active = 'p02';
      st.pets.passive[0] = 'p08';
    }

    /// The pending tribulation [id] entered from the gate with HP at [hpFill] of Max, which is [hpOverAsk]
    /// x Heaven asks (the boards' "needed 36.0K, yours 40.4K").
    void pending(String id, {double hpOverAsk = 1.12, double hpFill = .82}) {
      final d = tribulations[id]!;
      realm(d.intoRealm - 1, 9, grow: 1.1, qiFill: .22);
      body(math.max(0, d.intoRealm - 3), 9, hpMax: d.recHp > 0 ? d.recHp * hpOverAsk : null, hpFill: hpFill);
      st.tribPending = id;
      setCount('healing_pill', 3);
      if (d.lightning) setCount(lightningWardPill, 1);
    }

    /// The Heart Demon Trial copies your HP, so the sample save's gear (tuned for Golden Core) against a
    /// Golden Body's HP would make a 17-minute duel: scale HP so you break the mirror in ~[seconds].
    void duelLength(double seconds) {
      final d = tribulations['trib4']!;
      for (var i = 0; i < 3; i++) {
        final m = sim.mirrorEstimate(d, st.hp, st.qi);
        if (!m.secondsToWin.isFinite || m.secondsToWin <= 0) return;
        final k = seconds / m.secondsToWin;
        st.hpMax *= k;
        sim.invalidateGear();
        st.hp *= k;
      }
    }

    switch (board) {
      case 'NS':
        realm(5, 3);
        body(2, 4);
        methods('thunder_sovereign');
        arts(['flying_sword', 'mountain_fist']);
        pets();
      case 'VB':
        realm(7, 5);
        body(3, 7);
        methods('golden_roc_wing', 'thunder_sovereign');
        arts(['thousand_blades', 'flying_sword', 'void_collapse']);
        pets();
      case 'VB9':
        realm(7, 9, grow: 1.2, qiFill: .9);
        body(4, 6);
        methods('void_heart', 'golden_roc_wing');
        arts(['thousand_blades', 'flying_sword', 'void_collapse']);
        q.open('F03');
      case 'F03SF':
        realm(5, 9, grow: 1.15, qiFill: .95);
        body(3, 2);
        sim.addItem('soul_nurturing_pill', stats: {'grade': 2});
        setCount('soul_lotus', 3);
        setCount('heart_calming_pill', 2);
        sim.setChancePill(0, 'heart_calming_pill');
        q.open('F03');
      case 'F05JF' || 'F05GB':
        realm(board == 'F05JF' ? 6 : 7, 6);
        body(board == 'F05JF' ? 3 : 4, 9);
        st.activity = Activity.train;
        setCount('starsilver', 30);
        setCount('roc_blood', 1);
        setCount('salamander_heart', 2);
        q.open('F05');
      case 'F06NS' || 'F06SF' || 'F06VB':
        final r = const {'F06NS': 5, 'F06SF': 6, 'F06VB': 7}[board]!;
        final trib = realms[r].tribulation!;
        final d = tribulations[trib]!;
        realm(r, 1, grow: 1.4, qiFill: .06);
        body(r - 3, 3);
        st.tribCleared = [for (final x in tribulations.keys) if (tribulations[x]!.intoRealm <= r) x];
        q.open('F06', d: {'kind': 'realm', 'realm': r, 'from': r - 1, 'trib': trib, 'firstClear': true, 'essence': d.essence, 'jade': d.jade},
            pri: ModalPri.realm);
      case 'F06JF':
        realm(6, 4);
        body(3, 1, hpFill: .3);
        q.open('F06', d: {'kind': 'body', 'stage': 3, 'defMult': bodyStages[2].defMult, 'hpMaxTo': sim.hpMaxEff}, pri: ModalPri.realm);
      case 'F21T2' || 'F21T3' || 'F21T4':
        pending(const {'F21T2': 'trib2', 'F21T3': 'trib3', 'F21T4': 'trib4'}[board]!);
        if (board == 'F21T4') {
          methods('golden_roc_wing');
          arts(['thousand_blades', 'flying_sword', 'void_collapse']);
          setCount(heartDemonWardPill, 1);
          sim.invalidateGear();
          duelLength(45);
        }
        q.open('F21');
      case 'F22T3':
        pending('trib3', hpOverAsk: 1.3, hpFill: 1);
        setCount('healing_pill', 4);
        q.open('F21');
        sim.startTribulation();
        // run to 0.2 s after the 5th strike, then hold the frame
        var guard = 0;
        while (sim.trib != null && guard++ < 4000 && !(sim.trib!.strike >= 5 && sim.trib!.timer <= tribStrikeSeconds - .2)) {
          sim.step(combatTick);
        }
        sim.events.clear();
        final f = q.open('F22');
        f.d['lastDamage'] = sim.trib?.damage.last;
      case 'F22T4':
        pending('trib4', hpFill: 1);
        methods('golden_roc_wing');
        arts(['thousand_blades', 'flying_sword', 'void_collapse']);
        setCount(heartDemonWardPill, 1);
        sim.invalidateGear();
        duelLength(45);
        q.open('F21');
        sim.events.clear();
        sim.startTribulation();
        final f = q.open('F22');
        // run the duel into its second bar, routing the events to F22, and hold it just after a hit
        var guard = 0;
        var lastHitAt = -9.0;
        while (sim.trib != null && guard++ < 20000) {
          sim.step(combatTick);
          for (final ev in sim.events) {
            q.onEvent(ev, sim);
            if (ev.type == 'hit' && ((ev.d['amount'] as num?) ?? 0) > 0) lastHitAt = sim.fightTime;
          }
          sim.events.clear();
          final ph = sim.trib?.phase ?? 0;
          final beatAge = sim.fightTime - ((f.d['phaseAt'] as num?)?.toDouble() ?? -99);
          if (ph >= 2 && beatAge > 1.6 && sim.fightTime - lastHitAt < .15 && (f.d['hits'] as List).length >= 4) break;
        }
      case 'F02GB':
        realm(7, 2);
        body(4, 3);
        st
          ..activity = Activity.train
          ..exercise = 'golden_bell_cover'
          ..mastery = {'stone_lifting': 41, 'waterfall_endurance': 47, 'iron_sand_palm': 38, 'shadow_footwork': 29, 'golden_bell_cover': 18,
            'lightning_tempering': 4};
        setCount('blood_ginseng_bath', 2);
        setCount('roc_blood', 2);
      case 'F33VB':
        realm(7, 3);
        body(3, 8);
        methods('golden_roc_wing', 'thunder_sovereign');
        for (final m in ['golden_bell', 'nine_suns', 'yellow_springs_yin']) {
          if (!st.knownMethods.contains(m)) st.knownMethods.add(m);
        }
        arts(['thousand_blades', 'flying_sword', 'mountain_fist']);
        g.initialRoute = '/character/techniques';
    }
    sim.invalidateGear();
  }
}
