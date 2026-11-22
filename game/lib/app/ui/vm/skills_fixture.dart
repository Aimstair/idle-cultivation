// Board fixtures for the v1.0 life-skill screens (dev builds only): `?board=F41W` Woodcutting, `F41F`
// Fishing, `F41C` Cooking (their screens follow F41: 14-UI-Tutorial "Skill detail"), and `F40L` Workers
// with the new skills on both workers. They start from the life boards' sample save (Lin Yue, Golden
// Core 4; Woodcutting 12, Fishing 8, Cooking 5: ui/vm/life_fixture.dart) and set the jobs, tools, stock
// and the active meal; the sim stays frozen (timeScale 0; `&live=1` lets it run).

import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../controller.dart';
import 'life_fixture.dart';

abstract final class SkillsFixture {
  static const demos = {'F41W': 'sk:F41W', 'F41F': 'sk:F41F', 'F41C': 'sk:F41C', 'F40L': 'sk:F40L'};

  static void apply(GameController g, String demo) {
    final board = demo.substring(3);
    LifeFixture.apply(g, 'life:F40'); // the sample save, gear and fields
    final st = g.state, sim = g.sim;
    void setCount(String id, int n) {
      final have = sim.count(id);
      if (have > n) sim.removeItem(id, have - n);
      if (have < n) sim.addItem(id, count: n - have);
    }

    for (final e in {
      'spirit_wood': 64, 'ironwood': 48, 'silver_carp': 14, 'spirit_eel': 0, 'spirit_pearl': 3, 'spirit_rice': 22, 'spirit_grass': 30,
      'grilled_silver_carp': 2, 'spirit_rice_porridge': 1, 'beast_core_t1': 9, 'beast_chow': 4,
    }.entries) {
      setCount(e.key, e.value);
    }
    st.axe = 1; // Iron Axe
    st.rod = 0; // the gifted Copper Rod
    // the active meal: Spirit Rice Porridge, 1h 12m left
    st.buffs['${mealBuffPrefix}spirit_rice_porridge'] = 72 * 60;
    st.buffPow['${mealBuffPrefix}spirit_rice_porridge'] = 1;
    String route = '/life/workers';
    switch (board) {
      case 'F41W':
        // worker 1 chops Spirit Pine (4 s left), Spirit Pine ×200 queued
        st.workers[0] = WorkerSlot(queue: [Job('woodcutting', 'spirit_pine'), Job('woodcutting', 'spirit_pine', target: 200)], p: 5.2);
        route = '/life/woodcutting';
      case 'F41F':
        // worker 1 fishes the Village Pond for pearls (rare focus)
        st.workers[0] = WorkerSlot(queue: [Job('fishing', 'village_pond', rare: true)], p: 7);
        route = '/life/fishing';
      case 'F41C':
        // worker 2 cooks Grilled Silver Carp 3/10 (6 s left), Spirit Rice Porridge next
        st.workers[1] = WorkerSlot(queue: [Job('cooking', 'grilled_silver_carp', target: 10, done: 3), Job('cooking', 'spirit_rice_porridge', target: 5)],
            p: 9, started: true);
        route = '/life/cooking';
      case 'F40L':
        st.workers[0] = WorkerSlot(queue: [Job('fishing', 'village_pond')], p: 7);
        st.workers[1] = WorkerSlot(queue: [Job('cooking', 'grilled_silver_carp', target: 10, done: 3)], p: 9, started: true);
    }
    sim.invalidateGear();
    g.initialRoute = route;
  }
}
