// View-model helpers of the breakthrough, tribulation and unlock modals (F03-F08, F21, F22, F69-F71):
// formatting, sprite placement, and the few tables the core has no data for yet (Alchemy levels of
// pills, mining levels of ores, seal glyphs of grounds, unlock icons). Every table cites its doc.

import 'dart:math' as math;
import 'dart:ui' show Rect, ColorFilter;
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../kit/art.dart';
import 'hero_look.dart';

/// The alpha boxes of the hero masters (art/masters/hero_official/*_cutout.png, alpha > 20), as
/// fractions of the 1024 x 1536 master; the M1 sprites are trimmed to these boxes.
const _trim = <String, Rect>{
  'hero_m_golden_core': Rect.fromLTRB(25 / 1024, 3 / 1536, 1003 / 1024, 1531 / 1536),
  'hero_f_golden_core': Rect.fromLTRB(0, 11 / 1536, 1020 / 1024, 1528 / 1536),
  'hero_m_battle': Rect.fromLTRB(0, 37 / 1536, 1, 1520 / 1536),
  'hero_f_battle': Rect.fromLTRB(7 / 1024, 56 / 1536, 1, 1535 / 1536),
  'hero_m_stand': Rect.fromLTRB(118 / 1024, 13 / 1536, 845 / 1024, 1530 / 1536),
  'hero_f_stand': Rect.fromLTRB(7 / 1024, 19 / 1536, 970 / 1024, 1526 / 1536),
};

/// Where a trimmed hero sprite goes, given the board's untrimmed `<img>` box.
Rect spriteRect(String sprite, Rect board) {
  final f = _trim[sprite] ?? const Rect.fromLTRB(0, 0, 1, 1);
  return Rect.fromLTRB(board.left + f.left * board.width, board.top + f.top * board.height, board.left + f.right * board.width,
      board.top + f.bottom * board.height);
}

String heroSprite(GameState s, String pose) => Art.char('hero_${s.female ? 'f' : 'm'}_$pose');
String heroId(GameState s, String pose) => 'hero_${s.female ? 'f' : 'm'}_$pose';

/// The hero as worn now (realm robe in [pose], robe dye; vm/hero_look.dart) where the board drew the
/// official sprite [refPose] in its untrimmed box [board]. Draw it with BoxFit.contain, bottom centre.
({HeroLook look, Rect box}) modalHero(Sim sim, String pose, Rect board, {String? refPose}) {
  final look = heroLook(sim, pose);
  final ref = heroId(sim.s, refPose ?? pose);
  return (look: look, box: heroFit(look.sprite, ref, spriteRect(ref, board)));
}

/// "1,450" (integers with thousands separators, as the F21 table writes DEF).
String fmtInt(double v) {
  final n = v.round().abs().toString();
  final b = StringBuffer(v < 0 ? '-' : '');
  for (var i = 0; i < n.length; i++) {
    if (i > 0 && (n.length - i) % 3 == 0) b.write(',');
    b.write(n[i]);
  }
  return b.toString();
}

/// 82% (rounded).
String pct(double v) => '${(v * 100).round()}%';

/// +10% (signed, rounded).
String pctPlus(double v) => '+${(v * 100).round()}%';

