// Heavenly Tribulations (content/01-Realms "Heavenly Tribulations", boards F21/F22). M1 ships
// Tribulation I (FE -> GC); II-IV are M2.
part of '../data.dart';

class TribulationDef {
  final String id, numeral, name;
  final int intoRealm; // realm index entered when it is cleared
  final int strikes;
  final double lastStrikeMult; // the last strike's damage multiplier (II: x2)
  /// "Heaven asks" (F21): the Max HP at which a cultivator with [recDef] and [recResist] who enters at
  /// full HP with Healing Pills has a Fair shot (~50%). The typical player at GC entry has a little more
  /// (F21: "needed 36.0K, yours 40.4K"), so from full HP they are Good (~85%) and from the HP they
  /// usually have after the roll (~80%) only Fair (~60%), as board F21 shows; postponing to Train
  /// (full HP, then Max HP growth) makes it Good, then Certain.
  final double recHp, recResist;
  /// Expected damage of one strike on that cultivator, as a share of [recHp] (the last strike ×
  /// [lastStrikeMult] on top). Three strikes of 43.5% need one Healing Pill (auto below 40% HP,
  /// +30%) to survive at [recHp]: pills help, but at most two can fire between three strikes.
  final double strikeShare;
  /// Body the tuning assumes (stage, layer) and the robe DEF it wears: their DEF is the recommended DEF.
  final int intendedStage, intendedLayer;
  final double recGearDef;
  final int essence, jade; // first-clear rewards: Thunder Essence xN, Jade
  final String? title;
  const TribulationDef({required this.id, required this.numeral, required this.name, required this.intoRealm,
      required this.strikes, this.lastStrikeMult = 1, required this.recHp, required this.recResist, required this.strikeShare,
      required this.intendedStage, required this.intendedLayer, this.recGearDef = 0, required this.essence,
      required this.jade, this.title});

  /// The recommended DEF: the intended body's DEF (×1.06 per layer, ×stage multipliers) plus its robe.
  double get recDef {
    var x = baseDef * math.pow(1.06, intendedLayer - 1);
    for (var i = 0; i < intendedStage; i++) {
      x *= bodyStages[i].defMult;
    }
    return x + recGearDef;
  }

  /// Raw power of one strike before resist and DEF (damage = power × (1 − resist) × power / (power + DEF),
  /// the A2 mitigation), solved so the intended cultivator takes [strikeShare] × [recHp] per strike.
  double get strikePower {
    final dmg = strikeShare * recHp, k = 1 - recResist, d = recDef;
    return (dmg + math.sqrt(dmg * dmg + 4 * k * dmg * d)) / (2 * k);
  }
}

/// Tribulation I retuned with the full-playthrough bot (2026-10-22, test/playthrough/): the typical
/// player enters it on day ~1.3-2.3 at Iron Bone ~3 (the Iron Bone gate needs Flame Ape Blood from map 4,
/// so Copper Skin completes late in FE), Max HP ~10K (median of 8 seeds: 8.4K-26K), DEF ~30 with a T2
/// robe, Copper Skin's 5% resist. Before: power 3,400 against 12K "Heaven asks" took ~80% of the pool,
/// so 1-3 Healing Pills made it Certain from almost any HP.
const tribulations = <String, TribulationDef>{
  'trib1': TribulationDef(id: 'trib1', numeral: 'I', name: 'Three-Strike Lightning', intoRealm: 4, strikes: 3,
      recHp: 9000 * Balance.unit, recResist: 0.05, strikeShare: 0.435, intendedStage: 1, intendedLayer: 3, recGearDef: 18 * Balance.unit,
      essence: 3, jade: 50, title: 'Thunder-Touched'),
};

/// Each completed body stage: -5% lightning damage (01-Realms, 02-Body).
const tribStageResist = 0.05;
/// Lightning Ward Pill: -20% lightning damage in the next tribulation (07-Alchemy).
const lightningWardPill = 'lightning_ward_pill', lightningWardResist = 0.20;
const tribResistCap = 0.90;
/// Strike damage varies ±30% around its expected value (heaven is fickle; with ±10% the estimate jumped
/// from Low to Certain within a few % of HP, so F21's Fair/Good bands could not exist).
const tribStrikeVariance = 0.30;
/// Retry after a loss: 10 minutes (or once a day at once via a rewarded ad).
const tribRetrySeconds = 600.0;
/// F22 pacing: a short intro, then one strike every 2.5 s.
const tribIntroSeconds = 1.5, tribStrikeSeconds = 2.5;
/// Healing Pill: restores 30% of Max HP (07-Alchemy). Auto-used below the combat-settings threshold
/// (F11, default 40%), which is "one setting used everywhere, tribulations included" (14-UI-Tutorial).
const healingPill = 'healing_pill', healingPillRestore = 0.30, healPillAutoDefault = 0.40;
const thunderEssence = 'thunder_essence';
