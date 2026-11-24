// Cosmetics, the Opening of the Mountain Gate event, the Fortune Wheel and the timed Jade boosts
// (05-Monetization "Cosmetics at launch", "Fortune Wheel", "Jade prices"; content/13-Sect-Events §2;
// boards F35 Cosmetics, F57 Jade Shop, F58 Event, F59 Fortune Wheel). Cosmetic only: nothing here
// carries a stat. The rules live in sim/cosmetics.dart.
part of '../data.dart';

enum CosmeticType { dye, robeSet, aura, trail, frame }

/// How a cosmetic is owned: free for everyone, bought with Jade, earned (achievement / play), or
/// limited to an event (tagged "Never returns", never sold again).
enum CosmeticSource { free, jade, earned, event }

class CosmeticDef {
  final String id, nameEn;
  final CosmeticType type;
  final CosmeticSource source;
  /// Jade price (source jade).
  final int jade;
  /// Short unlock line for earned / event items (F35 chips: "7 tribulations", "Lantern Fest.").
  final String howEn;
  /// The event-only "Never returns" tag.
  final bool neverReturns;
  /// Shipped in v1.0 (false = shown locked, e.g. the M3 Lantern Festival items).
  final bool live;
  /// Swatch / glow colours (F35 dye swatch and robe-icon filter, aura disc gradient).
  final List<int> colors;
  const CosmeticDef(this.id, this.nameEn, this.type, this.source,
      {this.jade = 0, String how = '', this.neverReturns = false, this.live = true, this.colors = const []}) : howEn = how;
  String get name => ContentText.t('cosmetic.$id.name', nameEn);
  String get how => howEn.isEmpty ? '' : ContentText.t('cosmetic.$id.how', howEn);
}

