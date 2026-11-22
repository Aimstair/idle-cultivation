// Gear affixes and accessory stat pools (content/05-Equipment "Affixes" and "Accessories",
// 02-Systems §4). Values are fractions (0.04 = +4%); × stats are multipliers (1.12 = ×1.12).
part of '../data.dart';

/// A gear affix: value range at T1 and T3 (T2 takes the midpoint, "interpolate the tiers in between").
class AffixDef {
  final String id, labelEn;
  final List<double> t1, t3;
  final double cap; // total cap across all sources (0 = none)
  final bool robeOnly;
  const AffixDef(this.id, this.labelEn, this.t1, this.t3, {this.cap = 0, this.robeOnly = false});
  String get label => ContentText.t('affix.$id', labelEn);
  List<double> range(int tier) {
    if (tier <= 1) return t1;
    if (tier >= 3) return t3;
    return [(t1[0] + t3[0]) / 2, (t1[1] + t3[1]) / 2];
  }
}

/// Gear affix pool (Sword, Robe, Bracers, Boots). Qi rate never rolls on gear (Talisman only);
/// Lightning Resist is D7/Tribulation-set only (M3).
const gearAffixes = <AffixDef>[
  AffixDef('atkPct', '+ATK', [0.02, 0.04], [0.04, 0.07]),
  AffixDef('hpPct', '+HP', [0.02, 0.04], [0.04, 0.07]),
  AffixDef('defPct', '+DEF', [0.02, 0.04], [0.04, 0.07]),
  AffixDef('spd', '+SPD', [1, 3], [4, 8]),
  AffixDef('critPct', '+Crit', [0.01, 0.02], [0.02, 0.03], cap: 0.75),
  AffixDef('critDmgPct', '+Crit Dmg', [0.05, 0.10], [0.10, 0.16]),
  AffixDef('dodgePct', '+Dodge', [0.01, 0.02], [0.02, 0.03], cap: 0.40),
  AffixDef('elemPct', '+Element Dmg', [0.03, 0.06], [0.06, 0.10]),
  AffixDef('piercePct', 'Armor Pierce', [0.02, 0.04], [0.04, 0.07], cap: 0.60),
  AffixDef('temperPct', '+Tempering Rate', [0.02, 0.04], [0.04, 0.06], robeOnly: true),
];

AffixDef affixById(String id) => gearAffixes.firstWhere((a) => a.id == id.split('.').first);

/// Affix roll band within its range by rarity: full range up to Earth, Heaven top 50%, Immortal top 25%.
const affixRollFloor = [0.0, 0.0, 0.0, 0.5, 0.75];

/// Accessory stat kinds: × stats, % stats and small % stats (each with its own rarity ranges).
enum StatKind { mult, pct, small }

const accessoryRanges = {
  StatKind.mult: [[1.03, 1.10], [1.08, 1.20], [1.15, 1.35], [1.30, 1.60], [1.50, 2.00]],
  StatKind.pct: [[0.02, 0.05], [0.04, 0.08], [0.07, 0.12], [0.10, 0.18], [0.15, 0.25]],
  StatKind.small: [[0.005, 0.01], [0.01, 0.02], [0.02, 0.03], [0.03, 0.04], [0.04, 0.06]],
};
/// Tier shift: × stats +0.03 per tier above T1; % stats +5% of the value per tier above T1.
const accMultTierShift = 0.03, accPctTierShift = 0.05;

class AccStat {
  final String id, labelEn;
  final StatKind kind;
  const AccStat(this.id, this.labelEn, this.kind);
  String get label => ContentText.t('accStat.$id', labelEn);
}

