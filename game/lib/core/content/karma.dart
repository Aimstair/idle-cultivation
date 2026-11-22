// Karma and the Past-Life perk tree (content/12-Rebirth "Past-Life Perk Tree", 03-Economy "Karma";
// board F24). Karma is earned on every rebirth (stacked by realm reached and body stage reached),
// spent per rank on perks (each perk needs its prerequisite), never resets, and Jade never buys it.
// Respec: free once, then 200 Jade or a Rebirth Token.
part of '../data.dart';

enum PerkBranch { dao, body, fortune }

class PerkDef {
  final String id, nameEn;
  final PerkBranch branch;
  final int maxRank, cost; // Karma per rank
  final String? needs; // prerequisite perk id
  final int needsRank; // ... at this rank
  /// Effect per rank (the unit depends on the perk: +5% = 0.05, minutes, steps, slots).
  final double per;
  /// F24 tree layout: column 0-4 and row 0-2 in the branch window; [lineFrom] is the node the connector
  /// is drawn from (the prerequisite unless a chain reads better, e.g. Reborn Body under Bloodline).
  final int col, row;
  final String? lineFrom;
  const PerkDef(this.id, this.nameEn, this.branch, this.maxRank, this.cost, this.per, this.col, this.row,
      {this.needs, this.needsRank = 0, this.lineFrom});
  String get name => ContentText.t('perk.$id.name', nameEn);
  int get totalCost => maxRank * cost;
  String? get lineParent => lineFrom ?? needs;
}

/// The 25 perks (12-Rebirth tables; Old Habits removed 2026-10-21, Steady Palm took its place).
const perks = <PerkDef>[
  // Dao (cultivation) · 84 Karma
  PerkDef('lingering_qi', 'Lingering Qi', PerkBranch.dao, 5, 1, 0.05, 0, 0),
  PerkDef('steady_palm', 'Steady Palm', PerkBranch.dao, 4, 2, 0.25, 4, 0),
  PerkDef('still_waters', 'Still Waters', PerkBranch.dao, 3, 2, 0.15, 0, 1, needs: 'lingering_qi', needsRank: 1),
  PerkDef('dao_heart', 'Dao Heart', PerkBranch.dao, 3, 4, 0.05, 1, 1, needs: 'lingering_qi', needsRank: 3),
  PerkDef('reincarnated_prodigy', 'Reincarnated Prodigy', PerkBranch.dao, 1, 5, 1, 2, 1, needs: 'lingering_qi', needsRank: 2),
  PerkDef('tribulation_scar', 'Tribulation Scar', PerkBranch.dao, 2, 6, 0.10, 1, 2, needs: 'dao_heart', needsRank: 1),
  PerkDef('born_at_foundation', 'Born at the Foundation', PerkBranch.dao, 1, 12, 1, 2, 2, needs: 'reincarnated_prodigy', needsRank: 1),
  PerkDef('heavens_favor', "Heaven's Favor", PerkBranch.dao, 3, 8, 0.10, 3, 2, needs: 'born_at_foundation', needsRank: 1),
  // Body (body and combat) · 61 Karma
  PerkDef('muscle_memory', 'Muscle Memory+', PerkBranch.body, 5, 2, 0.05, 0, 0),
  PerkDef('iron_will', 'Iron Will', PerkBranch.body, 5, 2, 0.05, 2, 0),
  PerkDef('battle_instinct', 'Battle Instinct', PerkBranch.body, 3, 3, 0.05, 4, 0),
  PerkDef('quick_recovery', 'Quick Recovery', PerkBranch.body, 2, 2, 60, 1, 1, needs: 'iron_will', needsRank: 1),
  PerkDef('bloodline_awakening', 'Bloodline Awakening', PerkBranch.body, 1, 6, 0.50, 2, 1, needs: 'iron_will', needsRank: 2),
  PerkDef('second_training_slot', 'Second Training Slot', PerkBranch.body, 1, 10, 1, 3, 1, needs: 'iron_will', needsRank: 3),
  PerkDef('reborn_body', 'Reborn Body', PerkBranch.body, 1, 12, 1, 2, 2, needs: 'iron_will', needsRank: 5, lineFrom: 'bloodline_awakening'),
  // Fortune (economy and convenience) · 77 Karma (F24 layout)
  PerkDef('merchants_memory', "Merchant's Memory", PerkBranch.fortune, 5, 1, 0.05, 0, 0),
  PerkDef('lucky_star', 'Lucky Star', PerkBranch.fortune, 5, 3, 0.03, 3, 0),
  PerkDef('map_memory', 'Map Memory', PerkBranch.fortune, 1, 10, 1, 4, 0),
  PerkDef('disciplined_routine', 'Disciplined Routine', PerkBranch.fortune, 2, 4, 1, 0, 1, needs: 'merchants_memory', needsRank: 1),
  PerkDef('bigger_queue', 'Bigger Queue', PerkBranch.fortune, 1, 4, 2, 1, 1, needs: 'merchants_memory', needsRank: 1),
  PerkDef('long_meditation', 'Long Meditation', PerkBranch.fortune, 1, 5, 2 * 3600.0, 2, 1, needs: 'merchants_memory', needsRank: 2),
  PerkDef('bonded_weapon', 'Bonded Weapon', PerkBranch.fortune, 1, 8, 1, 3, 1, needs: 'lucky_star', needsRank: 2),
  PerkDef('dungeon_sweeper', 'Dungeon Sweeper', PerkBranch.fortune, 1, 6, 1, 4, 1, needs: 'map_memory', needsRank: 1),
  PerkDef('prepared_mind', 'Prepared Mind', PerkBranch.fortune, 1, 6, 1, 0, 2, needs: 'disciplined_routine', needsRank: 1),
  PerkDef('extra_hands', 'Extra Hands', PerkBranch.fortune, 1, 10, 1, 2, 2, needs: 'long_meditation', needsRank: 1),
];

PerkDef perkById(String id) => perks.firstWhere((p) => p.id == id);

/// Respec: the first is free, then 200 Jade or a Rebirth Token (12-Rebirth "Respec").
const respecJade = 200;
const rebirthTokenId = 'rebirth_token';

/// Qi Karma stacked by the realm reached (03-Economy "Karma (M2)"): 2 for Golden Core, then +3, +4, ...
int qiKarmaFor(int realm) {
  if (realm < 4) return 0;
  var k = 0;
  for (var r = 4; r <= realm; r++) {
    k += r - 2; // GC 2, NS 3, SF 4, VB 5, MA 6, GA 7
  }
  return k;
}

/// Body Karma stacked by the body stage reached: Iron Bone 1, Silver Marrow 3, Jade Flesh 6,
/// Golden Body 10, Diamond Vajra Body 15, Immortal Body 21 (stage index 1 = Iron Bone).
int bodyKarmaFor(int stage) {
  if (stage < 1) return 0;
  var k = 0;
  for (var i = 1; i <= stage; i++) {
    k += i;
  }
  return k;
}
