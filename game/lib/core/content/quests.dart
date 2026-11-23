// Quests, achievements, titles, mail and the offline rank sample (content/11-Quests-Achievements,
// content/13-Sect-Events §3, content/14-UI-Tutorial §1.2 / §2.5; boards F54 Quests, F55 Honours,
// F56 Ranks, F68 Mail). Rules: sim/quests.dart, sim/honours.dart, sim/mail.dart, sim/ranks.dart.
part of '../data.dart';

// ------------------------------------------------------------------ rewards
/// A reward line before it is resolved for the player: [id] is an item id or one of
///   'S'      Spirit Stones × S (S = 500 × realm tier, 11-Quests §1)
///   'stones' a fixed number of Spirit Stones · 'jade' · 'insight' · 'karma'
///   'core' / 'ore' Beast Core / Ore of the player's tier (T#)
///   'temper10m' a Tempering burst: 10 min of training · 'gear_earth' a random Earth+ gear piece of
///   your tier · 'weapon_spirit' a Spirit sword of your tier · 'egg' Spirit Beast Egg (T#) or Dao
///   Pattern Stone from VB.
class QReward {
  final String id;
  final double n;
  const QReward(this.id, this.n);
}

/// S = 500 × realm tier (11-Quests §1). Realm tier = the realm's place on the ladder (MO 1 ... GC 5):
/// the board's "Defeat 200 monsters · 2.5K" at Golden Core.
const questStonesPerTier = 500.0;
double questS(int realm) => questStonesPerTier * (realm + 1);

/// The ore a quest pays at tier T# (F54 shows Thunder Crystal at GC: the Mining table's T1 Copper,
/// T2 Iron, T3 Thunder Crystal).
const questOreByTier = ['copper_ore', 'copper_ore', 'iron_ore', 'thunder_crystal', 'ice_jade', 'starsilver', 'void_stone']; // T4-T6: v1.0

// ------------------------------------------------------------------ daily quests (11-Quests §1)
class DailyQuestDef {
  final String id;
  /// What counts: an event kind fed by the sim (sim/quests.dart `_qCount`).
  final String track;
  final int target;
  /// The system it needs: an unlock id (content/unlocks.dart), 'level9' (Qi level 9 reached), or null.
  final String? requires;
  final List<QReward> reward;
  final String icon; // under assets/m1/ui/
  /// Where › goes: battle | boss | meditate | train | mining | woodcutting | fishing | cooking | alchemy | forge | salvage |
  /// dungeons | tower | none
  final String go;
  const DailyQuestDef(this.id, this.track, this.target, this.requires, this.reward, this.icon, this.go);
}

const dailyQuests = <DailyQuestDef>[
  DailyQuestDef('dq_qi3', 'qiLevel', 3, null, [QReward('S', 1), QReward('qi_gathering_pill', 1)], 'kit/rarity/stat_breakthrough', 'meditate'),
  DailyQuestDef('dq_tap', 'tap', 500, null, [QReward('S', 1)], 'hub/act_cultivate', 'meditate'),
  DailyQuestDef('dq_kill', 'kill', 200, 'combat_maps', [QReward('S', 1), QReward('core', 5)], 'hub/act_battle', 'battle'),
  DailyQuestDef('dq_boss', 'boss', 3, 'combat_maps', [QReward('refining_stone', 3)], 'kit/map/node_boss', 'boss'),
  DailyQuestDef('dq_offline', 'offline', 1, null, [QReward('jade', 5)], 'hub/act_auto', 'none'),
  DailyQuestDef('dq_mine', 'ore', 50, 'mining', [QReward('ore', 10)], 'items/drops/pickaxe_iron', 'mining'),
  DailyQuestDef('dq_pills', 'brew', 3, 'alchemy', [QReward('spirit_grass', 10)], 'hub/alchemy', 'alchemy'),
  DailyQuestDef('dq_body', 'bodyOrMastery', 2, 'body', [QReward('medicinal_bath', 1)], 'hub/act_train', 'train'),
  DailyQuestDef('dq_bath', 'bath', 1, 'body', [QReward('temper10m', 1)], 'items/pills/bath_medicinal', 'train'),
  DailyQuestDef('dq_enhance', 'enhance', 3, 'forging', [QReward('refining_stone', 3)], 'screens/skill_forging', 'forge'),
  DailyQuestDef('dq_salvage', 'salvage', 10, 'forging', [QReward('S', 1)], 'screens/skill_forging', 'salvage'),
  DailyQuestDef('dq_wood', 'wood', 50, 'woodcutting', [QReward('wood', 10)], 'items/materials/wood_spirit', 'woodcutting'),
  DailyQuestDef('dq_dungeon', 'dungeon', 2, 'dungeon_1', [QReward('refining_stone', 5)], 'kit/map/node_dungeon', 'dungeons'),
  DailyQuestDef('dq_fish', 'fish', 30, 'fishing', [QReward('fish', 5)], 'items/materials/fish_silver_carp', 'fishing'),
  DailyQuestDef('dq_cook', 'cook', 3, 'cooking', [QReward('spirit_rice', 10)], 'screens/skill_cooking', 'cooking'),
  DailyQuestDef('dq_tower', 'tower', 3, 'trial_tower', [QReward('S', 2)], 'kit/map/node_tower', 'tower'),
  DailyQuestDef('dq_pet', 'petFeed', 3, 'pets', [QReward('core', 5)], 'hub/pets', 'none'),
  DailyQuestDef('dq_field', 'harvest', 3, 'spirit_fields', [QReward('seed', 1)], 'items/materials/seed_pouch', 'none'),
  DailyQuestDef('dq_attempt', 'gateAttempt', 1, 'level9', [QReward('insight', 1)], 'kit/rarity/stat_breakthrough', 'meditate'),
  DailyQuestDef('dq_sect', 'sect', 1, 'sect', [QReward('sect_merit', 50)], 'hub/quests', 'none'),
  DailyQuestDef('dq_restore', 'restorePill', 2, 'alchemy', [QReward('mending_pill', 1)], 'items/pills/pill_healing', 'alchemy'),
];

