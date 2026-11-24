// Vessel Model v2, injuries, tap and breakthrough constants (02-Systems §0-1b, content/01-Realms,
// design/screens/VESSEL-V2.md). The workbook-owned ones alias balance.g.dart.
part of '../data.dart';

// Vessel Model v2 (design/screens/VESSEL-V2.md): Max has no cap; qiCap/hpCap are only the cost scale.
const levelSpend = Balance.levelSpend; // levels 1->8 cost 80% of the cost scale
const growthEfficiency = Balance.growthEfficiency; // at a full pool, 4 points of rate -> +1 max
const baseRegen = Balance.baseRegen; // other activities refill at 10% of the rate
/// Refill boost (2026-10-25): every rate-driven refill (Meditate, Train, base regen) runs x4 while the
/// pool is below Max, then 1x at full; growth past full is never boosted. Taps and pills are not boosted.
const refillBoost = Balance.refillBoost;
/// Tolerances on Qi/HP amounts and rates (pool full, cost covered, rate about 0). They scale with
/// Balance.unit, so every comparison behaves as it did before the x100 rescale (2026-10-25).
const poolEps = 1e-6 * Balance.unit, poolEpsFine = 1e-9 * Balance.unit;
const injuryStackSeconds = 300.0;
/// Each injury stack: Qi rate / Tempering x0.8 (compounding) and ATK / DEF -5% (down to 20%).
const injuryRateMult = 0.8, injuryStatCut = 0.05, injuryStatFloor = 0.2;
const insightBonus = 0.05;
/// Tap to cultivate (Vessel v2): one tap = one second of the current rate, at most one tap per 0.1 s.
const tapSeconds = Balance.tapSeconds, tapMinInterval = 0.1;

// Breakthrough roll modifiers (content/01-Realms "Breakthrough chance modifiers").
/// A failed roll spends this share of the gate cost (+1 Insight, gate pill kept, no injury).
const rollFailSpend = 0.5;
/// Each completed body stage: +2% Qi breakthrough chance.
const bodyStageBtBonus = 0.02;
/// Rewarded ad: +10% success chance, one per attempt.
const adBtBonus = 0.10;
const btChanceCap = 1.0;

/// Auto-Breakthrough (05-Monetization): a permanent Jade-shop toggle, 300 Jade.
const autoBreakthroughJade = 300;