const cosmetics = <CosmeticDef>[
  // ---- robe dyes (05-Monetization; F35 "Robe dyes", 8 shown)
  CosmeticDef('royal_blue', 'Royal Blue', CosmeticType.dye, CosmeticSource.free, colors: [0xFFB8E4FF, 0xFF3B7FE0, 0xFF1A2A6E]),
  CosmeticDef('vermilion', 'Vermilion', CosmeticType.dye, CosmeticSource.free, colors: [0xFFFFC8B0, 0xFFE0402A, 0xFF7A1208]),
  CosmeticDef('jade_green', 'Jade Green', CosmeticType.dye, CosmeticSource.free, colors: [0xFFC8FFE6, 0xFF2FC49A, 0xFF0E6A50]),
  CosmeticDef('plum_blossom', 'Plum Blossom', CosmeticType.dye, CosmeticSource.jade, jade: 80, colors: [0xFFFFD6EA, 0xFFC8508A, 0xFF6A1A44]),
  CosmeticDef('ink_black', 'Ink Black', CosmeticType.dye, CosmeticSource.jade, jade: 80, colors: [0xFF8A8A96, 0xFF3A3640, 0xFF141218]),
  CosmeticDef('sunset_gold', 'Sunset Gold', CosmeticType.dye, CosmeticSource.jade, jade: 120, colors: [0xFFFFF6C8, 0xFFFFC23A, 0xFFB0700E]),
  CosmeticDef('moon_white', 'Moon White', CosmeticType.dye, CosmeticSource.event, how: 'Lantern Fest.', live: false,
      colors: [0xFFFFFFFF, 0xFFE6ECF5, 0xFF9AA4B8]),
  CosmeticDef('thunder_violet', 'Thunder Violet', CosmeticType.dye, CosmeticSource.earned, how: '7 tribulations',
      colors: [0xFFE6DCFF, 0xFF8C7BD9, 0xFF3A2A7A]),
  // ---- robe sets (a full outfit over the realm robe; dyes don't apply while it's worn)
  CosmeticDef('scholar_azure', 'Scholar of the Azure Sect', CosmeticType.robeSet, CosmeticSource.jade, jade: 600),
  CosmeticDef('crimson_phoenix', 'Crimson Phoenix Dancer', CosmeticType.robeSet, CosmeticSource.jade, jade: 600),
  CosmeticDef('ink_wash_hermit', 'Ink-Wash Hermit', CosmeticType.robeSet, CosmeticSource.earned, how: '100 tribulation wins'),
  CosmeticDef('opening_ceremony', 'Opening Ceremony', CosmeticType.robeSet, CosmeticSource.event, how: 'Mountain Gate', neverReturns: true),
  // ---- auras (the glow around the hero on Hub, Train and Battle)
  CosmeticDef('realm', 'Realm aura', CosmeticType.aura, CosmeticSource.free, colors: [0xFFFFF6C8, 0xFFFFD45A, 0xFFD69A2A, 0xFF5A2A16]),
  CosmeticDef('awakened', 'Awakened', CosmeticType.aura, CosmeticSource.earned, how: 'Method Lv 10',
      colors: [0xFFFFFFFF, 0xFFCFD6E4, 0xFF7E8698, 0xFF2A2A3A]),
  CosmeticDef('lantern_glow', 'Lantern Glow', CosmeticType.aura, CosmeticSource.event, how: 'Lantern Festival', live: false,
      colors: [0xFFFFF2A0, 0xFFFF8A3A, 0xFFC21E10, 0xFF3A0A04]),
  // Starfall: 300 Jade (raised from 120 on 2026-10-21; the F35 board still prints 120)
  CosmeticDef('starfall', 'Starfall', CosmeticType.aura, CosmeticSource.jade, jade: 300, colors: [0xFFEAD8FF, 0xFF9A6AE8, 0xFF3A1E7A, 0xFF120A2A]),
  CosmeticDef('lotus_bloom', 'Lotus Bloom', CosmeticType.aura, CosmeticSource.jade, jade: 300, colors: [0xFFFFE6F0, 0xFFFF8AB8, 0xFFB03A6A, 0xFF3A0A20]),
  CosmeticDef('thunder_crown', 'Thunder Crown', CosmeticType.aura, CosmeticSource.earned, how: 'Thunder Walker',
      colors: [0xFFE6F4FF, 0xFF8AB8FF, 0xFF4A3AC0, 0xFF120A3A]),
  CosmeticDef('dawn_sect', 'Dawn of the Sect', CosmeticType.aura, CosmeticSource.event, how: 'Fortune Wheel', neverReturns: true,
      colors: [0xFFFFF6C8, 0xFFFFB04A, 0xFFE0502A, 0xFF5A1A0A]),
  // ---- sword trails (the slash and Flying Sword VFX)
  CosmeticDef('default', 'Default', CosmeticType.trail, CosmeticSource.free, colors: [0xFFFFFFFF, 0xFFFFE7A0]),
  CosmeticDef('jade_ribbon', 'Jade Ribbon', CosmeticType.trail, CosmeticSource.jade, jade: 200, colors: [0xFFC8FFE6, 0xFF3FC79A]),
  CosmeticDef('golden_dragon', 'Golden Dragon', CosmeticType.trail, CosmeticSource.jade, jade: 400, colors: [0xFFFFF6C8, 0xFFFFC23A]),
  CosmeticDef('firework', 'Opening Firework', CosmeticType.trail, CosmeticSource.event, how: 'Fortune Wheel', neverReturns: true,
      colors: [0xFFFFE08A, 0xFFFF5A3A]),
  // ---- portrait frame + name plate
  CosmeticDef('ink_scroll', 'Ink Scroll', CosmeticType.frame, CosmeticSource.free),
  CosmeticDef('heavenly_cloud', 'Heavenly Cloud', CosmeticType.frame, CosmeticSource.earned, how: 'Reach Void Breaking'),
  CosmeticDef('jade_lattice', 'Jade Lattice', CosmeticType.frame, CosmeticSource.jade, jade: 200),
  CosmeticDef('founder', "Founder's frame", CosmeticType.frame, CosmeticSource.event, how: 'Mountain Gate', neverReturns: true),
  CosmeticDef('tower_lord', 'Tower Lord frame', CosmeticType.frame, CosmeticSource.earned, how: 'Trial Tower top 10', live: false),
];

CosmeticDef? cosmeticById(String id) => cosmetics.where((c) => c.id == id).firstOrNull;
List<CosmeticDef> cosmeticsOf(CosmeticType t) => [for (final c in cosmetics) if (c.type == t) c];

/// Defaults worn by a new save.
const defaultDye = 'royal_blue', defaultAura = 'realm', defaultTrail = 'default', defaultFrame = 'ink_scroll';

/// The F63 creation swatches (GameState.dye) as cosmetic dyes. F63's default swatch "Moon White & Blue"
/// is the default robe, which 05-Monetization and F35 call Royal Blue.
const creationDyes = {
  'moon_white': 'royal_blue', 'vermilion': 'vermilion', 'jade': 'jade_green', 'ink_black': 'ink_black',
  'sunset_gold': 'sunset_gold', 'violet': 'thunder_violet', 'plum': 'plum_blossom',
};

