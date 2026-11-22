// Realms of the Qi track (content/01-Realms, 00-Registry §2, 03-Economy). BASE and REALM_RATE come
// from Balancing.xlsx via balance/balance.g.dart.
part of '../data.dart';

class RealmDef {
  final int index;
  final String id, nameEn, hanzi;
  final double atkMult; // cumulative ATK multiplier on entering the realm (01-Realms overview)
  final double? gateChance; // base success roll to break INTO this realm (null = no roll)
  final String? gatePill; // item id needed to break INTO this realm
  final String? tribulation; // tribulation fought after a successful roll INTO this realm
  /// Raw items the gate needs on top of the pill (00-Registry §2: NS -> SF also needs Soul Lotus x3),
  /// checked with the pill and spent with it on success.
  final Map<String, int> gateItems;
  const RealmDef(this.index, this.id, this.nameEn, this.hanzi, this.atkMult,
      {this.gateChance, this.gatePill, this.tribulation, this.gateItems = const {}});
  String get name => realmNames[index];

  /// BASE[R]: Qi work of level 1 (Balancing.xlsx Inputs).
  double get base => Balance.realmBase[index];

  /// REALM_RATE[R].
  double get rate => Balance.realmRate[index];
}

/// The v1.0 ladder: MO -> QC -> QS -> FE -> GC -> NS -> SF -> VB (01-Realms; tutorial gates MO->QC, QC->QS
/// have no pill and no roll; tribulations from GC on).
/// Realm display names, index 0 = MO (Balance.realmNames read through ContentText).
const realmNames = TrList('realm', Balance.realmNames);

const realms = <RealmDef>[
  RealmDef(0, 'MO', 'Meridian Opening', '开脉', 1.0),
  RealmDef(1, 'QC', 'Qi Condensation', '凝气', 1.35),
  RealmDef(2, 'QS', 'Qi Sea', '气海', 1.85),
  RealmDef(3, 'FE', 'Foundation Establishment', '筑基', 2.5, gateChance: 0.80, gatePill: 'foundation_pill'),
  RealmDef(4, 'GC', 'Golden Core', '金丹', 6.25, gateChance: 0.65, gatePill: 'golden_core_pill', tribulation: 'trib1'),
  RealmDef(5, 'NS', 'Nascent Soul', '元婴', 15.6, gateChance: 0.55, gatePill: 'nascent_pill', tribulation: 'trib2'),
  RealmDef(6, 'SF', 'Soul Formation', '化神', 39, gateChance: 0.50, gatePill: 'soul_nurturing_pill', tribulation: 'trib3',
      gateItems: {'soul_lotus': 3}),
  RealmDef(7, 'VB', 'Void Breaking', '破虚', 98, gateChance: 0.45, gatePill: 'void_pill', tribulation: 'trib4'),
];

/// The next realm past the v1.0 ceiling: shown (sealed) on the VB 9 gate, never entered in v1.0. Its gate
/// pill (Mahayana Pill, Alchemy 70) and Tribulation V ship with Mahayana (M3), so the sealed gate names none.
const realmBeyond = RealmDef(8, 'MA', 'Mahayana', '大乘', 244, gateChance: 0.40);

/// The v1.0 content ceiling is Void Breaking 9 (07-Roadmap M2: "then VB levels and rebirth loops until
/// Mahayana ships about a month after launch"): the VB -> MA gate is blocked with this line.
const realmCeiling = 7;
const beyondCeilingText = 'Mahayana opens in a coming update';

// ---- Meridian Opening ramp (2026-10-25). Qi amounts are in game units, x Balance.unit (100) from Qi
// Condensation on. Meridian Opening ramps up to that scale instead of starting there: its unit at level L is
// u(MO, L) = Balance.unit x 20^((L - 9) / 8), i.e. 5 at MO 1 (a first tap of +3) rising x1.45 per level to
// 100 at MO 9 (+129). Rate, work, cost, cap and the starting Max all use the level's unit, and every Qi level
// change rescales the stored pool by u(new) / u(old) (sim/breakthrough.dart), so each level takes exactly as
// long as before and the vessel visibly widens at each breakthrough. Tempering, HP and combat are not ramped.
const moRampSpan = 20.0;

/// The ramp factor of [r] / [level] on top of Balance.unit: 1/20 at MO 1 ... 1 at MO 9 and in every later realm.
double qiRamp(int r, int level) => r > 0 ? 1.0 : math.pow(moRampSpan, (level.clamp(1, 9) - 9) / 8).toDouble();

/// u(R, L): game units of Qi per workbook unit at [r] / [level] (5 at MO 1, 100 from MO 9 on).
double qiUnit(int r, int level) => Balance.unit * qiRamp(r, level);

double _qiWork(int r, int level) {
  final b = realms[r].base;
  if (level >= 9) return 3 * b * math.pow(Balance.costGrowth, 7);
  return b * math.pow(Balance.costGrowth, level - 1);
}

double _qiCap(int r, int level) => level >= 9 ? Balance.peakCapMult * _qiCap(r, 8) : Balance.capFactor * _qiWork(r, level);

double qiWork(int r, int level) => _qiWork(r, level) * qiRamp(r, level);

/// The cost scale cap(R,L) (Vessel v2: no longer a ceiling on Max Qi), in the level's units.
double qiCap(int r, int level) => _qiCap(r, level) * qiRamp(r, level);

/// Max Qi on entering a realm: cap(R,1) / 1.15 (03-Economy consolidation), in level 1's units.
double qiStartMax(int r) => _qiCap(r, 1) / Balance.costGrowth * qiRamp(r, 1);

double qiRate(int r, int level) => realms[r].rate * math.pow(Balance.rateGrowth, level - 1) * qiRamp(r, level);

String stageName(int level) => level <= 3 ? 'Early' : level <= 6 ? 'Middle' : level <= 8 ? 'Late' : 'Peak';
