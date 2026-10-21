// Vessel Model v2, injuries and tap constants (02-Systems §0-1b, design/screens/VESSEL-V2.md).
part of '../data.dart';

// Vessel Model v2 (design/screens/VESSEL-V2.md): Max has no cap; qiCap/hpCap are only the cost scale.
const levelSpend = 0.8; // levels 1->8 cost 80% of the cost scale
const growthEfficiency = 0.25; // at a full pool, 4 points of rate -> +1 max
const baseRegen = 0.10; // other activities refill at 10% of the rate
const injuryStackSeconds = 300.0;
const insightBonus = 0.05;
/// Tap to cultivate (Vessel v2): one tap = one second of the current rate, at most one tap per 0.1 s.
const tapSeconds = 1.0, tapMinInterval = 0.1;