/// Earned cosmetics: Thunder Violet (win 7 tribulations), Ink-Wash Hermit (100 tribulation wins, all
/// lives), Thunder Crown (Thunder Walker: 3 tribulations won on the first try), Awakened (a cultivation
/// method at Lv 10), Heavenly Cloud (reach Void Breaking).
const thunderVioletWins = 7, inkWashWins = 100, thunderCrownFirstTries = 3, awakenedMethodLevel = 10;
/// Void Breaking: the realm index in Balance.realmNames (MO, QC, QS, FE, GC, NS, SF, VB ...).
const voidBreakingRealm = 7;

// ---------------------------------------------------------------- events (13-Sect-Events §2)

class EventDef {
  final String id, nameEn, hanzi;
  /// First day (UTC day index, dayIndex()) of the event; null = from the player's install day (test
  /// release: every tester gets the full two weeks).
  final int? startDay;
  final int days;
  const EventDef(this.id, this.nameEn, this.hanzi, {this.startDay, required this.days});
  String get name => ContentText.t('event.$id.name', nameEn);
}

/// The launch event: Opening of the Mountain Gate 开山大典, 2 weeks from launch day. The launch day comes
/// from Remote Config (`event_start_yyyymmdd`, content/tunables.dart), so the event can start on the real
/// launch day without a new build; 0 (the default) = each player's install day (test builds).
const mountainGate = EventDef('mountain_gate', 'Opening of the Mountain Gate', '开山大典', days: 14);
const currentEvent = mountainGate;

/// The running event's first day (UTC day index, dayIndex()): Remote Config `event_start_yyyymmdd`
/// (e.g. 20270115 = 15 January 2027, from the daily reset); null = [EventDef.startDay], and failing that
/// the player's install day. A malformed date is ignored.
int? configuredEventStartDay([EventDef ev = currentEvent]) {
  final v = Tunables.get('event_start_yyyymmdd').toInt();
  if (v <= 0) return ev.startDay;
  final y = v ~/ 10000, m = (v ~/ 100) % 100, d = v % 100;
  if (y < 2024 || m < 1 || m > 12 || d < 1 || d > 31) return ev.startDay;
  final day = DateTime.utc(y, m, d);
  if (day.month != m) return ev.startDay; // 31 February and the like
  return day.millisecondsSinceEpoch ~/ 86400000;
}

/// The running event's length in days: Remote Config `event_days` (1-60), else [EventDef.days].
int configuredEventDays([EventDef ev = currentEvent]) {
  final v = Tunables.get('event_days').toInt();
  return v <= 0 ? ev.days : v.clamp(1, 60);
}

/// Lanterns from play (13-Sect-Events: battle, dailies, offline; ~300 a day for a daily player).
/// The battle chance and amounts are tuning defaults (assumption): a 2% chance on a map win for 10
/// Lanterns, a boss win always 30.
const lanternWinChance = 0.02, lanternPerWin = 10, lanternPerBoss = 30;
/// Each daily quest +20, all five +50; +10 per offline hour (up to the offline cap).
const lanternPerDaily = 20, lanternAllDailies = 50, lanternPerOfflineHour = 10;

/// Event top-ups: last 3 days only, 20 Jade -> 100 Lanterns, max 5 a day.
const topUpLastDays = 3, topUpJade = 20, topUpLanterns = 100, topUpPerDay = 5;

/// End of the event: unused wheel tokens count as 150 Lanterns each, then Lanterns convert to Spirit
/// Stones at the event-shop rate (50 Lanterns -> Spirit Stones ×S).
const tokenLanternValue = 150;

class EventShopItem {
  final String id;
  final int lanterns;
  /// Lifetime limit (null) or per day.
  final int limit;
  final bool perDay;
  const EventShopItem(this.id, this.lanterns, this.limit, {this.perDay = false});
}

/// Event shop (Lanterns): Opening Ceremony robe set 2,000 ×1, Founder's frame 1,000 ×1, Fortune Wheel
/// token 150 (3/day), Materials (current tier) 100 (5/day), Spirit Stones ×S 50 (5/day).
const eventShop = [
  EventShopItem('opening_ceremony', 2000, 1),
  EventShopItem('founder', 1000, 1),
  EventShopItem('token', 150, 3, perDay: true),
  EventShopItem('materials', 100, 5, perDay: true),
  EventShopItem('stones', 50, 5, perDay: true),
];
EventShopItem eventShopItem(String id) => eventShop.firstWhere((e) => e.id == id);

