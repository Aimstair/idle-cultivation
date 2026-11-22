// Store products, rewarded-ad placements and Jade-shop prices (05-Monetization, M1-PLAN §5;
// boards F50 Featured, F51 Jade, F52 Starter offer, F57 Jade shop). No store code here: the app's
// purchase and ad services call the grant functions in sim/economy.dart.
part of '../data.dart';

/// consumable | nonConsumable | subscription
class ProductDef {
  final String id; // Google Play product id (= RevenueCat product)
  final String kind;
  final double usd; // reference price; the shop shows the store's local price
  final int jade; // base Jade (Jade packs, Starter Pack)
  final int bonus; // bonus Jade (not doubled by the first buy)
  final String? entitlement; // RevenueCat entitlement
  const ProductDef(this.id, this.kind, this.usd, {this.jade = 0, this.bonus = 0, this.entitlement});
  bool get isJadePack => id.startsWith('jade_');
}

const products = <String, ProductDef>{
  'remove_ads': ProductDef('remove_ads', 'nonConsumable', 4.99, entitlement: 'remove_ads'),
  'immortal_cave': ProductDef('immortal_cave', 'nonConsumable', 9.99, entitlement: 'immortal_cave'),
  'starter_pack': ProductDef('starter_pack', 'nonConsumable', 0.99, jade: 300, entitlement: 'starter_pack'),
  'monthly_card': ProductDef('monthly_card', 'subscription', 4.99, entitlement: 'monthly_card'),
  // Jade pack ladder (decided 2026-10-20): first buy of each pack doubles the base, never the bonus
  'jade_60': ProductDef('jade_60', 'consumable', 0.99, jade: 60),
  'jade_360': ProductDef('jade_360', 'consumable', 4.99, jade: 330, bonus: 30),
  'jade_800': ProductDef('jade_800', 'consumable', 9.99, jade: 700, bonus: 100),
  'jade_1800': ProductDef('jade_1800', 'consumable', 19.99, jade: 1500, bonus: 300),
  'jade_4600': ProductDef('jade_4600', 'consumable', 49.99, jade: 3600, bonus: 1000),
};
const jadePackIds = ['jade_60', 'jade_360', 'jade_800', 'jade_1800', 'jade_4600'];
const firstBuyMult = 2;

/// Starter Pack: Spirit robe, bracers and boots at the player's current tier, 3 Qi Gathering Pills
/// (Mid grade), 300 Jade. Bought once, kept through every rebirth.
const starterGearKinds = [ItemKind.robe, ItemKind.bracers, ItemKind.boots];
const starterRarity = Rarity.spirit;
const starterPills = {'qi_gathering_pill': 3};

/// Monthly Jade Card: 100 Jade on every login day while active (missed days are lost), +10% Qi.
const monthlyCardJade = 100, monthlyCardQi = 0.10;

/// Immortal Cave: offline cap 8 h -> 12 h, +1 worker slot.
const caveOfflineCapSeconds = 12 * 3600.0;

// ---------------------------------------------------------------- rewarded ads (05-Monetization table)
class AdPlacement {
  final String id;
  final String reward;
  final int? _cap; // null = no daily cap ("1 per attempt")
  const AdPlacement(this.id, this.reward, this._cap);
  /// Today's cap: Remote Config `ad_cap_<id>` (content/tunables.dart), null = none.
  int? get dailyCap => _cap == null ? null : Tunables.get('ad_cap_$id').toInt();
}

const adPlacements = <String, AdPlacement>{
  'offline_x2': AdPlacement('offline_x2', '2× offline collection', 3),
  'bt_bonus': AdPlacement('bt_bonus', '+10% success chance', null),
  'dungeon_entry': AdPlacement('dungeon_entry', '+1 entry', 2),
  'qi_surge': AdPlacement('qi_surge', '2× Qi for 2 h', 3),
  'speedup': AdPlacement('speedup', '−30 min on one worker job', 5),
  'daily_chest': AdPlacement('daily_chest', 'Spirit Stones + materials', 1),
};

/// No offers or ads in the first 10 minutes of play (05-Monetization "Guardrails").
double get adMinPlaySeconds => Tunables.get('ads_min_play_s').toDouble();
/// No offer pop-up more than once a day; none in the first 3 days except the Starter Pack.
int get offerQuietDays => Tunables.get('offer_quiet_days').toInt();

/// Qi Surge: 2× Qi rate for 2 h per ad, stacking to 6 h.
const qiSurgeMult = 2.0, qiSurgeSeconds = 2 * 3600.0, qiSurgeMaxSeconds = 6 * 3600.0;

/// Speed-up: −30 min on one worker job (ad, or 10 Jade with no limit).
const speedupSeconds = 1800.0, speedupJade = 10;

/// Daily chest (the docs give no amounts): one hour of the intended Spirit Stone flow at your realm
/// (03-Economy "Spirit Stone Flow": MO-QS ~200, FE ~2,000, GC ~15,000), 3 Beast Cores of your tier and
/// 2 Refining Stones. Assumption, to tune in playtests.
const dailyChestStonesByRealm = <double>[200.0, 200, 200, 2000, 15000];
const dailyChestCores = 3, dailyChestRefining = 2;

/// The daily chest opens on day 2 (the second calendar day since install).
const dailyChestFromDay = 1;

/// Jade-shop items sold in M1 (05-Monetization "Jade prices"); prices of the reused ones live with
/// their systems: Auto-Breakthrough (vessel.dart), dungeon entries and bag slots, Pavilion refresh (shop.dart).
const jadeShopM1 = ['auto_breakthrough', 'bag_slots', 'dungeon_entry', 'pavilion_refresh', 'speedup'];

/// Jade ledger length kept in the save (newest last).
const jadeLogMax = 30;
