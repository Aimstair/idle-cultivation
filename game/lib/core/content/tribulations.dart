// Heavenly Tribulations (content/01-Realms "Heavenly Tribulations", boards F21/F22). M1 ships
// Tribulation I (FE -> GC); II-IV are M2.
part of '../data.dart';

class TribulationDef {
  final String id, numeral, name;
  final int intoRealm; // realm index entered when it is cleared
  final int strikes;
  final double lastStrikeMult; // the last strike's damage multiplier (II: x2)
  /// Raw power of one strike before resist and DEF mitigation (damage = power x (1 - resist) x
  /// power / (power + DEF), the A2 mitigation). Tuned, see [recHp].
  final double strikePower;
  /// "Heaven asks": a cultivator with this Max HP, [recDef] and [recResist] who enters at full HP
  /// takes about 80% of it in all. Tribulation I mainly checks HP: Iron Bone ~5, between the
  /// typical (Iron Bone 6) and fastest (Iron Bone 4) body at GC reach (tools/balancing/tune.py).
  final double recHp, recResist;
  /// Body the tuning assumes (stage, layer): its sim DEF is the recommended DEF.
  final int intendedStage, intendedLayer;
  final int essence, jade; // first-clear rewards: Thunder Essence xN, Jade
  final String? title;
  const TribulationDef({required this.id, required this.numeral, required this.name, required this.intoRealm,
      required this.strikes, this.lastStrikeMult = 1, required this.strikePower, required this.recHp,
      required this.recResist, required this.intendedStage, required this.intendedLayer, required this.essence,
      required this.jade, this.title});
}

const tribulations = <String, TribulationDef>{
  'trib1': TribulationDef(id: 'trib1', numeral: 'I', name: 'Three-Strike Lightning', intoRealm: 4, strikes: 3,
      strikePower: 3400, recHp: 12000, recResist: 0.05, intendedStage: 1, intendedLayer: 5,
      essence: 3, jade: 50, title: 'Thunder-Touched'),
};

/// Each completed body stage: -5% lightning damage (01-Realms, 02-Body).
const tribStageResist = 0.05;
/// Lightning Ward Pill: -20% lightning damage in the next tribulation (07-Alchemy).
const lightningWardPill = 'lightning_ward_pill', lightningWardResist = 0.20;
const tribResistCap = 0.90;
/// Strike damage varies +-10% around its expected value.
const tribStrikeVariance = 0.10;
/// Retry after a loss: 10 minutes (or once a day at once via a rewarded ad).
const tribRetrySeconds = 600.0;
/// F22 pacing: a short intro, then one strike every 2.5 s.
const tribIntroSeconds = 1.5, tribStrikeSeconds = 2.5;
/// Healing Pill: restores 30% of Max HP (07-Alchemy). Auto-used below the combat-settings threshold
/// (F11, default 40%), which is "one setting used everywhere, tribulations included" (14-UI-Tutorial).
const healingPill = 'healing_pill', healingPillRestore = 0.30, healPillAutoDefault = 0.40;
const thunderEssence = 'thunder_essence';