/// "4:58" (m:ss).
String fmtClock(double seconds) {
  final s = math.max(0, seconds.ceil());
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

/// Minutes and hours of a wait: (minutes) under an hour, else (hours, minutes). Null when endless.
({int h, int m})? waitParts(double seconds) {
  if (seconds.isInfinite || seconds.isNaN) return null;
  final m = math.max(1, (seconds / 60).round());
  return (h: m ~/ 60, m: m % 60);
}

const romans = ['', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X'];

RealmDef realmAt(int i) => i < realms.length ? realms[i] : realmBeyond;

/// "Golden Core 9" / "Iron Bone 9".
String realmLevel(int realm, int level) => '${realmAt(realm).name} $level';
String bodyLevel(L10n t, int stage, int layer) => stage < 0 ? t.mortalBody : '${bodyStageAt(stage).name} $layer';
/// "GC 9".
String realmShortLevel(int realm, int level) => '${realmAt(realm).id} $level';

BodyStageDef bodyStageAt(int i) => i >= 0 && i < bodyStages.length ? bodyStages[i] : bodyStageBeyond;

/// The body stage glyphs (铜皮 ... 金身, the sealed 金刚 past Golden Body).
String bodyHanzi(int i) => bodyStageAt(i).hanzi;

/// The realm seal image of the kit (`kit/status/seal_05_gc`).
String realmSealArt(int i) => Art.ui('kit/status/seal_${(i + 1).toString().padLeft(2, '0')}_${realmAt(i).id.toLowerCase()}');

/// Gate pill quality -> the rarity frame its slot uses (Low, Mid, High, Perfect; board F03: High = Earth).
String gradeFrame(int grade) => Art.ui('kit/rarity/rarity_${const ['mortal', 'spirit', 'earth', 'heaven'][grade.clamp(0, 3)]}');

/// The rarity frame of a stackable item's slot (boards F03-F08, F21/F22). DOC: the boards' choices.
String itemFrame(String id) => Art.ui('kit/rarity/rarity_${const {
      'heart_calming_pill': 'spirit', 'insight_pill': 'earth', 'clear_mind_pill': 'mortal', 'qi_recovery_pill': 'spirit',
      'mending_pill': 'mortal', 'healing_pill': 'spirit', 'marrow_pill': 'spirit', 'spirit_crystal': 'spirit',
      'thunder_hawk_blood': 'earth', 'flame_ape_blood': 'spirit', 'iron_ore': 'mortal', 'lightning_ward_pill': 'spirit',
    }[id] ?? 'mortal'}');

String itemIcon(String id) => Art.ui(items[id]?.icon ?? 'items/pills/pill_healing');
String itemName(String id) => items[id]?.name ?? id;

/// Alchemy level of each pill (content/07-Alchemy recipe tables).
const alchemyLevel = <String, int>{
  'clear_mind_pill': 12, 'heart_calming_pill': 28, 'insight_pill': 40, 'lightning_ward_pill': 38, 'healing_pill': 5,
  'qi_recovery_pill': 30, 'mending_pill': 12, 'marrow_pill': 25, 'minor_qi_recovery_pill': 3,
};

/// Mining level of each ore vein (content/08-Life-Skills "Mining", content/mining.dart).
final miningLevel = <String, int>{for (final n in miningNodes) if (!n.m2) n.ore: n.level};

/// Where a gate material comes from, from content: the boss whose signature drop it is (and its map),
/// the map that drops it, or the Spirit Fields herb and its Farming level (content/fields.dart).
String materialSource(L10n t, String id) {
  final boss = bossMap(id);
  if (boss != null) return t.bsSourceBoss(monsters[boss.boss]?.name ?? '', boss.name);
  final map = materialMap(id);
  if (map != null) return map.name;
  final herb = herbs.where((h) => h.id == id).firstOrNull;
  if (herb != null) return '${t.lfFarming} ${herb.level}';
  return '';
}

/// The first combat map that drops [id] as a map material, or whose boss drops it (F05 sources).
MapDef? materialMap(String id) {
  for (final m in maps) {
    if (m.materials.containsKey(id)) return m;
  }
  return null;
}

MapDef? bossMap(String id) {
  for (final m in maps) {
    if (m.bossSig.containsKey(id)) return m;
  }
  return null;
}

/// The seal of the F70 card: the board's 竹林 for the bamboo grove; others by kind (assumption).
String groundSeal(GroundDef g) => const {'bamboo_hermitage': '竹林'}[g.id] ?? (g.meditate ? '静修' : '炼体');

/// The element disc of a ground / map (`kit/rarity/el_wood`), or null for no element.
String? elemArt(Elem e) => e == Elem.none ? null : Art.ui('kit/rarity/el_${e.name}');

/// The icon of an unlock (F06 "New paths", F69 card and chips). DOC: the boards F06 / F69.
String unlockIcon(String id) => Art.ui(const {
      'routines': 'hub/act_auto',
      'loadouts': 'items/armor/robe_t3',
      'forging': 'items/drops/furnace_bronze',
      'woodcutting': 'items/drops/axe_iron',
      'daily_quests': 'kit/rewards/quest_daily',
      'art_slot_2': 'items/techniques/art_flying_sword',
      'art_slot_3': 'items/techniques/art_flying_sword',
      'pet_slot_2': 'hub/pets',
      'pet_slot_3': 'hub/pets',
      'method_slot_2': 'items/techniques/method_void_heart',
      'reforge_2': 'items/drops/furnace_bronze',
      'pets': 'hub/pets',
      'rebirth': 'hub/rebirth',
      'tribulations': 'kit/vfx/fx_lightning',
      'alchemy': 'hub/alchemy',
      'body': 'hub/act_train',
      'train': 'hub/act_train',
      'combat_maps': 'hub/act_battle',
      'equipment': 'hub/gear',
      'sword_pavilion': 'hub/shop',
      'mining': 'items/drops/pickaxe_copper',
      'pendant_slot': 'items/armor/pendant_t1',
      'pavilion_rotating': 'hub/shop',
      'achievements': 'kit/rewards/ach_gold',
      'trial_tower': 'kit/map/node_tower',
      'spirit_fields': 'items/materials/seed_pouch',
      'fishing': 'items/pills/rod_iron',
      'cooking': 'screens/skill_cooking',
    }[id] ?? (id.startsWith('dungeon') ? 'kit/map/node_dungeon' : id.startsWith('worker') ? 'hub/alchemy' : 'kit/rewards/tag_new'));

/// Short chip label of an unlock on F69 ("Loadouts ×3", "Dungeon 1", "Art slot 2").
String unlockChip(L10n t, UnlockDef u) => switch (u.id) {
      'loadouts' => t.ucLoadouts('${LoadoutsState.defaultPrios.length}'),
      'art_slot_2' || 'art_slot_3' => t.ucArtSlot(u.id.substring(9)),
      'worker_slot_2' => t.ucWorker2,
      'worker_slot_3' => t.ucWorker3,
      'pavilion_rotating' => t.ucPavilion,
      'pet_slot_2' || 'pet_slot_3' => t.ucPetSlot(u.id.substring(9)),
      'method_slot_2' => t.ucMethodSlot('2'),
      'reforge_2' => t.ucReforge2,
      _ => u.id.startsWith('dungeon_') ? t.mDungeonN(u.id.substring(8)) : u.name, // Spirit Fields and the rest: the content name
    };

/// The F06 "New paths open" of entering realm [realm]: the shipped unlocks at its level 1 and the
/// region that opens with it (00-Registry §1, content/maps.dart regions).
List<({String icon, String name, String? sub, String? badge, bool isNew})> newPaths(L10n t, int realm, {List<String>? ids}) {
  final out = <({String icon, String name, String? sub, String? badge, bool isNew})>[];
  final list = ids != null
      ? [for (final id in ids) unlockById(id)]
      : [for (final u in unlocks) if (u.shipped && u.realm == realm && u.level == 1) u];
  for (final u in list) {
    if (u.id == 'train' || u.id == 'tribulations') continue; // shown with Body / just cleared
    final dungeon = u.id.startsWith('dungeon_');
    out.add((
      icon: unlockIcon(u.id),
      name: dungeon ? u.name.split(' · ').last : unlockChip(t, u),
      sub: dungeon ? t.mDungeonN(u.id.substring(8)) : null,
      badge: u.id.startsWith('worker_slot_') ? '${u.id.substring(12)}/${u.id.substring(12)}' : null,
      isNew: out.isEmpty,
    ));
  }
  for (final r in regions) {
    if (r.minRealm == realm && r.n > 1) out.add((icon: Art.ui('hub/map'), name: r.name, sub: t.mRegionN('${r.n}'), badge: null, isNew: false));
  }
  return out.take(4).toList();
}

/// Memory Fragment lines by realm (content/memories.dart, 01-GDD "Memory Fragments": working lines I-V).
Map<int, String> get memoryLines => {for (final m in memories) if (m.line != null) m.n: m.line!}; // a getter: the lines follow a language switch

/// Effect of [n] stacks of an injury ("Qi rate ×0.64 · ATK −10%").
({String rate, String stat}) injuryEffect(InjuryType t, int n) {
  final p = injuryParts(n);
  return (rate: '×${p.mult}', stat: '−${p.pct}%');
}

/// The numbers of [n] injury stacks: the rate multiplier ("0.64") and the ATK / DEF cut in % ("10").
({String mult, String pct}) injuryParts(int n) {
  final rate = math.pow(injuryRateMult, n).toDouble();
  final r = rate.toStringAsFixed(rate >= .1 ? 2 : 3).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  final cut = math.min(1 - injuryStatFloor, injuryStatCut * n);
  return (mult: r, pct: '${(cut * 100).round()}');
}

/// "Qi rate ×0.64 · ATK −10%" / "Tempering ×0.64 · DEF −10%" (Hub buffs sheet, injury sheets).
String injuryEffectLine(L10n t, InjuryType type, int n) {
  final p = injuryParts(n);
  return type == InjuryType.qiDeviation ? t.injQiDeviationEffect(p.mult, p.pct) : t.injInternalEffect(p.mult, p.pct);
}

/// Seconds left on the newest stack of [t] (the one a failure just added).
double newestStackLeft(GameState s, InjuryType t) {
  var best = 0.0;
  for (final i in s.injuries) {
    if (i.type == t && i.remaining > best) best = i.remaining;
  }
  return best;
}

/// Seconds left on the oldest stack of [t] (F04 "You already carry ×1 (2:41 left)").
double oldestStackLeft(GameState s, InjuryType t) {
  double? best;
  for (final i in s.injuries) {
    if (i.type == t && (best == null || i.remaining < best)) best = i.remaining;
  }
  return best ?? 0;
}

/// Chance pills in a slot cycle: empty, then each owned chance pill (two of the same need two owned).
List<String?> chanceOptions(Sim sim, int slot) {
  final other = sim.s.chancePills.length > 1 - slot ? sim.s.chancePills[1 - slot] : null;
  return [
    null,
    for (final id in chancePillBonus.keys)
      if (sim.count(id) >= (other == id ? 2 : 1)) id,
  ];
}

/// The chance pill to suggest in an empty slot when none is owned: the best one (F03 "Alchemy 40").
String bestChancePill(Set<String> except) {
  final ids = chancePillBonus.keys.toList()..sort((a, b) => chancePillBonus[b]!.compareTo(chancePillBonus[a]!));
  return ids.firstWhere((i) => !except.contains(i), orElse: () => ids.first);
}

/// The lightning resist sources of a fight in progress, as the core counts them (sim/tribulation.dart):
/// each completed body stage 5%, Lightning Tempering mastery, the Lightning Ward Pill 20% if one was used.
Map<String, double> tribResistParts(L10n t, Sim sim, bool ward) => {
      for (var i = 0; i < sim.completedBodyStages && i < bodyStages.length; i++) bodyStages[i].name: tribStageResist,
      if (sim.masteryLightningResist > 0) exercises['lightning_tempering']!.name: sim.masteryLightningResist,
      if (ward) t.mWardPill: lightningWardResist,
    };

/// "~12 s", "~3m 20s", "~2h 5m" (the Heart Demon estimates); null when it never happens.
String? fmtSecondsApprox(L10n t, double s) {
  if (!s.isFinite || s < 0) return null;
  final n = math.max(1, s.round());
  if (n < 60) return '~${t.tuSec('$n')}';
  if (n < 3600) return '~${t.tuMS('${n ~/ 60}', (n % 60).toString().padLeft(2, '0'))}';
  return '~${t.tuHM('${n ~/ 3600}', '${(n % 3600) ~/ 60}')}';
}

/// The Heart Demon (Tribulation IV): the hero sprite, flipped and tinted near-black violet.
const mirrorTint = ColorFilter.matrix(<double>[
  .16, .06, .06, 0, 18, //
  .05, .05, .05, 0, 4, //
  .14, .08, .22, 0, 30, //
  0, 0, 0, 1, 0,
]);