DailyQuestDef dailyQuestById(String id) => dailyQuests.firstWhere((q) => q.id == id, orElse: () => dailyQuests.first);

const dailyQuestCount = 5;
/// Rerolls: 1 free a day (11-Quests §1); a rewarded ad gives +1 more (the app's ad service).
const dailyFreeRerolls = 1, dailyAdRerolls = 1;

/// Daily Merit track (F54): the jade chest at 3/5 (Spirit Stones = one daily quest's S, plus 1 Qi
/// Gathering Pill), the gold chest at 5/5 (+20 Jade, +1 Weekly Chest point).
const meritChestAt = 3;
const meritChest3 = [QReward('S', 1), QReward('qi_gathering_pill', 1)];
const meritChest5Jade = 20;

// ------------------------------------------------------------------ weekly (11-Quests §2)
const weeklyQuests = <DailyQuestDef>[
  DailyQuestDef('wq_tap', 'tap', 10000, null, [QReward('S', 5), QReward('qi_gathering_pill', 2), QReward('jade', 10)], 'hub/act_cultivate', 'meditate'),
];

class WeeklyChestTier {
  final int points;
  final List<QReward> reward;
  const WeeklyChestTier(this.points, this.reward);
}

/// 1 point per day with all 5 dailies done (max 7).
const weeklyChestTiers = <WeeklyChestTier>[
  WeeklyChestTier(2, [QReward('S', 10), QReward('refining_stone', 10)]),
  WeeklyChestTier(4, [QReward('manual_fragment', 3), QReward('jade', 30)]),
  WeeklyChestTier(6, [QReward('egg', 1)]),
  WeeklyChestTier(7, [QReward('jade', 50), QReward('gear_earth', 1)]),
];
const weeklyChestMax = 7;

// ------------------------------------------------------------------ the Path of Cultivation (11-Quests §3)
/// One step of the main quest. [kind] / [arg] / [n] are read by sim/quests.dart `pathProgress`:
///   reach (arg = 'MO' / realm index, n = level) · killsOn (arg map id, n kills) · equipSword · exercise (arg id) ·
///   mine (arg ore id, n) · boss (arg map id) · craft (arg item id) · forge · dungeon (arg id) · body (n = stages done) ·
///   trib (arg id) · skill (arg skill id, n level) · tower (n floor) · viewRebirth · pet (own a pet) · plant (plant a
///   Spirit Field) · arts (n combat arts equipped). Boss and dungeon steps on a map or dungeon this build doesn't
///   have are skipped like steps on a system that isn't live.
class PathStep {
  final String kind, arg;
  final int n;
  /// A system that must be live in this build; steps whose system isn't are skipped.
  final String? requires;
  const PathStep(this.kind, {this.arg = '', this.n = 0, this.requires});
}

class PathChapter {
  final int n;
  final String nameEn, realmsEn, seal; // seal: the realm hanzi on the Path card (F54 金丹)
  /// The chapter's last realm (index): once you have been past it, its one-off steps count as done
  /// (a save older than the quest system has no counters for them).
  final int topRealm;
  final List<PathStep> steps;
  final List<QReward> reward;
  /// The chapter's story beats (01-GDD "Story": reclaiming old techniques, people who knew your past
  /// self, hints about the betrayal): [intro] while the chapter runs, [outro] once its steps are done.
  /// Shown on the Path tab's chapter parchment (F54), two short lines at most.
  final String introEn, outroEn;
  const PathChapter(this.n, this.nameEn, this.realmsEn, this.seal, this.topRealm, this.steps, this.reward,
      {String intro = '', String outro = ''}) : introEn = intro, outroEn = outro;
  String get name => ContentText.t('chapter.$n.name', nameEn);
  String get realms => ContentText.t('chapter.$n.realms', realmsEn);
  String get intro => introEn.isEmpty ? '' : ContentText.t('chapter.$n.intro', introEn);
  String get outro => outroEn.isEmpty ? '' : ContentText.t('chapter.$n.outro', outroEn);
}

/// Each step's reward: ×25 Jade (the Next Goal bubble on F01 / F69 boards, 14-UI-Tutorial §1.2).
const pathStepJade = 25;

