// Body track: stages, exercises, baths and bloods (content/02-Body, 07-Alchemy, 03-Economy).
// BODY_BASE comes from Balancing.xlsx via balance/balance.g.dart.
part of '../data.dart';

class BodyStageDef {
  final int index;
  final String id, nameEn, hanzi;
  final double defMult; // applied when the stage is COMPLETED (02-Body)
  final double temperBonus; // Tempering bonus once the stage is completed (Silver Marrow on: +10%)
  /// Materials to break OUT of this stage into the next (layer 9 -> next stage 1). Board F05 (the
  /// board wins): Iron Bone 9 -> Silver Marrow 1 needs Spirit Crystal x20, Thunder Hawk Blood x3 and
  /// a Marrow Pill, i.e. each 02-Body row lists what it takes to ENTER that stage. Copper Skin is
  /// entered for free at QC 1, so its row (Copper Ore x20, Viper Blood x3) has no gate to sit on.
  final Map<String, int> materials;
  /// Other bonuses once the stage is completed (02-Body "On completion"): Jade Flesh +10% Physical ATK,
  /// Golden Body +15% element resist (damage taken from monster hits).
  final double atkBonus, elemResist;
  const BodyStageDef(this.index, this.id, this.nameEn, this.hanzi, this.defMult, this.materials,
      {this.temperBonus = 0, this.atkBonus = 0, this.elemResist = 0});
  String get name => ContentText.t('body.$id.name', nameEn);

  /// BODY_BASE[S]: Tempering work of layer 1.
  double get base => Balance.bodyBase[index];
}

const bodyStages = <BodyStageDef>[
  BodyStageDef(0, 'copper', 'Copper Skin', '铜皮', 1.4, {'iron_ore': 40, 'flame_ape_blood': 3}),
  BodyStageDef(1, 'iron', 'Iron Bone', '铁骨', 1.4, {'spirit_crystal': 20, 'thunder_hawk_blood': 3, 'marrow_pill': 1}),
  BodyStageDef(2, 'silver', 'Silver Marrow', '银髓', 1.4, {'ice_jade': 10, 'qilin_blood': 1, 'wyrm_blood': 2}, temperBonus: 0.10),
  // M2 (v1.0): Jade Flesh and Golden Body. The brush names 玉肌 / 金身 are assumptions (02-Body gives none).
  BodyStageDef(3, 'jade', 'Jade Flesh', '玉肌', 1.4, {'starsilver': 30, 'roc_blood': 3, 'salamander_heart': 2},
      temperBonus: 0.10, atkBonus: 0.10),
  // Golden Body 9 -> Diamond Vajra Body is M3: the gate is blocked with bodyBeyondCeilingText. Its row
  // (Void Stone x40, Leviathan Blood x3, Thunder Essence x10) moves here when Diamond Vajra ships.
  BodyStageDef(4, 'golden', 'Golden Body', '金身', 1.4, {}, temperBonus: 0.10, elemResist: 0.15),
];

/// The stage after the v1.0 ceiling (Golden Body 9), shown sealed.
const bodyStageBeyond = BodyStageDef(5, 'diamond', 'Diamond Vajra Body', '金刚', 1.6, {}, temperBonus: 0.10);
const bodyBeyondCeilingText = 'Diamond Vajra Body opens in a coming update';

// Qi, Tempering and HP amounts are in game units: x Balance.unit (100, the big-numbers rescale of
// 2026-10-25), so a Mortal Body has 100K HP and DEF 2K. Ratios and days are unchanged.
const mortalBodyHp = 100.0 * Balance.unit;
const mortalTemper = Balance.temperBaseRate;
const baseDef = 2.0 * Balance.unit;

double hpWork(int s, int layer) {
  final b = bodyStages[s].base;
  if (layer >= 9) return 3 * b * math.pow(Balance.costGrowth, 7);
  return b * math.pow(Balance.costGrowth, layer - 1);
}

double hpCap(int s, int layer) {
  if (layer >= 9) return Balance.peakCapMult * hpCap(s, 8);
  return Balance.capFactor * hpWork(s, layer);
}

double hpStartMax(int s) => hpCap(s, 1) / Balance.costGrowth;

double temperRate(int s, int layer) =>
    Balance.temperBaseRate * math.pow(Balance.bodyStageRateStep, s) * math.pow(Balance.rateGrowth, layer - 1);

