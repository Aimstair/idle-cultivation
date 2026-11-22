// Heavenly Tribulations (content/01-Realms "Heavenly Tribulations", boards F21/F22). M1 shipped
// Tribulation I (FE -> GC); v1.0 (M2) adds II (GC -> NS), III (NS -> SF, Paralysis) and IV (SF -> VB, the
// Heart Demon Trial: a mirror fight, no lightning). V-VI and the Final Judgement are M3.
part of '../data.dart';

class TribulationDef {
  final String id, numeral, nameEn;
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
  final String? title; // English: the save keeps it (s.titles); show it with titleText()
  /// Tribulation III: from strike [paralysisFrom] on (1-based; 0 = none) every strike leaves Paralysis,
  /// x[paralysisHeal] healing (pills and base regen) until the end of the fight.
  final int paralysisFrom;
  final double paralysisHeal;
  /// Tribulation IV, the Heart Demon Trial: no lightning; the cultivator fights a mirror copy of
  /// themselves at [mirrorShare] of their stats (same gear, arts, and the current HP / Qi they enter
  /// with), whose HP shows as [phases] bars (01-Realms "Tribulation list", decided 90%).
  final bool mirror;
  final double mirrorShare;
  final int phases;
  const TribulationDef({required this.id, required this.numeral, required String name, required this.intoRealm,
      this.strikes = 0, this.lastStrikeMult = 1, this.recHp = 0, this.recResist = 0, this.strikeShare = 0,
      this.intendedStage = 0, this.intendedLayer = 1, this.recGearDef = 0, required this.essence,
      required this.jade, this.title, this.paralysisFrom = 0, this.paralysisHeal = 1, this.mirror = false,
      this.mirrorShare = 0.9, this.phases = 1}) : nameEn = name;
  String get name => ContentText.t('trib.$id.name', nameEn);

  bool get lightning => !mirror;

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
  // II-IV (v1.0) tuned with the full-playthrough bot to VB (test/playthrough/): each "Heaven asks" is about
  // the typical player's Max HP at the gate (÷ ~1.12, as F21 shows for I), so from full HP with Healing
  // Pills it is Good and from the HP left after the roll only Fair.
  'trib2': TribulationDef(id: 'trib2', numeral: 'II', name: 'Six-Strike Lightning', intoRealm: 5, strikes: 6, lastStrikeMult: 2,
      recHp: tribRecHp2, recResist: 0.10, strikeShare: tribShare2, intendedStage: 2, intendedLayer: 3, recGearDef: 90 * Balance.unit,
      essence: 6, jade: 80),
  'trib3': TribulationDef(id: 'trib3', numeral: 'III', name: 'Nine-Strike Lightning', intoRealm: 6, strikes: 9,
      recHp: tribRecHp3, recResist: 0.10, strikeShare: tribShare3, intendedStage: 2, intendedLayer: 9, recGearDef: 120 * Balance.unit,
      paralysisFrom: 4, paralysisHeal: 0.8, essence: 10, jade: 100, title: 'Nine-Strike Survivor'),
  'trib4': TribulationDef(id: 'trib4', numeral: 'IV', name: 'Heart Demon Trial', intoRealm: 7, mirror: true, mirrorShare: 0.9, phases: 3,
      essence: 12, jade: 120, title: 'Heart Unshaken'),
};

/// Tuned numbers of Tribulations II and III (see above), in game units.
const tribRecHp2 = 9.0e7, tribShare2 = 0.25;
const tribRecHp3 = 1.8e8, tribShare3 = 0.27;

/// Heart Demon Ward Pill: the Heart Demon Trial's mirror -25% HP (07-Alchemy): its Max HP and the HP it
/// enters with, so its own pills heal less too.
const heartDemonWardPill = 'heart_demon_ward_pill', heartDemonWardHp = 0.25;
/// Tribulation IV as a real test (balance pass 2026-11-23; before, a 90% copy that struck bare-handed and never
/// healed lost to anyone who carried Healing Pills, ~100% for the bot at every attempt). The mirror wears your
/// sword and pendant, carries half your pouch ([heartDemonPouchShare]) and grows fiercer as its bars break:
/// +[heartDemonFuryStep] damage for each bar lost (default 1: x2 at the second bar, x3 at the third). Full HP
/// with the Ward Pill and a stock of Healing Pills is Good (~80-100% on the bot's SF 9 saves), without the Ward
/// Fair (~40-80%), like Tribulations I-III at their intended preparation (01-Realms).
double get heartDemonFuryStep => Tunables.get('heart_demon_fury').toDouble(); // Remote Config, default in content/tunables.dart
/// The share of your Healing / Greater Healing Pills the mirror carries (rounded down): a lesser copy of
/// your pouch, so your pills still count for you, but a stock of them no longer makes the duel a formality.
const heartDemonPouchShare = 0.5;
/// The pills the mirror copies from your pouch, in the order the auto-use takes them (sim/combat.dart).
const heartDemonPills = ['healing_pill', 'greater_healing_pill'];
/// The mirror (not a map monster, so not in [monsters]): the app draws the hero's own sprite, tinted dark.
const heartDemon = MonsterDef('heart_demon', 'Heart Demon', 'hero', 'Boss', Elem.none, rank: 'boss');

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
