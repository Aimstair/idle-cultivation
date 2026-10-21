// Spirit Stone and Jade prices handled by the world/gear core: Sword Pavilion stock (board F53,
// content/05-Equipment "Sword Pavilion"), bag expansions and dungeon entries (05-Monetization "Jade prices").
part of '../data.dart';

// ---- Sword Pavilion (unlocks MO 5; rotating stock from QS 1)
const pavilionRealm = 0, pavilionLevel = 5;
const pavilionRotatingRealm = 2; // Qi Sea 1
/// T1 prices in Spirit Stones by rarity (Mortal 50 · Spirit 300 · Earth 1,500), ×7^(tier − 1).
const pavilionPrice = {Rarity.mortal: 50.0, Rarity.spirit: 300.0, Rarity.earth: 1500.0};
const pavilionRotatingSlots = 3;
const pavilionEarthShare = 0.2; // rotating slots: Spirit 80% or Earth 20%
const pavilionPeriodSeconds = 6 * 3600; // stock turns every 6 h
const pavilionRefreshJade = 20, pavilionRefreshPerDay = 3;
/// Always in stock: Mortal Jian, Saber and Greatsword of your current tier.
const pavilionAlwaysTypes = ['jian', 'saber', 'great'];

// ---- bag (05-Monetization: Bag +10 slots, 100 -> 200 -> 300 Jade, 3 purchases)
const bagBuyJade = [100, 200, 300];

// ---- dungeon entries (05-Monetization "Jade prices", 04-Dungeons "Entries")
const dungeonEntryJade = 20;
const dungeonJadeEntriesPerDay = 2; // per dungeon
const dungeonAdEntriesPerDay = 2; // across all dungeons

/// Daily reset for caps and entries: 00:00 UTC (M1-PLAN §10, Q4 answered "defaults OK").
const dailyResetHourUtc = 0;

int dayIndex(int nowMs) => (nowMs - dailyResetHourUtc * 3600000) ~/ 86400000;
/// Monday-based week index (1970-01-01 was a Thursday).
int weekIndex(int nowMs) => (nowMs ~/ 86400000 + 3) ~/ 7;