// ---------------------------------------------------------------- exercises (02-Body "Training Exercises")
class ExerciseDef {
  final String id, nameEn, icon;
  final int unlockStage; // body stage index needed (-1 = Mortal Body)
  final double rate; // Tempering rate x
  /// Mastery bonus: def | hp | atk | spd (flat SPD) | lightningRes (tribulation lightning resist)
  final String stat;
  final double perLevel; // bonus per mastery level
  /// A second mastery bonus (Shadow Footwork +0.2% Dodge, Golden Bell Cover +0.5% damage reduction 'dr').
  final String? stat2;
  final double perLevel2;
  const ExerciseDef(this.id, this.nameEn, this.icon, this.unlockStage, this.rate, this.stat, this.perLevel, {this.stat2, this.perLevel2 = 0});
  String get name => ContentText.t('exercise.$id.name', nameEn);

  /// The bonus per mastery level on [s] (0 if the exercise doesn't train it).
  double per(String s) => (stat == s ? perLevel : 0) + (stat2 == s ? perLevel2 : 0);
}

/// The 3 M1 exercises and the 3 M2 ones (02-Body "Training Exercises"). Dragon-Elephant Stance (Diamond
/// Vajra Body) is M3.
const exercises = <String, ExerciseDef>{
  'stone_lifting': ExerciseDef('stone_lifting', 'Stone Lifting', 'ex_stone_lifting', -1, 1.0, 'def', 0.01),
  'waterfall_endurance': ExerciseDef('waterfall_endurance', 'Waterfall Endurance', 'ex_waterfall_endurance', -1, 1.0, 'hp', 0.01),
  'iron_sand_palm': ExerciseDef('iron_sand_palm', 'Iron Sand Palm', 'ex_iron_sand_palm', 0, 1.1, 'atk', 0.01),
  'shadow_footwork': ExerciseDef('shadow_footwork', 'Shadow Footwork', 'ex_shadow_footwork', 1, 1.1, 'spd', 0.5, stat2: 'dodge', perLevel2: 0.002),
  'golden_bell_cover': ExerciseDef('golden_bell_cover', 'Golden Bell Cover', 'ex_golden_bell_cover', 3, 1.2, 'def', 0.005,
      stat2: 'dr', perLevel2: 0.005),
  'lightning_tempering': ExerciseDef('lightning_tempering', 'Lightning Tempering', 'ex_lightning_tempering', 4, 1.3, 'lightningRes', 0.01),
};

/// Golden Bell Cover's damage reduction is capped at 30%, tribulations included (02-Body "Decisions").
const masteryDrCap = 0.30;

const masteryMaxLevel = 99;

/// Mastery XP per second of Training on the exercise (02-Body: 1 XP/s).
const masteryXpPerSecond = 1.0;

/// +50% mastery XP for a Training Ground's focus exercise (15-Cultivation-Grounds).
const groundFocusXpBonus = 0.5;

/// Life-skill curve used by mastery: XP from level L to L+1 (02-Body).
double masteryXpToNext(int level) => 50 * math.pow(1.10, level).toDouble();

// ---------------------------------------------------------------- baths (02-Body "Baths", 07-Alchemy)
class BathDef {
  final String id, nameEn; // id = the item id of the bath
  final int unlockStage; // body stage index reached
  final double temperMult, masteryMult, seconds;
  const BathDef(this.id, this.nameEn, this.unlockStage, this.temperMult, this.masteryMult, this.seconds);
  String get name => ContentText.t('item.$id.name', nameEn); // the bath item's name
}

const baths = <String, BathDef>{
  'medicinal_bath': BathDef('medicinal_bath', 'Medicinal Bath', 0, 3, 1, 30 * 60),
  'purple_cloud_bath': BathDef('purple_cloud_bath', 'Purple Cloud Bath', 2, 3, 2, 45 * 60),
  'snow_lotus_bath': BathDef('snow_lotus_bath', 'Snow Lotus Cold Bath', 3, 4, 1, 60 * 60),
  'blood_ginseng_bath': BathDef('blood_ginseng_bath', 'Blood Ginseng Bath', 4, 4, 2, 60 * 60),
};

// ---------------------------------------------------------------- beast blood bursts (02-Body)
/// Blood tier; burst = Tempering/s x 20 min x (blood tier / stage tier), capped at 60 min.
const bloodTiers = <String, int>{
  'viper_blood': 1, 'flame_ape_blood': 2, 'thunder_hawk_blood': 3, 'qilin_blood': 4, 'wyrm_blood': 4, //
  'roc_blood': 5, 'sovereign_blood': 5, 'leviathan_blood': 6,
};
const bloodBurstMinutes = 20.0, bloodBurstCapMinutes = 60.0;

/// Body stage tier for the blood ratio: Copper Skin T1, Iron Bone T2, Silver Marrow T3, Jade Flesh T4, Golden
/// Body T5 (00-Registry tiers).
int bodyStageTier(int stage) => stage + 1;
