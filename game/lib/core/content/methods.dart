// Cultivation methods (content/06-Techniques "Cultivation Methods"): the equipped method's Qi bonus
// is part of EXT, and its element sets the Meditation Site affinity (+10%, 15-Cultivation-Grounds).
part of '../data.dart';

class CultivationMethodDef {
  final String id, name, icon;
  final int tier;
  final Elem element;
  final double qiBonus; // +x Qi rate
  final String bias; // stat bias, as written in 06-Techniques
  final String source;
  const CultivationMethodDef(this.id, this.name, this.icon, this.tier, this.element, this.qiBonus, this.bias, this.source);
}

/// Basic Breathing (start) + the 5 methods tagged M1.
const cultivationMethods = <String, CultivationMethodDef>{
  'basic_breathing': CultivationMethodDef('basic_breathing', 'Basic Breathing Method', 'method_basic_breathing', 1, Elem.none, 0, '—', 'Start'),
  'verdant_spring': CultivationMethodDef('verdant_spring', 'Verdant Spring Art', 'method_verdant_spring', 1, Elem.wood, 0.10, '+5% HP', 'Bamboo Viper King (Map 1)'),
  'azure_cloud': CultivationMethodDef('azure_cloud', 'Azure Cloud Sutra', 'method_azure_cloud', 2, Elem.water, 0.20, '+5% SPD', 'Lake Serpent (Map 3)'),
  'golden_bell': CultivationMethodDef('golden_bell', 'Golden Bell Scripture', 'method_golden_bell', 2, Elem.metal, 0.25, '+15% DEF', 'Fallen Elder (Map 5)'),
  'nine_suns': CultivationMethodDef('nine_suns', 'Nine Suns Scripture', 'method_nine_suns', 2, Elem.fire, 0.35, '+10% ATK', 'Flame Ape (Map 4) / D1'),
  'thunder_sovereign': CultivationMethodDef('thunder_sovereign', 'Thunder Sovereign Canon', 'method_thunder_sovereign', 3, Elem.metal, 0.45, '+4% Crit', 'Thunder Hawk (Map 6) / D2'),
};