const pathChapters = <PathChapter>[
  PathChapter(1, 'The Lowly Disciple', 'MO–QS', '开脉', 2, [
    PathStep('reach', arg: '0', n: 5),
    PathStep('killsOn', arg: 'map01', n: 10),
    PathStep('equipSword'),
    PathStep('reach', arg: '1', n: 1),
    PathStep('exercise', arg: 'stone_lifting'),
    PathStep('mine', arg: 'copper_ore', n: 20),
    PathStep('boss', arg: 'map01'),
    PathStep('reach', arg: '2', n: 9),
    PathStep('craft', arg: 'foundation_pill'),
  ], [QReward('weapon_spirit', 1), QReward('jade', 50)],
      intro: 'A weak body and a broom in the outer court. Fine. I have opened these meridians before.',
      outro: 'The outer disciples whisper about the new one who breathes like an elder. Let them.'),
  PathChapter(2, 'Laying the Foundation', 'FE', '筑基', 3, [
    PathStep('reach', arg: '3', n: 1),
    PathStep('boss', arg: 'map02'),
    PathStep('forge'),
    PathStep('dungeon', arg: 'd1'),
    PathStep('body', n: 1),
    PathStep('boss', arg: 'map04'),
    PathStep('craft', arg: 'golden_core_pill'),
  ], [QReward('talisman_earth', 1), QReward('medicinal_bath', 3)],
      intro: 'The old smith stares at how I hold a sword. "Only one sect held a blade like that. It burned long ago."',
      outro: 'My foundation holds. And someone out there still remembers the sect that burned.'),
  PathChapter(3, 'Forming the Core', 'GC', '金丹', 4, [
    PathStep('trib', arg: 'trib1'),
    PathStep('skill', arg: 'mining', n: 40),
    PathStep('body', n: 2),
    PathStep('boss', arg: 'map06'),
    PathStep('tower', n: 10, requires: 'trial_tower'),
    PathStep('viewRebirth'),
    PathStep('craft', arg: 'nascent_pill'),
  ], [QReward('jade', 100), QReward('insight', 3)],
      intro: 'A wandering elder hears me breathe and goes pale. "I heard that breath once, a hundred years ago."',
      outro: 'My core is gold. And the old soul stirs: I have walked this road more than once.'),
  // v1.0 (M2): chapters 4-6 (11-Quests §3). Chapter 6 follows "the same pattern": survive the tribulation,
  // clear the realm's 3 maps and its dungeon, a body milestone (Jade Flesh done); the next gate pill
  // (Mahayana Pill) is M3, so its step waits for that build.
  PathChapter(4, 'Birth of the Nascent Soul', 'NS', '元婴', 5, [
    PathStep('trib', arg: 'trib2'),
    PathStep('pet', requires: 'pets'),
    PathStep('plant', requires: 'spirit_fields'),
    PathStep('boss', arg: 'map10'),
    PathStep('body', n: 3),
  ], [QReward('beast_egg_t4', 1), QReward('jade', 100)],
      intro: 'The Nascent Soul opens my inner eye. A spirit beast follows me home as if it knew me once.',
      outro: 'The Corpse King spoke my old name as it fell. The dead remember what the living were told to forget.'),
  PathChapter(5, 'Forging the Soul', 'SF', '化神', 6, [
    PathStep('trib', arg: 'trib3'),
    PathStep('sect', requires: 'sect'),
    PathStep('boss', arg: 'map12'),
    PathStep('arts', n: 3),
  ], [QReward('gear_heaven', 1)],
      intro: 'The dreams come sharper now: a sect hall, two cups of wine, a hand on my left shoulder.',
      outro: "The Golden Roc's feathers bear my old sect's mark. Whoever struck me down did not act alone."),
  PathChapter(6, 'Breaking the Void', 'VB', '破虚', 7, [
    PathStep('trib', arg: 'trib4'),
    PathStep('boss', arg: 'map15'),
    PathStep('boss', arg: 'map16'),
    PathStep('boss', arg: 'map17'),
    PathStep('dungeon', arg: 'd5', requires: 'dungeon_5'),
    PathStep('body', n: 4),
  ], [QReward('jade', 150), QReward('gear_heaven', 1), QReward('karma', 1)],
      intro: 'The void is thin here. Through it I glimpse the sky over my old sect, still the colour of blood.',
      outro: 'The void parts, and a voice I trusted for a hundred years says: "So. You came back."'),
];

// ------------------------------------------------------------------ achievements (11-Quests §4)
/// Categories as the F55 chips name them (the doc's "Equipment & Dungeons" = Gear, "Life Skills" = Skills).
const achCategories = ['cultivation', 'body', 'rebirth', 'combat', 'gear', 'skills', 'collection', 'social'];

class AchDef {
  final String id, nameEn, goalEn, cat;
  /// The bonus as the doc writes it ("+13% Qi") and its kind line (F55: PERMANENT, BREAKTHROUGH).
  final String bonusEn, kind;
  /// Applied effects once claimed: qi, temper, hp, def, atk, maxQi, btChance, ... (shares: .13 = +13%).
  final Map<String, double> fx;
  /// One-time grants on claim (Faithful: Jade ×200, Deep Root: Karma ×2).
  final List<QReward> grant;
  /// Ring tier from the bonus size (bronze ≤3%, silver 4–9%, gold 10–19%, jade ≥20%; 14-UI-Tutorial).
  final double size;
  final String icon; // under assets/m1/ui/; realm achievements use the realm seal + hanzi
  final String? hanzi;
  /// What a locked row says it needs (F55 "Nascent Pill + Tribulation II").
  final String? needsEn;
  const AchDef(this.id, this.nameEn, this.goalEn, this.cat, this.bonusEn, this.kind, this.fx, this.size, this.icon,
      {this.grant = const [], this.hanzi, String? needs}) : needsEn = needs;
  String? get needs => needsEn == null ? null : ContentText.t('ach.$id.needs', needsEn!);
  String get name => ContentText.t('ach.$id.name', nameEn);
  String get goal => ContentText.t('ach.$id.goal', goalEn);
  String get bonus => bonusEn.isEmpty ? '' : ContentText.t('ach.$id.bonus', bonusEn);
  String get ring => size >= 20 ? 'ach_jade' : size >= 10 ? 'ach_gold' : size >= 4 ? 'ach_silver' : 'ach_bronze';
}

