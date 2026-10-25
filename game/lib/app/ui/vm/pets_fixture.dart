// Board fixtures for F37 Pets, F38 Pet detail and F44 Spirit Fields (dev builds only,
// `?board=F37|F38|F44`). They start from the life-skill sample save (ui/vm/life_fixture.dart: Lin Yue,
// Golden Core 4, Farming 18) and add the boards' pets, eggs, food and plots through the real state.
// The boards show an NS 3 save; this build's realm table ends at GC 9, so the fixture opens Pets the
// way the debug "NS 1 preview" does: by the deepest realm reached (bestLadder), not the current one.
// Numbers on screen are live (they follow from this state), as the user asked.

import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../controller.dart';
import 'life_fixture.dart';

class PetsFixture {
  static const demos = {'F37': 'pets:F37', 'F38': 'pets:F38', 'F44': 'pets:F44'};

  static void apply(GameController g, String demo) {
    final board = demo.substring(5);
    LifeFixture.apply(g, 'life:F40'); // the life-skill sample save, frozen (timeScale 0; &live=1 runs it)
    final sim = g.sim;
    final st = g.state;
    sampleFields(sim);
    if (board == 'F44') {
      g.initialRoute = '/life/fields';
      return;
    }
    grantPreview(sim);
    // the boards' roster: Jade Rabbit (active, Lv 28, Bond 2), Frost Qilin Cub (passive, Lv 24), Spirit Fox
    // and Bamboo Viper at the Stage 1 cap, Lake Serpent Hatchling 19, Iron-Back Turtle 12, Thunder Sparrow 7
    st.pets = PetsState(owned: [
      PetState('p02', level: 28, xp: 440, bond: 2),
      PetState('p08', level: 24),
      PetState('p01', level: 30),
      PetState('p03', level: 30),
      PetState('p04', level: 19),
      PetState('p06', level: 12),
      PetState('p07', level: 7),
    ], active: 'p02', passive: ['p08', null, null], incubator: [IncubatingEgg(3, 72 * 60)], pity: {'p09': 61});
    void setCount(String id, int n) {
      final have = sim.count(id);
      if (have > n) sim.removeItem(id, have - n);
      if (have < n) sim.addItem(id, count: n - have);
    }

    for (final e in {'beast_core_t3': 142, 'beast_core_t2': 36, 'beast_egg_t3': 1, 'spirit_beast_feast': 4, 'beast_growth_pill': 2}.entries) {
      setCount(e.key, e.value);
    }
    // Max HP for the healer line (5% every 8 s ≈ 1.17M HP/min): about 3.12M effective (x Balance.unit)
    for (var i = 0; i < 3; i++) {
      st.hpMax *= 31200 * Balance.unit / sim.hpMaxEff;
    }
    st.hp = sim.hpMaxEff * .85;
    g.initialRoute = board == 'F38' ? '/pets/p02' : '/pets';
  }

  /// The "NS 1 preview" (debug menu and fixtures): Pets open by the deepest realm reached, so the
  /// GC-capped content can still show and test them. Grants a starter roster's food and an egg.
  static void grantPreview(Sim sim) {
    final st = sim.s;
    if (st.bestLadder < ladderPos(5, 3)) st.bestLadder = ladderPos(5, 3);
  }

  /// Menu › Debug › "NS 1 preview · pets": opens Pets (and the 3rd worker slot) by the deepest realm
  /// reached, grants four pets, eggs, food and cores, and opens the Spirit Fields.
  static void debugPreview(Sim sim) {
    grantPreview(sim);
    for (final id in ['p02', 'p08', 'p01', 'p07']) {
      if (sim.ownedPet(id) == null) sim.grantPet(id);
    }
    sim.setPetRole('p08', 'passive');
    for (final e in {'beast_egg_t1': 2, 'beast_egg_t3': 1, 'beast_chow': 10, 'spirit_beast_feast': 5, 'beast_growth_pill': 3, 'beast_core_t2': 40,
      'beast_core_t3': 50}.entries) {
      sim.addItem(e.key, count: e.value);
    }
    sim.ensureFields();
  }

  /// F44's plots: 1-4 owned; Spirit Grass ripe in plot 1, Fire Lotus (tended) and Spirit Rice (Pill
  /// Residue) growing, plot 4 empty; the seed pouch, Pill Residue and herbs in store; Farming 18.
  static void sampleFields(Sim sim) {
    final st = sim.s;
    st.skillLv['farming'] = 18;
    st.skillXp['farming'] = 190;
    final f = FieldsState(started: true);
    for (var i = 0; i < 4; i++) {
      f.plots[i].owned = true;
    }
    f.plots[0]
      ..herb = 'spirit_grass'
      ..total = 1800
      ..left = 0;
    f.plots[1]
      ..herb = 'fire_lotus'
      ..total = 7200
      ..left = 72 * 60
      ..tended = true;
    f.plots[2]
      ..herb = 'spirit_rice'
      ..total = 3600
      ..left = 18 * 60
      ..residue = true;
    st.fields = f;
    void setCount(String id, int n) {
      final have = sim.count(id);
      if (have > n) sim.removeItem(id, have - n);
      if (have < n) sim.addItem(id, count: n - have);
    }

    for (final e in {'seed_spirit_grass': 14, 'seed_spirit_rice': 6, 'seed_fire_lotus': 3, 'pill_residue': 6, 'spirit_grass': 48,
      'spirit_rice': 22, 'fire_lotus': 7, 'purple_cloud_grass': 14}.entries) {
      setCount(e.key, e.value);
    }
  }
}
