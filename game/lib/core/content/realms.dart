// Realms of the Qi track (content/01-Realms, 00-Registry §2, 03-Economy). BASE and REALM_RATE come
// from Balancing.xlsx via balance/balance.g.dart.
part of '../data.dart';

class RealmDef {
  final int index;
  final String id, name, hanzi;
  final double atkMult; // cumulative ATK multiplier on entering the realm (01-Realms overview)
  final double? gateChance; // base success roll to break INTO this realm (null = no roll)
  final String? gatePill; // item id needed to break INTO this realm
  final String? tribulation; // tribulation fought after a successful roll INTO this realm
  const RealmDef(this.index, this.id, this.name, this.hanzi, this.atkMult, {this.gateChance, this.gatePill, this.tribulation});

  /// BASE[R]: Qi work of level 1 (Balancing.xlsx Inputs).
  double get base => Balance.realmBase[index];

  /// REALM_RATE[R].
  double get rate => Balance.realmRate[index];
}

/// The M1 ladder: MO -> QC -> QS -> FE -> GC (01-Realms; tutorial gates MO->QC, QC->QS have no pill and no roll).
const realms = <RealmDef>[
  RealmDef(0, 'MO', 'Meridian Opening', '开脉', 1.0),
  RealmDef(1, 'QC', 'Qi Condensation', '凝气', 1.35),
  RealmDef(2, 'QS', 'Qi Sea', '气海', 1.85),
  RealmDef(3, 'FE', 'Foundation Establishment', '筑基', 2.5, gateChance: 0.80, gatePill: 'foundation_pill'),
  RealmDef(4, 'GC', 'Golden Core', '金丹', 6.25, gateChance: 0.65, gatePill: 'golden_core_pill', tribulation: 'trib1'),
];

/// The next realm past the M1 ceiling: shown (sealed) on the GC 9 gate, never entered in M1.
const realmBeyond = RealmDef(5, 'NS', 'Nascent Soul', '元婴', 15.6, gateChance: 0.55, gatePill: 'nascent_pill', tribulation: 'trib2');

/// The M1 content ceiling is Golden Core 9 (M1-PLAN §1): the GC -> NS gate is blocked with this line.
const realmCeiling = 4;
const beyondCeilingText = 'The path beyond opens in v1.0';

double qiWork(int r, int level) {
  final b = realms[r].base;
  if (level >= 9) return 3 * b * math.pow(Balance.costGrowth, 7);
  return b * math.pow(Balance.costGrowth, level - 1);
}

/// The cost scale cap(R,L) (Vessel v2: no longer a ceiling on Max Qi).
double qiCap(int r, int level) {
  if (level >= 9) return Balance.peakCapMult * qiCap(r, 8);
  return Balance.capFactor * qiWork(r, level);
}

/// Max Qi on entering a realm: cap(R,1) / 1.15 (03-Economy consolidation).
double qiStartMax(int r) => qiCap(r, 1) / Balance.costGrowth;

double qiRate(int r, int level) => realms[r].rate * math.pow(Balance.rateGrowth, level - 1);

String stageName(int level) => level <= 3 ? 'Early' : level <= 6 ? 'Middle' : level <= 8 ? 'Late' : 'Peak';
