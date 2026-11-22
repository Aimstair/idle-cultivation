// Cultivation methods (content/06-Techniques "Cultivation Methods"): the equipped method's Qi bonus
// is part of EXT, and its element sets the Meditation Site affinity (+10%, 15-Cultivation-Grounds).
part of '../data.dart';

class CultivationMethodDef {
  final String id, nameEn, icon;
  final int tier;
  final Elem element;
  final double qiBonus; // +x Qi rate
  final String biasEn; // stat bias, as written in 06-Techniques
  final String sourceEn;
  const CultivationMethodDef(this.id, this.nameEn, this.icon, this.tier, this.element, this.qiBonus, this.biasEn, this.sourceEn);
  String get name => ContentText.t('method.$id.name', nameEn);
  String get bias => ContentText.t('method.$id.bias', biasEn);
  String get source => ContentText.t('method.$id.source', sourceEn);
}

/// Basic Breathing (start) + the 5 methods tagged M1 + the 5 tagged M2 (v1.0; their boss sources are maps 10-15).
const cultivationMethods = <String, CultivationMethodDef>{
  'basic_breathing': CultivationMethodDef('basic_breathing', 'Basic Breathing Method', 'method_basic_breathing', 1, Elem.none, 0, '—', 'Start'),
  'verdant_spring': CultivationMethodDef('verdant_spring', 'Verdant Spring Art', 'method_verdant_spring', 1, Elem.wood, 0.10, '+5% HP', 'Bamboo Viper King (Map 1)'),
  'azure_cloud': CultivationMethodDef('azure_cloud', 'Azure Cloud Sutra', 'method_azure_cloud', 2, Elem.water, 0.20, '+5% SPD', 'Lake Serpent (Map 3)'),
  'golden_bell': CultivationMethodDef('golden_bell', 'Golden Bell Scripture', 'method_golden_bell', 2, Elem.metal, 0.25, '+15% DEF', 'Fallen Elder (Map 5)'),
  'nine_suns': CultivationMethodDef('nine_suns', 'Nine Suns Scripture', 'method_nine_suns', 2, Elem.fire, 0.35, '+10% ATK', 'Flame Ape (Map 4) / D1'),
  'thunder_sovereign': CultivationMethodDef('thunder_sovereign', 'Thunder Sovereign Canon', 'method_thunder_sovereign', 3, Elem.metal, 0.45, '+4% Crit', 'Thunder Hawk (Map 6) / D2'),
  'yellow_springs_yin': CultivationMethodDef('yellow_springs_yin', 'Yellow Springs Yin Art', 'method_yellow_springs_yin', 4, Elem.earth, 0.60, '+15% HP', 'Corpse King (Map 10)'),
  'endless_sea': CultivationMethodDef('endless_sea', 'Endless Sea Sutra', 'method_endless_sea', 4, Elem.water, 0.60, '+20% Max Qi', 'Kraken Matriarch (Map 11) / D3'),
  'golden_roc_wing': CultivationMethodDef('golden_roc_wing', 'Golden Roc Wing Art', 'method_golden_roc_wing', 5, Elem.metal, 0.80, '+10% SPD', 'Golden Roc (Map 12)'),
  'ten_thousand_beast': CultivationMethodDef('ten_thousand_beast', 'Ten-Thousand Beast Scripture', 'method_ten_thousand_beast', 5, Elem.wood, 0.80, '+20% pet stats', 'Ancient Ape Sovereign (Map 14)'),
  'void_heart': CultivationMethodDef('void_heart', 'Void Heart Sutra', 'method_void_heart', 6, Elem.earth, 1.10, '+4% Dodge', 'Void Golem (Map 15) / D5'),
};

/// The second cultivation-method slot opens at VB 1 (06-Techniques "Slots") and gives 50% of its method's
/// effect (Qi bonus and stat bias); its element doesn't change the attack element or the school.
const methodSlot2Realm = 7, method2Share = 0.5;
