// Player base stats and combat defaults (03-Combat-Maps A2, A8).
part of '../data.dart';

/// Base ATK in game units (10 x Balance.unit, 2026-10-25): DEF, HP and damage share the unit, so
/// mitigation and time-to-kill are unchanged. Speed, crit and dodge are not amounts and stay.
const playerBaseAtk = 10.0 * Balance.unit;
const playerBaseSpd = 100.0;
/// A2 minimum damage: 1 in workbook units = Balance.unit in game units. It still matters in Meridian
/// Opening, where field hits are ~0.75 workbook units, so it scales with the unit to keep pacing identical.
const minDamage = 1.0 * Balance.unit;
/// What a failed body breakthrough leaves (02-Body "HP to 1"), in game units.
const hpLeftOnFail = 1.0 * Balance.unit;
const playerBaseCrit = 0.05, playerCritDmg = 1.5;
const retreatDefault = 0.30, resumeDefault = 1.0;
/// A5 Qi floor default (F11): combat arts on Auto stop when a cast would leave less than 25% of Max Qi
/// (raised from 0% on 2026-10-25 with the 2-4% art costs, so arts drain Qi and it needs replenishing).
const qiFloorDefault = 0.25;
