// Board fixtures for the M2 cosmetics boards (dev builds only, `?board=F35|F58|F59`). The controller
// loads the boards' sample save (Lin Yue, Golden Core 4, 48.2K stones, 320 Jade); this puts the event
// and cosmetics in the state the boards show (day 4 of 14, 1,240 Lanterns, 3 tokens, spin 18 with the
// spin-10 milestone claimed, today's Lanterns from battle / dailies / offline, one wheel token and two
// Stones bought today, 12 Jade spins used) through the real state, and opens the route. Numbers on
// screen stay live. The sim is frozen (timeScale 0; `&live=1` lets it run).

import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../controller.dart';

abstract final class CosmFixture {
  static void apply(GameController g, String board) {
    final live = Uri.base.queryParameters['live'] == '1';
    final st = g.state;
    final sim = g.sim;
    g.timeScale = live ? 1 : 0;
    st.installDay = sim.today - 3;
    st.playSeconds = 3600;
    st.ev
      ..id = sim.eventDef.id
      ..startDay = sim.today - 3
      ..loginDay = sim.today
      ..lanterns = 1240
      ..tokens = 3
      ..spins = 18
      ..chase = 'dawn_sect';
    st.ev.claimed
      ..clear()
      ..add(10);
    sim.daily
      ..['ev.l.battle'] = 120
      ..['ev.wins'] = 12
      ..['ev.l.daily'] = 60
      ..['ev.dq'] = 3
      ..['ev.l.offline'] = 60
      ..['ev.offS'] = 6 * 3600
      ..['ev.shop.token'] = 1
      ..['ev.shop.stones'] = 2
      ..['wheel.jade'] = 12;
    switch (board) {
      // the robe-dye check sheet (screens/dev_dyes.dart): `?demo=cosm:DYES&sx=m|f&pose=stand|meditate|battle|train|portrait`
      case 'DYES':
        g.initialRoute = '/dev/dyes';
      // the hero's look on a live screen: `?demo=cosm:LOOK&realm=0-9&female=1&dye=<id>&to=hub|train|battle|gear|cosmetics|...`
      case 'LOOK':
        final q = Uri.base.queryParameters;
        st.realm = int.tryParse(q['realm'] ?? '') ?? st.realm;
        st.female = q['female'] == '1';
        // dye=<id>[,<id>...]: any cosmetics to wear (a robe set, an aura, a trail, a frame)
        for (final id in (q['dye'] ?? '').split(',').where((x) => x.isNotEmpty)) {
          st.cosm.owned.add(id);
          sim.equipCosmetic(id);
        }
        st.dye = q['cdye'] ?? st.dye; // the F63 swatch (moon_white, vermilion, jade, ink_black, sunset_gold, violet, plum)
        final to = q['to'] ?? 'hub';
        st.activity = switch (to) { 'battle' => Activity.battle, 'train' => Activity.train, _ => Activity.meditate };
        g.initialRoute = switch (to) { 'hub' || 'battle' || 'train' => '/', 'gear' => '/gear', _ => '/$to' };
      case 'F35':
        g.initialRoute = '/cosmetics';
      case 'F58':
        g.initialRoute = '/event';
      case 'F59':
        g.initialRoute = '/wheel';
      // F57 with the M2 rows live: Qi Surge running (42 m left, 1 of 3 today), Fortune Charm 2 of 3, two ads
      // skipped with Jade, an injury to cure
      case 'F57L':
        st.buffs['qi_surge'] = 42 * 60;
        sim.daily
          ..['ad.qi_surge'] = 1
          ..['boost.fortune_charm'] = 2
          ..['adJade'] = 2
          ..['pavRefresh'] = 1;
        st.injuries.add(Injury(InjuryType.qiDeviation, 200));
        g.initialRoute = '/shop/jadeshop';
    }
  }
}
