// Realms of the Qi track (content/01-Realms, 03-Economy).
part of '../data.dart';

class RealmDef {
  final String id, name, hanzi;
  final double base; // BASE[R]: Qi work of level 1
  final double rate; // REALM_RATE[R]
  final double atkMult; // cumulative ATK multiplier on entering the realm
  final double? gateChance; // success roll to break INTO this realm (null = no roll)
  final String? gatePill; // item id needed to break INTO this realm
  const RealmDef(this.id, this.name, this.hanzi, this.base, this.rate, this.atkMult, {this.gateChance, this.gatePill});
}

const realms = <RealmDef>[
  RealmDef('MO', 'Meridian Opening', '开脉', 15, 0.6, 1.0),
  RealmDef('QC', 'Qi Condensation', '凝气', 50, 1, 1.35),
  RealmDef('QS', 'Qi Sea', '气海', 250, 2, 1.85),
  RealmDef('FE', 'Foundation Establishment', '筑基', 12000, 5, 2.5, gateChance: 0.80, gatePill: 'foundation_pill'),
  RealmDef('GC', 'Golden Core', '金丹', 400000, 25, 6.25, gateChance: 0.65, gatePill: 'golden_core_pill'),
];

/// Highest realm index playable in M0 (FE). Breaking into GC needs the M1 tribulation.
const m0MaxRealm = 3;

double qiWork(int r, int level) {
  final b = realms[r].base;
  if (level >= 9) return 3 * b * math.pow(1.15, 7);
  return b * math.pow(1.15, level - 1);
}

double qiCap(int r, int level) {
  if (level >= 9) return 1.6 * qiCap(r, 8);
  return 0.76 * qiWork(r, level);
}

double qiStartMax(int r) => qiCap(r, 1) / 1.15;

double qiRate(int r, int level) => realms[r].rate * math.pow(1.10, level - 1);

String stageName(int level) => level <= 3 ? 'Early' : level <= 6 ? 'Middle' : level <= 8 ? 'Late' : 'Peak';