const accessoryPools = <ItemKind, List<AccStat>>{
  ItemKind.talisman: [
    AccStat('qiMult', 'Qi rate', StatKind.mult), AccStat('maxQiPct', 'Max Qi', StatKind.pct),
    AccStat('btChance', 'Breakthrough chance', StatKind.small), AccStat('critPct', 'Crit', StatKind.small),
    AccStat('artCostPct', 'Combat art Qi cost', StatKind.pct), AccStat('injuryPct', 'Injury duration', StatKind.pct),
  ],
  ItemKind.ring: [
    AccStat('temperMult', 'Tempering rate', StatKind.mult), AccStat('hpPct', 'Max HP', StatKind.pct),
    AccStat('defPct', 'DEF', StatKind.pct), AccStat('dodgePct', 'Dodge', StatKind.small),
    AccStat('healPct', 'Healing received', StatKind.pct), AccStat('injuryPct', 'Injury duration', StatKind.pct),
  ],
  ItemKind.pendant: [
    AccStat('stonesMult', 'Spirit Stones', StatKind.mult), AccStat('dmgMult', 'Damage', StatKind.mult),
    AccStat('dropRarity', 'Drop rarity', StatKind.small), AccStat('lifeMult', 'Life-skill speed', StatKind.mult),
    AccStat('critDmgPct', 'Crit Damage', StatKind.pct), AccStat('injuryPct', 'Injury duration', StatKind.pct),
  ],
};

/// Stats that lower something (shown with a minus sign).
const reducingStats = {'artCostPct', 'injuryPct'};

/// Display label for any stat key (main stats, affixes, accessory stats).
String statLabel(String key) {
  if (key.startsWith('elemPct.')) return ct('stat.elemDmg', '+{elem} Dmg', {'elem': elemNames[Elem.values.byName(key.split('.')[1])]});
  final main = mainStatLabels[key];
  if (main != null) return main;
  for (final a in gearAffixes) {
    if (a.id == key) return a.label;
  }
  for (final pool in accessoryPools.values) {
    for (final s in pool) {
      if (s.id == key) return '${s.kind == StatKind.mult ? '×' : reducingStats.contains(key) ? '−' : '+'} ${s.label}';
    }
  }
  return key;
}

/// Main-stat labels (statLabel).
const mainStatLabels = TrMap('mainStat', {
  'dmg': '× Damage', 'hp': '+HP', 'def': '+DEF', 'atk': '+ATK', 'spd': '+SPD', 'crit': '+Crit', 'dodge': '+Dodge', 'critDmg': '+Crit Dmg',
});

/// Whether a stat is a × multiplier (shown as ×1.12) rather than flat or %.
bool isMultStat(String key) => key == 'dmg' || key.endsWith('Mult');
bool isFlatStat(String key) => const {'hp', 'def', 'atk', 'spd'}.contains(key);

/// Formatted value: ×1.12, +186K, +62.0K, +9%, +2.4%. HP, DEF and ATK are amounts in game units
/// (× Balance.unit), so they use the board's compact form; SPD stays a plain number.
String fmtStat(String key, double v) {
  if (isMultStat(key)) return '×${v.toStringAsFixed(2)}';
  if (isFlatStat(key)) return '+${key == 'spd' ? v.round() : fmtAmount(v)}';
  final p = v * 100;
  final s = (p - p.roundToDouble()).abs() < 0.05 ? p.round().toString() : p.toStringAsFixed(1);
  return '${reducingStats.contains(key) ? '−' : '+'}$s%';
}

/// The board's number style in core (same as the app's fmtNum): 9,500 -> "9500", 48,200 -> "48.2K",
/// then M, B, T and Qa with three significant figures.
String fmtAmount(double v) {
  if (v.isNaN || v.isInfinite) return '0';
  final a = v.abs();
  String sig(double x, String u) => '${x >= 100 ? x.toStringAsFixed(0) : x >= 10 ? x.toStringAsFixed(1) : x.toStringAsFixed(2)}$u';
  if (a >= 1e15) return sig(v / 1e15, 'Qa');
  if (a >= 1e12) return sig(v / 1e12, 'T');
  if (a >= 1e9) return sig(v / 1e9, 'B');
  if (a >= 1e6) return sig(v / 1e6, 'M');
  if (a >= 1e4) return sig(v / 1e3, 'K');
  if (a >= 100) return v.toStringAsFixed(0);
  return v.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
}
