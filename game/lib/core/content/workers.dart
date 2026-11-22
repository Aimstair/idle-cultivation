// Life skills and worker slots (content/08-Life-Skills "Shared Framework", 02-Systems §9,
// 00-Registry §1; boards F40-F43). Levels 1-99 on the shared curve xpToNext(L) = 50 × 1.10^L.
part of '../data.dart';

class LifeSkillDef {
  final String id, nameEn, hanzi;
  final String unlock; // unlock id in content/unlocks.dart
  final String board;
  final String? title; // the level-99 title (English: the save keeps it; show it with titleText())
  final bool m2;
  const LifeSkillDef(this.id, this.nameEn, this.hanzi, this.unlock, this.board, {this.title, this.m2 = false});
  String get name => ContentText.t('skill.$id.name', nameEn);
}

/// Every skill but Farming runs on worker slots (Woodcutting, Fishing and Cooking are v1.0: their screens
/// follow F41, 14-UI-Tutorial "Skill detail"; `board` names the board they follow).
const lifeSkills = <LifeSkillDef>[
  LifeSkillDef('mining', 'Mining', '采矿', 'mining', 'F41', title: 'Earth Vein Master'),
  LifeSkillDef('alchemy', 'Alchemy', '炼丹', 'alchemy', 'F42', title: 'Pill Sage'),
  LifeSkillDef('forging', 'Forging', '锻造', 'forging', 'F43', title: 'Divine Smith'),
  LifeSkillDef('woodcutting', 'Woodcutting', '伐木', 'woodcutting', 'F41', title: 'Forest Sage'),
  LifeSkillDef('fishing', 'Fishing', '垂钓', 'fishing', 'F41', title: 'Dragon Gate Angler'),
  LifeSkillDef('cooking', 'Cooking', '烹饪', 'cooking', 'F41', title: 'Imperial Chef'),
  LifeSkillDef('farming', 'Farming', '灵田', 'spirit_fields', 'F44', title: 'Herb King'), // Spirit Fields: no worker slot
];

LifeSkillDef lifeSkill(String id) => lifeSkills.firstWhere((k) => k.id == id);

const lifeSkillMaxLevel = 99;

/// XP from level L to L+1, shared by all life skills and exercise mastery (08-Life-Skills).
double lifeXpToNext(int level) => masteryXpToNext(level);

/// Worker slots: 1 at the start, +1 at FE 1, +1 at NS 1 (v1.0), +1 at MA 1 (v1.0), +1 Immortal Cave.
/// Slot rows for F40: the realm that opens each, in order; the Immortal Cave fills the next locked row.
class WorkerSlotDef {
  final int realm, level; // where it opens (ladder)
  final bool m2;
  const WorkerSlotDef(this.realm, this.level, {this.m2 = false});
}

const workerSlotDefs = <WorkerSlotDef>[
  WorkerSlotDef(0, 1),
  WorkerSlotDef(3, 1), // FE 1
  WorkerSlotDef(5, 1), // NS 1 (M2, built)
  WorkerSlotDef(8, 1, m2: true), // MA 1
];
const workerQueueMax = 3; // boards F41/F42/F45: "Queue 2/3" (08-Life-Skills: a Karma perk raises it to 5)

/// Jobs run at 100% offline (08-Life-Skills "Offline").
const workerOfflineEfficiency = 1.0;
