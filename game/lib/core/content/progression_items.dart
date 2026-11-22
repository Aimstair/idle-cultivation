// Breakthrough pill rules (content/07-Alchemy "Pill rules", "Pill quality", "Breakthrough &
// Tribulation Pills"; boards F03/F08). The pill items themselves live in content/items.dart.
part of '../data.dart';

/// Breakthrough-chance pills: up to 2 per attempt (the gate pill doesn't count), spent by the roll
/// whether it succeeds or fails (decided 2026-10-21). Dao Heart Pill (+20%, Alchemy 65) came with v1.0.
const chancePillBonus = <String, double>{'clear_mind_pill': 0.05, 'heart_calming_pill': 0.10, 'insight_pill': 0.15, 'dao_heart_pill': 0.20};
const maxChancePills = 2;

/// Gate-pill quality bonus to the roll: Low +0, Mid +5, High +10, Perfect +15. The grade is the
/// pill item's `stats['grade']` (0-3), set by Alchemy; an ungraded pill counts as Low, so the base
/// chance is exactly the doc's ("Gate pill (required): included in base", 01-Realms).
const pillGradeNames = TrList('pillGrade', ['Low', 'Mid', 'High', 'Perfect']);
const pillGradeBonus = [0.0, 0.05, 0.10, 0.15];