const _perm = 'PERMANENT', _bt = 'BREAKTHROUGH', _once = 'ONE-TIME', _unl = 'UNLOCK';
const _sq = 'kit/status/seal_', _rr = 'kit/rarity/';

final achievements = <AchDef>[
  // Cultivation (Qi)
  AchDef('first_breath', 'First Breath', 'Reach Qi Condensation', 'cultivation', '+3% Qi', _perm, {'qi': .03}, 3, '${_sq}02_qc', hanzi: '凝气'),
  AchDef('boundless_sea', 'Boundless Sea', 'Reach Qi Sea', 'cultivation', '+3% Qi', _perm, {'qi': .03}, 3, '${_sq}03_qs', hanzi: '气海'),
  AchDef('foundation_laid', 'Foundation Laid', 'Reach Foundation Establishment', 'cultivation', '+6% Qi', _perm, {'qi': .06}, 6, '${_sq}04_fe', hanzi: '筑基'),
  AchDef('golden_core', 'Golden Core', 'Reach Golden Core', 'cultivation', '+13% Qi', _perm, {'qi': .13}, 13, '${_sq}05_gc', hanzi: '金丹',
      needs: 'Golden Core Pill + Tribulation I'),
  AchDef('nascent_soul', 'Nascent Soul', 'Reach Nascent Soul', 'cultivation', '+13% Qi', _perm, {'qi': .13}, 13, '${_sq}06_ns', hanzi: '元婴',
      needs: 'Nascent Pill + Tribulation II'),
  AchDef('soul_forged', 'Soul Forged', 'Reach Soul Formation', 'cultivation', '+20% Qi', _perm, {'qi': .20}, 20, '${_sq}07_sf', hanzi: '化神',
      needs: 'Soul Nurturing Pill + Tribulation III'),
  AchDef('beyond_void', 'Beyond the Void', 'Reach Void Breaking', 'cultivation', '+20% Qi', _perm, {'qi': .20}, 20, '${_sq}08_vb', hanzi: '破虚'),
  AchDef('mahayana', 'Mahayana', 'Reach Mahayana', 'cultivation', '+20% Qi', _perm, {'qi': .20}, 20, '${_sq}09_ma', hanzi: '大乘'),
  AchDef('on_the_brink', 'On the Brink', 'Reach Great Ascension', 'cultivation', '+25% Qi', _perm, {'qi': .25}, 25, '${_sq}10_ga', hanzi: '飞升'),
  AchDef('stubborn_heart', 'Stubborn Heart', 'Fail 10 breakthroughs', 'cultivation', '+2% chance', _bt, {'btChance': .02}, 2, '${_rr}stat_breakthrough'),
  AchDef('heaven_defying', 'Heaven-Defying', 'Break through under 30% chance', 'cultivation', '+1% chance', _bt, {'btChance': .01}, 1,
      '${_rr}stat_breakthrough'),
  AchDef('endless_meditation', 'Endless Meditation', 'Use Meditation 1,000 times', 'cultivation', '+5% Meditation', _perm, {'qi': .05}, 5,
      'hub/act_cultivate'),
  AchDef('bitter_lesson', 'Bitter Lesson', 'Survive your first injury', 'cultivation', '+10% recovery', _perm, {'injuryRecovery': .10}, 10,
      'kit/status/st_injury'),
  AchDef('razors_edge', "Razor's Edge", 'Break through with ≤ 1% Qi to spare', 'cultivation', '+6% Qi', _perm, {'qi': .06}, 6, '${_rr}stat_qi'),
  AchDef('brimming_vessel', 'Brimming Vessel', 'Break through 50 times with a full pool', 'cultivation', '+2% Max Qi', _perm, {'maxQi': .02}, 2,
      '${_rr}stat_qi'),
  AchDef('closed_door_hermit', 'Closed-Door Hermit', 'Spend 24 h in total Meditating', 'cultivation', '+13% Qi rate', _perm, {'qi': .13}, 13,
      'hub/act_cultivate'),
  AchDef('iron_discipline', 'Iron Discipline', 'Spend 24 h in total Training', 'cultivation', '+2% Tempering', _perm, {'temper': .02}, 2,
      'hub/act_train'),
  // Body
  AchDef('copper_skin', 'Copper Skin', 'Complete Copper Skin', 'body', '+1% HP', _perm, {'hp': .01}, 1, '${_rr}stat_hp', hanzi: '铜皮'),
  AchDef('iron_bone', 'Iron Bone', 'Complete Iron Bone', 'body', '+1% DEF', _perm, {'def': .01}, 1, '${_rr}stat_def', hanzi: '铁骨'),
  AchDef('silver_marrow', 'Silver Marrow', 'Complete Silver Marrow', 'body', '+2% HP', _perm, {'hp': .02}, 2, '${_rr}stat_hp', hanzi: '银髓'),
  AchDef('jade_flesh', 'Jade Flesh', 'Complete Jade Flesh', 'body', '+2% DEF', _perm, {'def': .02}, 2, '${_rr}stat_def', hanzi: '玉肌'),
  AchDef('golden_body', 'Golden Body', 'Complete Golden Body', 'body', '+3% HP', _perm, {'hp': .03}, 3, '${_rr}stat_hp'),
  AchDef('diamond_vajra', 'Diamond Vajra', 'Complete Diamond Vajra Body', 'body', '+3% DEF', _perm, {'def': .03}, 3, '${_rr}stat_def'),
  AchDef('well_rounded', 'Well-Rounded', 'All exercises to mastery 25', 'body', '+3% Tempering', _perm, {'temper': .03}, 3, '${_rr}stat_tempering'),
  AchDef('grandmaster_body', 'Grandmaster of the Body', 'Any exercise to mastery 99', 'body', '+5% its stat', _perm, {'exerciseStat': .05}, 5,
      '${_rr}stat_tempering'),
  AchDef('bath_lover', 'Bath Lover', 'Use 100 Medicinal Baths', 'body', '+10% bath time', _perm, {'bathTime': .10}, 10, 'items/pills/bath_medicinal'),
  AchDef('unbroken_body', 'Unbroken Body', 'Farm 1 h straight without a retreat', 'body', '+2% Max HP', _perm, {'hp': .02}, 2, '${_rr}stat_hp'),
  AchDef('perfect_routine', 'Perfect Routine', 'Run a 3-step Routine 8 h without injury', 'body', '+5% base regen', _perm, {'regen': .05}, 5,
      'hub/act_auto'),
  // Rebirth
  AchDef('a_new_life', 'A New Life', 'Rebirth once', 'rebirth', '+1% Tempering', _perm, {'temper': .01}, 1, 'hub/rebirth'),
  AchDef('old_soul', 'Old Soul', 'Rebirth 5 times', 'rebirth', '+13% Qi', _perm, {'qi': .13}, 13, 'hub/rebirth'),
  AchDef('eternal_wanderer', 'Eternal Wanderer', 'Rebirth 20 times', 'rebirth', '+20% Qi', _perm, {'qi': .20}, 20, 'hub/rebirth'),
  AchDef('prodigy_reborn', 'Prodigy Reborn', 'Regain your best realm in half the time', 'rebirth', '+13% Qi', _perm, {'qi': .13}, 13, 'hub/rebirth'),
  AchDef('deep_root', 'Deep Root', 'Rebirth from Void Breaking or later', 'rebirth', 'Karma ×2', _once, {}, 10, 'hub/rebirth',
      grant: [QReward('karma', 2)]),
  // Combat
  AchDef('first_blood', 'First Blood', 'Defeat 100 monsters', 'combat', '+1% ATK', _perm, {'atk': .01}, 1, 'hub/act_battle'),
  AchDef('slayer', 'Slayer', 'Defeat 10,000 monsters', 'combat', '+2% ATK', _perm, {'atk': .02}, 2, 'hub/act_battle'),
  AchDef('calamity', 'Calamity', 'Defeat 1,000,000 monsters', 'combat', '+3% ATK', _perm, {'atk': .03}, 3, 'hub/act_battle'),
  AchDef('boss_hunter', 'Boss Hunter', 'Defeat every boss on maps 1–8', 'combat', '+2% boss dmg', _perm, {'bossDmg': .02}, 2, 'kit/map/node_boss'),
  AchDef('bane_of_beasts', 'Bane of Beasts', 'Defeat every boss on maps 9–17', 'combat', '+3% boss dmg', _perm, {'bossDmg': .03}, 3, 'kit/map/node_boss'),
  AchDef('heavens_executioner', "Heaven's Executioner", 'Defeat every boss on maps 18–26', 'combat', '+5% boss dmg', _perm, {'bossDmg': .05}, 5,
      'kit/map/node_boss'),
  AchDef('vipers_bane', "Viper's Bane", 'Defeat Bamboo Viper King 100 times', 'combat', '+1% Wood resist', _perm, {'resWood': .01}, 1,
      '${_rr}el_wood'),
  AchDef('five_phases', 'Five Phases', 'Clear one map of each element', 'combat', '+2% element dmg', _perm, {'elemDmg': .02}, 2, '${_rr}el_fire'),
  AchDef('untouchable', 'Untouchable', 'Win a boss fight without taking damage', 'combat', '+1% Dodge', _perm, {'dodge': .01}, 1, '${_rr}stat_dodge'),
  AchDef('thunder_walker', 'Thunder Walker', 'Win 3 tribulations on the first try', 'combat', '+3% lightning res', _perm, {'resLightning': .03}, 3,
      'kit/vfx/fx_lightning'),
  AchDef('tower_climber', 'Tower Climber', 'Trial Tower floor 50', 'combat', '+2% all stats', _perm, {'all': .02}, 2, 'kit/map/node_tower'),
  AchDef('tower_master', 'Tower Master', 'Trial Tower floor 200', 'combat', '+3% all stats', _perm, {'all': .03}, 3, 'kit/map/node_tower'),
  // Equipment & Dungeons
  AchDef('lucky_find', 'Lucky Find', 'Obtain a Heaven item', 'gear', '+1% drop rarity', _perm, {'dropRarity': .01}, 1, 'kit/rarity/rarity_heaven'),
  AchDef('immortals_favor', "Immortal's Favor", 'Obtain an Immortal item', 'gear', '+2% drop rarity', _perm, {'dropRarity': .02}, 2,
      'kit/rarity/rarity_immortal'),
  AchDef('master_smith', 'Master Smith', 'Enhance an item to +15', 'gear', '+5% enhance', _perm, {'enhance': .05}, 5, 'screens/skill_forging'),
  AchDef('hoarders_regret', "Hoarder's Regret", 'Salvage 200 items manually', 'gear', 'Auto-salvage', _unl, {}, 3, 'screens/skill_forging'),
  AchDef('recycler', 'Recycler', 'Salvage 1,000 items', 'gear', '+5% salvage yield', _perm, {'salvage': .05}, 5, 'screens/skill_forging'),
  AchDef('dungeon_diver', 'Dungeon Diver', 'Clear 100 dungeon runs', 'gear', '+1 entry stored', _perm, {'entryCap': 1}, 3, 'kit/map/node_dungeon'),
  AchDef('secret_realm', 'Secret Realm Conqueror', 'Clear D1–D5 at max tier', 'gear', '+2% all stats', _perm, {'all': .02}, 2, 'kit/map/node_dungeon'),
  // Life Skills (25 / 50 / 75 / 99)
  ..._skillAch('miner', 'Miner', 'Mining', '% Mining speed', 'mineSpeed', 'items/drops/pickaxe_iron'),
  ..._skillAch('woodcutter', 'Woodcutter', 'Woodcutting', '% Woodcutting speed', 'woodSpeed', 'items/drops/axe_iron'),
  ..._skillAch('angler', 'Angler', 'Fishing', '% Fishing speed', 'fishSpeed', 'items/materials/pearl_spirit'),
  ..._skillAch('farmer', 'Farmer', 'Farming', '% growth speed', 'growSpeed', 'items/materials/seed_pouch'),
  ..._skillAch('alchemist', 'Alchemist', 'Alchemy', '% pill success', 'pillSuccess', 'hub/alchemy'),
  AchDef('chef_1', 'Chef I', 'Cooking 25', 'skills', '+5% meal time', _perm, {'mealTime': .05}, 5, 'screens/skill_cooking'),
  AchDef('chef_2', 'Chef II', 'Cooking 50', 'skills', '+10% meal time', _perm, {'mealTime': .10}, 10, 'screens/skill_cooking'),
  AchDef('chef_3', 'Chef III', 'Cooking 75', 'skills', '+15% meal time', _perm, {'mealTime': .15}, 15, 'screens/skill_cooking'),
  AchDef('chef_4', 'Chef IV', 'Cooking 99', 'skills', '+20% meal time', _perm, {'mealTime': .20}, 20, 'screens/skill_cooking'),
  ..._skillAch('smith', 'Smith', 'Forging', '% forge quality', 'forgeQuality', 'screens/skill_forging'),
  AchDef('jack_of_all', 'Jack of All Trades', 'All 7 life skills to 50', 'skills', '+1 worker slot', _perm, {'workerSlot': 1}, 10, 'hub/alchemy'),
  // Collection
  AchDef('beast_tamer', 'Beast Tamer', 'Own 5 pets', 'collection', '+2% pet stats', _perm, {'petStats': .02}, 2, 'hub/pets'),
  AchDef('menagerie', 'Menagerie', 'Own every pet', 'collection', '+5% pet stats', _perm, {'petStats': .05}, 5, 'hub/pets'),
  AchDef('scholar', 'Scholar', 'Learn 10 techniques', 'collection', '+2% Comprehension', _perm, {'comprehension': .02}, 2,
      'items/techniques/method_basic_breathing'),
  AchDef('library_dao', 'Library of the Dao', 'Learn every technique', 'collection', '+33% Qi', _perm, {'qi': .33}, 33,
      'items/techniques/method_azure_cloud'),
  AchDef('pill_encyclopedia', 'Pill Encyclopedia', 'Craft every pill once', 'collection', '+3% pill effect', _perm, {'pillEffect': .03}, 3,
      'items/pills/pill_foundation'),
  AchDef('gourmet', 'Gourmet', 'Cook every meal once', 'collection', '+5% meal effect', _perm, {'mealEffect': .05}, 5, 'screens/skill_cooking'),
  AchDef('sword_collector', 'Sword Collector', 'Own one sword of each type', 'collection', '+2% Damage', _perm, {'atk': .02}, 2,
      'items/swords/jian_t1_iron'),
  AchDef('hundred_blades', 'Hundred Blades', 'Own 30 different named swords', 'collection', '+3% Damage', _perm, {'atk': .03}, 3,
      'items/swords/saber_t2_moonlit'),
  AchDef('legend_bearer', 'Legend Bearer', 'Own a legendary sword', 'collection', '+3% Crit Dmg', _perm, {'critDmg': .03}, 3,
      'items/swords/leg_thunder_hawks_talon'),
  AchDef('sword_saint', "Sword Saint's Armory", 'Own every legendary sword', 'collection', '+5% Damage', _perm, {'atk': .05}, 5,
      'items/swords/leg_frost_qilin_horn_blade'),
  AchDef('wanderer_grounds', 'Wanderer of Grounds', 'Unlock 5 Cultivation Grounds', 'collection', '+13% Qi, Tempering', _perm,
      {'qi': .13, 'temper': .13}, 13, 'kit/map/node_ground_meditate'),
  AchDef('master_grounds', 'Master of Grounds', 'Unlock 13 Cultivation Grounds', 'collection', '+20% Qi, Tempering', _perm,
      {'qi': .20, 'temper': .20}, 20, 'kit/map/node_ground_meditate'),
  AchDef('heaven_earth_home', 'Heaven and Earth Are My Home', 'Unlock every Cultivation Ground', 'collection', '+33% Qi, Tempering', _perm,
      {'qi': .33, 'temper': .33}, 33, 'kit/map/node_ground_meditate'),
  AchDef('in_harmony', 'In Harmony', 'Meditate 1 h at a site of your element', 'collection', '+13% Qi', _perm, {'qi': .13}, 13, 'hub/act_cultivate'),
  // Social & Misc
  AchDef('sect_disciple', 'Sect Disciple', 'Join a Sect', 'social', '+1% Sect Merit', _perm, {'sectMerit': .01}, 1, 'hub/quests'),
  AchDef('pillar_sect', 'Pillar of the Sect', 'Contribute 10,000 Sect Merit', 'social', '+3% Sect Merit', _perm, {'sectMerit': .03}, 3, 'hub/quests'),
  AchDef('faithful', 'Faithful', '30 login days', 'social', 'Jade ×200', _once, {}, 10, 'hub/cur_jade', grant: [QReward('jade', 200)]),
  AchDef('patient_cultivator', 'Patient Cultivator', 'Collect 8 h of offline gains at once', 'social', '+1% offline', _perm, {'offline': .01}, 1,
      'hub/act_auto'),
];