/// "Materials (current tier)": 5 of the best ore of your tier (assumption: the wheel's ×5; T1 Copper,
/// T2 Iron, T3 Thunder Crystal as the boards show).
const eventMaterialByTier = ['copper_ore', 'iron_ore', 'thunder_crystal', 'ice_jade', 'starsilver', 'void_stone']; // T4-T6: v1.0 world tiers
const eventMaterialCount = 5;

/// Spirit Stones ×S: 10 minutes of the intended Spirit Stone flow at your realm (03-Economy; GC
/// 15,000/h -> 2.5K as F59 shows). Assumption: the docs leave S open.
double stoneUnitS(int realm) => dailyChestStonesByRealm[realm.clamp(0, dailyChestStonesByRealm.length - 1)] / 6;

// ---------------------------------------------------------------- Fortune Wheel (05-Monetization, 13 §2)

/// prize kinds: chase (a cosmetic id) | lanterns | stones (× S) | materials | jade
class WheelSegment {
  final String kind;
  final String? cosmetic;
  final int amount;
  /// Chance in percent (all 8 sum to 100).
  final double pct;
  const WheelSegment(this.kind, this.amount, this.pct, {this.cosmetic});
}

/// The opening wheel, clockwise from the top as F59 draws it.
const openingWheel = [
  WheelSegment('chase', 1, 0.5, cosmetic: 'dawn_sect'),
  WheelSegment('lanterns', 100, 20),
  WheelSegment('stones', 1, 25),
  WheelSegment('jade', 10, 15),
  WheelSegment('chase', 1, 0.5, cosmetic: 'firework'),
  WheelSegment('materials', eventMaterialCount, 25),
  WheelSegment('lanterns', 300, 8),
  WheelSegment('jade', 50, 6),
];

/// Jade top-up: only once tokens run out, 20 Jade a spin, max 30 a day; none in Belgium or the
/// Netherlands (store country).
const wheelJadePerSpin = 20, wheelJadeSpinsPerDay = 30;
const noPaidSpinRegions = {'BE', 'NL'};
bool paidSpinsAllowed(String? region) => !noPaidSpinRegions.contains((region ?? '').toUpperCase());

/// Tokens from play: 1 a day on login, 1 for finishing all five dailies.
const wheelLoginTokens = 1, wheelDailiesTokens = 1;

/// Milestone track: 10 -> 500 Lanterns, 25 -> 50 Jade + Spirit Stones ×5S, 50 -> the chase item of your
/// choice, 100 -> the other one. A chase item you already own lands as 1,000 Lanterns.
const wheelMilestones = [10, 25, 50, 100];
const milestone10Lanterns = 500, milestone25Jade = 50, milestone25S = 5, duplicateChaseLanterns = 1000;
const chaseItems = ['dawn_sect', 'firework'];

// ---------------------------------------------------------------- timed Jade boosts (F57 Boosts)

class BoostDef {
  final String id; // buff id in GameState.buffs
  final String counter; // daily counter (shared with the ad where one exists)
  final double mult;
  const BoostDef(this.id, this.counter, this.mult);
}

/// 30 Jade, 1 h each, 3 a day (shared with the ad), stacking to 6 h. Qi Surge shares the Qi Surge ad's
/// counter; the other three have no ad.
const boostJade = 30, boostSeconds = 3600.0, boostPerDay = 3, boostMaxSeconds = 6 * 3600.0;
const boosts = <String, BoostDef>{
  'qi_surge': BoostDef('qi_surge', 'ad.qi_surge', 2),
  'temper_surge': BoostDef('temper_surge', 'boost.temper_surge', 2),
  'fortune_charm': BoostDef('fortune_charm', 'boost.fortune_charm', 2),
  'artisan_focus': BoostDef('artisan_focus', 'boost.artisan_focus', 2),
};

/// Jade instead of an ad: 20 on every rewarded placement (speed-up 10), same daily caps, shared.
const adSkipJade = 20, adSkipSpeedupJade = 10;
/// "Finish now" on a timer: 10 Jade per 30 min left, rounded up. Instant injury cure: 30 Jade.
const finishNowJadePer30 = 10, finishNowStepSeconds = 1800.0, injuryCureJade = 30;
