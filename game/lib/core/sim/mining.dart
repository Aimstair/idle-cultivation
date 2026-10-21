// Mining (content/08-Life-Skills "Mining" and "Tools", board F41): nodes by Mining level, pickaxe
// tiers (−8% action time each), the main/rare focus and the level perks. Runs on a worker slot.
part of '../sim.dart';

extension SimMining on Sim {
  ToolDef get pickaxeDef => pickaxes.firstWhere((p) => p.tier == s.pickaxe, orElse: () => pickaxes.first);

  /// The next pickaxe and what it needs (F41 "Next tool: Forging 30"), or null at the M1 top.
  ToolDef? get nextPickaxe => pickaxes.where((p) => p.tier == s.pickaxe + 1 && !p.m2).firstOrNull;

  /// Node action time with the pickaxe and the level-75 perk (before the Pendant's × Life-skill speed).
  double miningActionSeconds(MiningNode n) {
    var t = n.seconds * (1 - toolTimeStep * s.pickaxe);
    if (skillLevel('mining') >= miningFastLevel) t *= miningFastMult;
    return t;
  }

  /// Expected ore per action: ×0.6 on rare focus, +10% at Mining 25 (double ore), +1 at 99.
  double miningOrePerAction(MiningNode n, {bool rare = false}) {
    final lvl = skillLevel('mining');
    var ore = rare ? rareFocusYield : 1.0;
    if (lvl >= miningDoubleLevel) ore *= 1 + miningDoubleChance;
    if (lvl >= miningMasterLevel) ore += 1;
    return ore;
  }

  /// Rare-drop chance of a node (×2 on rare focus).
  double miningRareChance(MiningNode n, {bool rare = false}) => n.rareChance * (rare ? rareFocusChanceMult : 1);

  /// Nodes for F41 with their state: 'open', 'locked' (level) or 'm2'.
  String miningNodeState(MiningNode n) => n.m2 ? 'm2' : skillLevel('mining') >= n.level ? 'open' : 'locked';

  /// Starts mining [nodeId] on [slot] (F41 node tap); [rare] = rare-yield focus.
  bool startMining(int slot, String nodeId, {bool rare = false, int? target}) =>
      setJob(slot, Job('mining', nodeId, rare: rare, target: target));

  /// Switches the focus of the mining job running on [slot].
  bool setMiningFocus(int slot, bool rare) {
    if (slot < 0 || slot >= s.workers.length) return false;
    final j = s.workers[slot].job;
    if (j == null || j.skill != 'mining') return false;
    j.rare = rare;
    return true;
  }

  void _mineAction(WorkerSlot w, Job j) {
    final n = miningNode(j.id);
    final lvl = skillLevel('mining');
    final r = s.wrng;
    var ore = j.rare ? rareFocusYield : 1.0;
    ore += w.carry;
    var whole = (ore + 1e-9).floor();
    w.carry = math.max(0, ore - whole);
    if (whole > 0 && lvl >= miningDoubleLevel && r.chance(miningDoubleChance)) whole *= 2;
    if (lvl >= miningMasterLevel) whole += 1;
    if (whole > 0) {
      addItem(n.ore, count: whole);
      _logOut('mining', n.ore, whole.toDouble());
    }
    if (r.chance(miningRareChance(n, rare: j.rare))) {
      if (n.rareIsStones) {
        s.stones += n.rareCount;
        _logOut('mining', 'stones', n.rareCount.toDouble());
      } else {
        addItem(n.rareItem!, count: n.rareCount);
        _logOut('mining', n.rareItem!, n.rareCount.toDouble());
      }
    }
    if (lvl >= miningBonusLevel && r.chance(miningBonusChance)) {
      final b = miningBonusStones(n).toDouble();
      s.stones += b;
      _logOut('mining', 'stones', b);
    }
    _gainSkillXp('mining', n.xp);
  }
}