List<AchDef> _skillAch(String id, String name, String skillName, String unit, String key, String icon) => [
      for (final (i, lv) in const [25, 50, 75, 99].indexed)
        AchDef('${id}_${i + 1}', '$name ${const ['I', 'II', 'III', 'IV'][i]}', '$skillName $lv', 'skills', '+${i + 2}$unit', _perm,
            {key: (i + 2) / 100}, (i + 2).toDouble(), icon),
    ];

AchDef achById(String id) => achievements.firstWhere((a) => a.id == id);

/// The bonus keys the sim applies today, each through `honourBonus(key)` in its system. Keys not listed
/// are recorded and shown but not read yet ('sectMerit' waits for the Sect, which is not in v1.0).
const honourAppliedKeys = {
  'qi', 'temper', 'hp', 'def', 'atk', 'all', 'maxQi', 'critDmg', // sim.dart, sim/honours.dart
  'mineSpeed', 'woodSpeed', 'fishSpeed', // sim/gathering.dart
  'growSpeed', // sim/fields.dart
  'pillSuccess', 'pillEffect', // sim/alchemy.dart (+ restoration pills in sim/gear.dart)
  'forgeQuality', // sim/forge.dart
  'salvage', 'comprehension', // sim/gear.dart
  'entryCap', // sim/dungeon.dart
  'petStats', // sim/pets.dart
  'offline', // sim/combat.dart
  'mealTime', 'mealEffect', // sim/cooking.dart
  'btChance', // sim/breakthrough.dart (a line of the F03 chance breakdown)
  'injuryRecovery', // sim/honours.dart injuryLength (every new injury)
  'exerciseStat', // sim/body.dart masteryBonus
  'bathTime', // sim/body.dart useBath
  'regen', // sim/honours.dart baseRegenNow (sim.dart, sim/zones.dart, sim/tower.dart, sim/routines.dart)
  'bossDmg', 'elemDmg', 'resWood', // sim/combat.dart
  'dodge', // sim.dart (A3 cap 60%)
  'resLightning', // sim/tribulation.dart (cap 90%)
  'dropRarity', // sim/combat.dart _dropGear
  'enhance', // sim/gear.dart enhanceQuote
  'workerSlot', // sim/workers.dart
};

