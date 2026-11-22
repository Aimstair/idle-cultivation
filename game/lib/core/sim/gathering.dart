// Woodcutting and Fishing (content/08-Life-Skills "Woodcutting", "Fishing", "Tools"; screens follow F41,
// 14-UI-Tutorial "Skill detail"): trees and spots by level, axe / rod tiers (−8% action time each),
// the main/rare focus, the level perks, and one gathering action. Runs on a worker slot, online and
// offline (sim/workers.dart drives it with the worker RNG, so a bulk advance replays exactly).
part of '../sim.dart';

extension SimGathering on Sim {
  // ------------------------------------------------------------------ tools
  /// The tool tier of a gathering skill (0 = the gifted Copper tool).
  int toolTier(String skill) => switch (skill) { 'woodcutting' => s.axe, 'fishing' => s.rod, _ => s.pickaxe };

  void _setToolTier(String skill, int tier) {
    switch (skill) {
      case 'woodcutting':
        s.axe = tier;
      case 'fishing':
        s.rod = tier;
      default:
        s.pickaxe = tier;
    }
  }

  ToolDef toolDefOf(String skill) {
    final l = toolsOf(skill);
    return l.firstWhere((t) => t.tier == toolTier(skill), orElse: () => l.first);
  }

  /// The next tool of a skill and what it needs (the "Next tool: Forging 30" chip), or null at the top.
  ToolDef? nextToolOf(String skill) => toolsOf(skill).where((t) => t.tier == toolTier(skill) + 1 && !t.m2).firstOrNull;

  // ------------------------------------------------------------------ nodes
  /// 'open' | 'locked' (skill level).
  String gatherNodeState(GatherNode n) => skillLevel(n.skill) >= n.level ? 'open' : 'locked';

  /// The deepest open node of [skill] (the screen's default pick).
  GatherNode bestGatherNode(String skill) {
    final l = gatherNodesOf(skill);
    var best = l.first;
    for (final n in l) {
      if (gatherNodeState(n) == 'open') best = n;
    }
    return best;
  }

  /// Action time with the tool and the level-75 perk (before speed multipliers).
  double gatherActionSeconds(GatherNode n) {
    var t = n.seconds * (1 - toolTimeStep * toolTier(n.skill));
    final lvl = skillLevel(n.skill);
    if (n.skill == 'woodcutting' && lvl >= woodFastLevel) t *= woodFastMult;
    if (n.skill == 'fishing' && lvl >= fishFastLevel) t *= fishFastMult;
    return t;
  }

  /// Expected main yield per action: ×0.6 on rare focus, the double perk, +1 at Woodcutting 99.
  double gatherYieldPerAction(GatherNode n, {bool rare = false}) {
    final lvl = skillLevel(n.skill);
    var y = rare ? rareFocusYield : 1.0;
    if (n.skill == 'woodcutting') {
      if (lvl >= woodDoubleLevel) y *= 1 + woodDoubleChance;
      if (lvl >= woodMasterLevel) y += 1;
    } else if (lvl >= fishDoubleLevel) {
      y *= 1 + fishDoubleChance;
    }
    return y;
  }

  /// Rare-drop chance: ×2 on rare focus; pearls +50% at Fishing 25 and ×2 at 99.
  double gatherRareChance(GatherNode n, {bool rare = false}) {
    var c = n.rareChance * (rare ? rareFocusChanceMult : 1);
    if (n.skill == 'fishing') {
      final lvl = skillLevel('fishing');
      if (lvl >= fishPearlLevel) c *= fishPearlMult;
      if (lvl >= fishMasterLevel) c *= fishMasterPearlMult;
    }
    return math.min(1.0, c);
  }

  /// Seasoned Wood (Woodcutting 50): +1% alchemy success when wood burns as fuel (sim/alchemy.dart).
  double get seasonedWoodBonus => skillLevel('woodcutting') >= woodSeasonedLevel ? woodSeasonedFuel : 0;

  /// Speed of a gathering job from meals ("gathering speed") and achievements (Miner / Woodcutter / Angler).
  double gatherSpeedMult(String skill) {
    final honour = switch (skill) {
      'mining' => honourBonus('mineSpeed'), // Miner I-IV (balance pass 2026-11-23: was recorded but not applied)
      'woodcutting' => honourBonus('woodSpeed'),
      'fishing' => honourBonus('fishSpeed'),
      _ => 0.0,
    };
    return (1 + honour) * (1 + mealBonus('gather'));
  }

  // ------------------------------------------------------------------ jobs
  /// Starts [nodeId] on [slot] (a tree or a spot); [rare] = rare-yield focus.
  bool startGathering(int slot, String nodeId, {bool rare = false, int? target, bool queue = false}) {
    final n = gatherNode(nodeId);
    if (n == null) return false;
    final j = Job(n.skill, nodeId, rare: rare, target: target);
    return queue ? queueJob(slot, j) : setJob(slot, j);
  }

  /// Switches the focus of the gathering job (any gathering skill, Mining included) running on [slot].
  bool setGatherFocus(int slot, bool rare) {
    if (slot < 0 || slot >= s.workers.length) return false;
    final j = s.workers[slot].job;
    if (j == null || !isGatherSkill(j.skill)) return false;
    j.rare = rare;
    return true;
  }

  void _gatherAction(WorkerSlot w, Job j) {
    final n = gatherNode(j.id)!;
    final lvl = skillLevel(n.skill);
    final r = s.wrng;
    var y = (j.rare ? rareFocusYield : 1.0) + w.carry;
    var whole = (y + 1e-9).floor();
    w.carry = math.max(0, y - whole);
    if (n.skill == 'woodcutting') {
      if (whole > 0 && lvl >= woodDoubleLevel && r.chance(woodDoubleChance)) whole *= 2;
      if (lvl >= woodMasterLevel) whole += 1;
    } else if (whole > 0 && lvl >= fishDoubleLevel && r.chance(fishDoubleChance)) {
      whole *= 2;
    }
    if (whole > 0) {
      addItem(n.out, count: whole);
      _logOut(n.skill, n.out, whole.toDouble());
    }
    if (r.chance(gatherRareChance(n, rare: j.rare))) {
      addItem(n.rareItem, count: n.rareCount);
      _logOut(n.skill, n.rareItem, n.rareCount.toDouble());
      emit('gatherRare', {'skill': n.skill, 'id': n.rareItem, 'n': n.rareCount});
    }
    _gainSkillXp(n.skill, n.xp);
  }
}

/// Skills whose jobs gather (no ingredients, run until stopped).
bool isGatherSkill(String skill) => skill == 'mining' || skill == 'woodcutting' || skill == 'fishing';
