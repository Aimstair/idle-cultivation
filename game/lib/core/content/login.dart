// Login rewards (content/11-Quests-Achievements §6, boards F72A-F72C): the one-time Newcomer 7-day
// calendar, then the repeating Monthly 28-day calendar. Both advance by login days (one claim per day
// at the daily reset, content/shop.dart dayIndex); a missed day never resets them. The rules live in
// sim/login.dart. Reward lines use the quest reward ids (content/quests.dart QReward: 'S' = Spirit
// Stones × realm tier, 'egg' = Spirit Beast Egg of the current tier) plus three gear lines of their own.
part of '../data.dart';

/// Newcomer 7-day calendar (11-Quests §6, as built). Day 5 "Spirit gear set piece (Boots)": v1.0 has
/// no gear sets, so it is Spirit-rarity Boots of the player's tier ('boots_spirit'); day 7's Jian is
/// Earth rarity at the player's tier ('jian_earth').
const newcomerDays = <List<QReward>>[
  [QReward('stones', 1000), QReward('qi_gathering_pill', 3)],
  [QReward('medicinal_bath', 2)],
  [QReward('jade', 50)],
  [QReward('refining_stone', 10)],
  [QReward('boots_spirit', 1)],
  [QReward('insight', 3)],
  [QReward('jian_earth', 1), QReward('jade', 100)],
];

/// Monthly 28-day calendar (11-Quests §6, as built): a 7-day week of small rewards repeated four
/// times, with the big days 7, 14, 21 and 28. Jade: 4 × 15 + 3 × 60 + 60 = 300 a cycle. Day 28 adds the
/// player's choice ([monthlyChoiceDay]): a Spirit Beast Egg of the current tier or a robe cosmetic.
const monthlyDays = <List<QReward>>[
  // week 1
  [QReward('S', 2)], [QReward('qi_gathering_pill', 2)], [QReward('refining_stone', 5)], [QReward('jade', 15)],
  [QReward('manual_fragment', 2)], [QReward('medicinal_bath', 1)],
  [QReward('jade', 60), QReward('S', 5)],
  // week 2
  [QReward('S', 2)], [QReward('qi_gathering_pill', 2)], [QReward('refining_stone', 5)], [QReward('jade', 15)],
  [QReward('manual_fragment', 2)], [QReward('medicinal_bath', 1)],
  [QReward('jade', 60), QReward('refining_stone', 15)],
  // week 3
  [QReward('S', 2)], [QReward('qi_gathering_pill', 2)], [QReward('refining_stone', 5)], [QReward('jade', 15)],
  [QReward('manual_fragment', 2)], [QReward('medicinal_bath', 1)],
  [QReward('jade', 60), QReward('manual_fragment', 5)],
  // week 4
  [QReward('S', 2)], [QReward('qi_gathering_pill', 2)], [QReward('refining_stone', 5)], [QReward('jade', 15)],
  [QReward('manual_fragment', 3)], [QReward('medicinal_bath', 1)],
  [QReward('jade', 60)], // + the day-28 choice
];

const newcomerLength = 7, monthlyLength = 28, monthlyChoiceDay = 28;

/// The big days of the Monthly calendar (gold cells on F72B).
bool monthlyBigDay(int day) => day % 7 == 0;

/// The robe offered on day 28: the first of these the player does not own (v1.0 has no "robe of the
/// month", so the Jade robe dyes come first, then the Jade robe sets). All owned: [monthlyRobeFallbackJade].
const monthlyRobes = ['plum_blossom', 'ink_black', 'sunset_gold', 'scholar_azure', 'crimson_phoenix'];
const monthlyRobeFallbackJade = 100;