// ------------------------------------------------------------------ titles (11-Quests §5)
class TitleDef {
  final String id, name; // name: English, the save keeps it (s.titles, q.title); show [label]
  final Map<String, double> fx;
  final String bonusEn; // "+1% Qi · +1% HP" (F31)
  /// Earned at a realm (index), or by a rule in sim/honours.dart (`titleEarned`).
  final int? realm;
  const TitleDef(this.id, this.name, this.fx, this.bonusEn, {this.realm});
  String get label => titleText(name);
  String get bonus => bonusEn.isEmpty ? '' : ContentText.t('titleBonus.$id', bonusEn);
}

const titles = <TitleDef>[
  TitleDef('outer_disciple', 'Outer Disciple', {}, '', realm: 0),
  TitleDef('inner_disciple', 'Inner Disciple', {'qi': .01}, '+1% Qi', realm: 3),
  TitleDef('core_disciple', 'Core Disciple', {'qi': .01, 'hp': .01}, '+1% Qi · +1% HP', realm: 4),
  TitleDef('elder', 'Elder', {'qi': .02}, '+2% Qi', realm: 5),
  TitleDef('grand_elder', 'Grand Elder', {'qi': .02, 'hp': .02}, '+2% Qi · +2% HP', realm: 6),
  TitleDef('sect_master', 'Sect Master', {'qi': .03}, '+3% Qi', realm: 7),
  TitleDef('thunder_tempered', 'Thunder-Tempered', {'resLightning': .03}, '+3% lightning resist'),
  TitleDef('diamond_body', 'Diamond Body', {'def': .03}, '+3% DEF'),
  TitleDef('thousand_life', 'Thousand-Life Wanderer', {'temper': .03}, '+3% Tempering'),
  TitleDef('tower_lord', 'Tower Lord', {'all': .02}, '+2% all stats (season)'),
  TitleDef('master_alchemist', 'Master Alchemist', {'pillSuccess': .03}, '+3% pill success'),
  TitleDef('immortal', 'Immortal', {'all': .03}, '+3% all stats'),
];

