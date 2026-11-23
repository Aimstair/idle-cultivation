// The unlock schedule (content/00-Registry §1) as data, for the Hub rails, unlock cards (F69),
// ground cards (F70) and tips. Milestones per the Registry, with the M1-PLAN §10 decisions
// (Loadouts in M2). Grounds unlock from bosses; their rows are generated from content/grounds.dart.
part of '../data.dart';

class UnlockDef {
  final String id, nameEn;
  final int realm, level; // realm index (0 = MO) and level where it opens
  final String milestone; // M0 | M1 | M2 | M3
  /// Shows an unlock card (F69) when reached (14-UI-Tutorial §5: "Each system's first unlock shows
  /// an Unlock card"). Unlocks that land together share one card: the first card row is the banner.
  final bool card;
  final String? board; // the board where it lives
  /// An M2 system already built into this build (shown, carded and playable).
  final bool live;
  const UnlockDef(this.id, this.nameEn, this.realm, this.level, this.milestone, {this.card = false, this.board, this.live = false});

  /// Shipped in this build (M1 = the v1.0.0 test release ships M0 + M1).
  String get name => ContentText.t('unlock.$id.name', nameEn);
  bool get shipped => milestone == 'M0' || milestone == 'M1' || live;
  String get at => '${realmAbbr(realm)} $level';
}

