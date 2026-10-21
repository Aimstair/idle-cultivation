// Vessel Model v2, injuries, tap and breakthrough constants (02-Systems §0-1b, content/01-Realms,
// design/screens/VESSEL-V2.md). The workbook-owned ones alias balance.g.dart.
part of '../data.dart';

// Vessel Model v2 (design/screens/VESSEL-V2.md): Max has no cap; qiCap/hpCap are only the cost scale.
const levelSpend = Balance.levelSpend; // levels 1->8 cost 80% of the cost scale
const growthEfficiency = Balance.growthEfficiency; // at a full pool, 4 points of rate -> +1 max
const baseRegen = Balance.baseRegen; // other activities refill at 10% of the rate
const injuryStackSeconds = 300.0;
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
