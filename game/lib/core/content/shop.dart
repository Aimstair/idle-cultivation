// Spirit Stone and Jade prices handled by the world/gear core: Sword Pavilion stock (board F53,
// content/05-Equipment "Sword Pavilion"), bag expansions and dungeon entries (05-Monetization "Jade prices").
part of '../data.dart';

// ---- Sword Pavilion (unlocks MO 5; rotating stock from QS 1)
const pavilionRealm = 0, pavilionLevel = 5;
const pavilionRotatingRealm = 2; // Qi Sea 1
/// T1 prices in Spirit Stones by rarity (Mortal 100 · Spirit 600 · Earth 3,000; doubled 2026-10-22 with
/// the stone-sink retune), ×7^(tier − 1): at T3 an Earth sword is 147K, about one Golden Core check-in.
const pavilionPrice = {Rarity.mortal: 100.0, Rarity.spirit: 600.0, Rarity.earth: 3000.0};
const pavilionRotatingSlots = 3;
const pavilionEarthShare = 0.2; // rotating slots: Spirit 80% or Earth 20%
const pavilionPeriodSeconds = 6 * 3600; // stock turns every 6 h
const pavilionRefreshJade = 20, pavilionRefreshPerDay = 3;
/// Always in stock: Mortal Jian, Saber and Greatsword of your current tier.
const pavilionAlwaysTypes = ['jian', 'saber', 'great'];

// ---- bag (05-Monetization: Bag +10 slots, 100 -> 200 -> 300 Jade, 3 purchases)
const bagBuyJade = [100, 200, 300];

// ---- Name Talisman (05-Monetization "Jade prices"): one rename of the hero after the free first one
// (sim/naming.dart). 150 Jade: between a Jade dye (80-120) and a frame (200), under the Karma respec (200,
// whose first use is free too), about 3.5 days of an engaged free player's Jade (~1,300 a month).
const nameTalismanJade = 150;

// ---- dungeon entries (05-Monetization "Jade prices", 04-Dungeons "Entries")
const dungeonEntryJade = 20;
const dungeonJadeEntriesPerDay = 2; // per dungeon
int get dungeonAdEntriesPerDay => Tunables.get('ad_cap_dungeon_entry').toInt(); // across all dungeons (Remote Config)

/// Daily reset for caps and entries: 00:00 UTC (M1-PLAN §10, Q4 answered "defaults OK").
const dailyResetHourUtc = 0;

int dayIndex(int nowMs) => (nowMs - dailyResetHourUtc * 3600000) ~/ 86400000;
/// Monday-based week index (1970-01-01 was a Thursday).
int weekIndex(int nowMs) => (nowMs ~/ 86400000 + 3) ~/ 7;