TitleDef? titleByName(String name) => titles.where((t) => t.name == name || t.id == name).firstOrNull;

// ------------------------------------------------------------------ mail (board F68, 14-UI-Tutorial §2.5)
/// System letters expire after 30 days unless they say otherwise (F68: the Weekly Chest letter "29d").
const mailExpiryDays = 30;
/// Claimed letters are kept for this long in the list, then dropped.
const mailKeepClaimedDays = 30;

class MailTemplate {
  final String id, titleEn, fromEn, senderEn, bodyEn, seal, sign;
  /// Sender icon: a brush glyph on a disc, or an image under assets/m1/ui/.
  final String? glyph, icon;
  final int c1, c2; // disc gradient
  const MailTemplate(this.id, this.titleEn, this.fromEn, this.senderEn, this.bodyEn, this.seal, this.sign,
      {this.glyph, this.icon, this.c1 = 0xFFC9A96A, this.c2 = 0xFF5A3A1E});
  String get title => ContentText.t('mail.$id.title', titleEn);
  String get from => ContentText.t('mail.$id.from', fromEn);
  String get sender => ContentText.t('mail.$id.sender', senderEn);
  String get body => ContentText.t('mail.$id.body', bodyEn);
}

const mailTemplates = <String, MailTemplate>{
  'welcome': MailTemplate('welcome', 'Welcome, young cultivator', 'the Sect Elder', 'Sect Elder',
      'Young one, the mountain gate stands open to you. Breathe deeply, mind your meridians and do not rush the Heavens. '
          'Take these few gifts for the road ahead.',
      '欢迎', '外门长老 敬上', icon: 'kit/rewards/quest_story'),
  'weekly_chest': MailTemplate('weekly_chest', 'Weekly Chest', 'the Quest Hall', 'Quests',
      'Your merit from last week was recorded after the reset. The rewards you had not opened are kept for you here.',
      '周赏', '任务堂 敬上', icon: 'kit/rewards/chest_jade', c1: 0xFF3FC79A, c2: 0xFF0E4A3A),
  'daily_left': MailTemplate('daily_left', 'Daily quest rewards', 'the Quest Hall', 'Quests',
      'You finished these quests before the reset but did not claim them. The Quest Hall keeps them for you here.',
      '日赏', '任务堂 敬上', icon: 'kit/rewards/quest_daily', c1: 0xFF3FC79A, c2: 0xFF0E4A3A),
  'event_gift': MailTemplate('event_gift', 'Event gift', 'the Festival Steward', 'Event',
      'The lanterns are lit along the stairs to the sect. Take this gift and join the celebration while it lasts.',
      '节礼', '节庆执事 敬上', icon: 'screens/cur_lantern', c1: 0xFFFFB84A, c2: 0xFFB04A10),
  'compensation': MailTemplate('compensation', 'Compensation', 'the Heavenly Court Clerk', 'Heavenly Court Clerk',
      'Young cultivator, the Elders have set right a disturbance in the land and send this small token so your cultivation loses nothing.',
      '赔礼', '天庭书记 敬上', glyph: '官', c1: 0xFFF04A30, c2: 0xFF9E1208),
};