const unlocks = <UnlockDef>[
  // MO 1
  UnlockDef('qi_cultivation', 'Qi Cultivation', 0, 1, 'M0', board: 'F01'),
  UnlockDef('tap', 'Tap to cultivate', 0, 1, 'M0', board: 'F01'),
  UnlockDef('mining', 'Mining', 0, 1, 'M1', board: 'F41'),
  UnlockDef('inventory', 'Inventory', 0, 1, 'M0', board: 'F34'),
  UnlockDef('battle', 'Battle', 0, 1, 'M0', board: 'F10'),
  UnlockDef('meditate', 'Meditate', 0, 1, 'M0', board: 'F01'),
  // MO 5
  UnlockDef('combat_maps', 'Combat & Maps', 0, 5, 'M0', card: true, board: 'F12'),
  UnlockDef('equipment', 'Equipment', 0, 5, 'M0', board: 'F30'),
  UnlockDef('sword_pavilion', 'Sword Pavilion', 0, 5, 'M1', card: true, board: 'F53'),
  // QC 1
  UnlockDef('body', 'Body Cultivation', 1, 1, 'M1', card: true, board: 'F02'),
  UnlockDef('train', 'Train', 1, 1, 'M1', board: 'F02'),
  // QC 5
  UnlockDef('alchemy', 'Alchemy', 1, 5, 'M1', card: true, board: 'F42'),
  // QS 1
  UnlockDef('pendant_slot', 'Pendant slot', 2, 1, 'M1', board: 'F30'),
  UnlockDef('pavilion_rotating', 'Sword Pavilion rotating stock', 2, 1, 'M1', board: 'F53'),
  // FE 1
  UnlockDef('routines', 'Routines', 3, 1, 'M1', card: true, board: 'F60'),
  UnlockDef('loadouts', 'Loadouts (3 slots)', 3, 1, 'M2', board: 'F30', live: true),
  UnlockDef('forging', 'Forging', 3, 1, 'M1', card: true, board: 'F43'),
  UnlockDef('woodcutting', 'Woodcutting', 3, 1, 'M2', card: true, board: 'F41', live: true),
  UnlockDef('worker_slot_2', '2nd worker slot', 3, 1, 'M1', board: 'F40'),
  UnlockDef('dungeon_1', 'Dungeon 1 · Spirit Vein Cave', 3, 1, 'M1', card: true, board: 'F17'),
  UnlockDef('daily_quests', 'Daily Quests', 3, 1, 'M2', card: true, board: 'F54', live: true),
  UnlockDef('art_slot_2', 'Combat art slot 2', 3, 1, 'M1', board: 'F33'),
  // GC 1
  UnlockDef('rebirth', 'Rebirth', 4, 1, 'M1', card: true, board: 'F23'),
  UnlockDef('tribulations', 'Heavenly Tribulations', 4, 1, 'M1', card: true, board: 'F21'),
  UnlockDef('trial_tower', 'Trial Tower', 4, 1, 'M2', card: true, board: 'F19', live: true),
  UnlockDef('fishing', 'Fishing', 4, 1, 'M2', card: true, board: 'F41', live: true),
  UnlockDef('cooking', 'Cooking', 4, 1, 'M2', card: true, board: 'F41', live: true),
  UnlockDef('spirit_fields', 'Spirit Fields + Farming', 4, 1, 'M2', card: true, board: 'F44', live: true),
  UnlockDef('dungeon_2', 'Dungeon 2 · Ancient Tomb of Sword Saints', 4, 1, 'M2', card: true, board: 'F17', live: true),
  UnlockDef('achievements', 'Achievements', 4, 1, 'M2', card: true, board: 'F55', live: true),
  // NS 1
  UnlockDef('pets', 'Pets', 5, 1, 'M2', card: true, board: 'F37', live: true),
  UnlockDef('worker_slot_3', '3rd worker slot', 5, 1, 'M2', board: 'F40', live: true),
  UnlockDef('dungeon_3', 'Dungeon 3 · Beast Valley', 5, 1, 'M2', card: true, board: 'F17', live: true),
  // SF 1 (pet passive slots: 09-Pets "Slots")
  UnlockDef('sect', 'Sect', 6, 1, 'M3', card: true),
  UnlockDef('pet_slot_2', 'Pet passive slot 2', 6, 1, 'M2', board: 'F37', live: true),
  UnlockDef('art_slot_3', 'Combat art slot 3', 6, 1, 'M2', card: true, board: 'F33', live: true),
  UnlockDef('dungeon_4', "Dungeon 4 · Herb King's Garden", 6, 1, 'M2', card: true, board: 'F17', live: true),
  // VB 1
  UnlockDef('pet_slot_3', 'Pet passive slot 3', 7, 1, 'M2', board: 'F37', live: true),
  UnlockDef('reforge_2', 'Reforge tier 2', 7, 1, 'M2', card: true),
  UnlockDef('method_slot_2', '2nd cultivation-method slot', 7, 1, 'M2', card: true, board: 'F33', live: true),
  UnlockDef('dungeon_5', 'Dungeon 5 · Void Labyrinth', 7, 1, 'M2', card: true, board: 'F17', live: true),
  // MA 1, GA 1, GA 5
  UnlockDef('dungeon_6', 'Dungeon 6 · Dragon Palace', 8, 1, 'M3', card: true),
  UnlockDef('worker_slot_4', '4th worker slot', 8, 1, 'M3'),
  UnlockDef('dungeon_7', 'Dungeon 7 · Heavenly Tribulation Pool', 9, 1, 'M3', card: true),
  UnlockDef('dungeon_8', 'Dungeon 8 · Immortal Cave Ruins', 9, 5, 'M3', card: true),
  UnlockDef('ascension_preview', 'Ascension preview', 9, 5, 'M3'),
];

UnlockDef unlockById(String id) => unlocks.firstWhere((u) => u.id == id);

/// Position of (realm, level) on the ladder, for comparisons.
int ladderPos(int realm, int level) => realm * 9 + (level - 1);

/// The unlocks that open in the half-open range (from, to] of the ladder, in table order.
List<UnlockDef> unlocksBetween(int fromRealm, int fromLevel, int toRealm, int toLevel) {
  final a = ladderPos(fromRealm, fromLevel), b = ladderPos(toRealm, toLevel);
  return [for (final u in unlocks) if (ladderPos(u.realm, u.level) > a && ladderPos(u.realm, u.level) <= b) u];
}