/// The welcome letter's gifts (assumption, no doc amounts): one daily quest's Spirit Stones at MO
/// (S = 500) and a Qi Gathering Pill.
const welcomeMailGifts = [QReward('stones', 500), QReward('qi_gathering_pill', 1)];

// ------------------------------------------------------------------ ranks (13-Sect-Events §3, board F56)
/// The F56 board fixture's cultivators (dev builds, `?board=F56`). Real ranks come from the server
/// (app/services/leaderboard.dart, tool/supabase/002_leaderboards.sql).
class RankSample {
  final String nameEn, title, sprite; // title: English (a TitleDef name)
  final int realm, level;
  final double power;
  const RankSample(this.nameEn, this.title, this.realm, this.level, this.power, this.sprite);
  String get name => ContentText.t('rankName.$nameEn', nameEn);
}

/// The F56 sample cultivators (names, titles, realms and power as on the board; power in game units, × Balance.unit).
const rankSamples = <RankSample>[
  RankSample('Xue Qingyan', 'Elder', 5, 4, 48920 * Balance.unit, 'hero_f_golden_core'),
  RankSample('Bai Wuchen', 'Elder', 5, 3, 45310 * Balance.unit, 'hero_m_battle'),
  RankSample('Mo Lanting', 'Elder', 5, 3, 41780 * Balance.unit, 'hero_f_stand'),
  RankSample('Shen Yuhan', 'Elder', 5, 2, 39200 * Balance.unit, 'hero_m_golden_core'),
  RankSample('Gu Feiyang', 'Elder', 5, 2, 37950 * Balance.unit, 'hero_f_battle'),
  RankSample('Ye Lingshuang', 'Elder', 5, 1, 36400 * Balance.unit, 'hero_f_stand'),
  RankSample('Qin Zhaoyu', 'Elder', 5, 1, 35110 * Balance.unit, 'hero_m_battle'),
  RankSample('Han Mingxi', 'Core Disciple', 4, 9, 34870 * Balance.unit, 'hero_f_golden_core'),
];

/// Power-board seasons: 6 weeks; Top 100: title frame + Jade ×200 · Top 1,000: Jade ×50 (13-Sect-Events §3).
const rankSeasonWeeks = 6, rankTop100Jade = 200, rankTop1000Jade = 50;
/// Season 1 of the Power board starts on this Monday (00:00 UTC); later seasons follow every
/// [rankSeasonWeeks]. Set it to the launch week before release (then regenerate the server rules:
/// `dart run tool/gen_leaderboard_rules.dart`, and run 003 in Supabase).
final rankSeasonEpochWeek = weekIndex(DateTime.utc(2026, 11, 23).millisecondsSinceEpoch);
