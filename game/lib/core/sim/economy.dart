// Economy (pure; 05-Monetization, M1-PLAN §5): the Jade ledger, rewarded-ad grants per placement with
// daily caps (reset at the daily reset, 00:00 UTC), entitlements (Remove Ads, Immortal Cave, Monthly
// Card, Starter Pack), IAP grants with transaction-id dedupe and the first-buy ×2, the M1 Jade shop,
// and the multipliers these feed into the sim (Monthly Card +10% Qi, Qi Surge ×2, rebirth). The app's
// store and ad services (S5) call these after the store/SDK confirms; nothing here talks to a store.
part of '../sim.dart';

class GrantResult {
  final bool ok;
  /// Why it was refused: 'duplicate', 'capped', 'locked', 'unknown', 'owned', 'short' ...
  final String? why;
  final int jade;
  final double stones;
  final Map<String, int> items;
  final List<int> gear; // uids
  const GrantResult(this.ok, {this.why, this.jade = 0, this.stones = 0, this.items = const {}, this.gear = const []});
  static const refused = GrantResult(false, why: 'unknown');
}

extension SimEconomy on Sim {
  // ------------------------------------------------------------------ multipliers fed to the sim
  bool get monthlyActive => clock() < s.monthlyUntilMs;

  /// Qi rate × from the economy and rebirth: rebirth Qi × · Monthly Card +10% · Qi Surge ×2 · Qi pills.
  double get econQiMult => s.rebirthQiMult * (monthlyActive ? 1 + monthlyCardQi : 1) * buffMult('qi') * perkQiMult; // Lingering Qi, Still Waters (sim/karma.dart)

  /// Tempering × from rebirth (the Body multiplier).
  double get econTemperMult => s.rebirthBodyMult * boostTemperMult * perkTemperMult; // Tempering Surge ×2 (sim/cosmetics.dart)

  /// Offline cap: 8 h, 12 h with the Immortal Cave.
  double get offlineCapNow => (s.immortalCave ? caveOfflineCapSeconds : offlineCapSeconds) + perkOfflineCap; // Long Meditation

  int get today => dayIndex(clock());

  /// Call on launch/resume: records the install day and collects the Monthly Card's Jade for today.
  /// Returns the Jade collected (0 or 100).
  int onLogin() {
    if (s.installDay < 0) s.installDay = today;
    return monthlyClaimable ? claimMonthlyCard() : 0;
  }

  // ------------------------------------------------------------------ Jade ledger
  void _jadeLog(int n, String why) {
    s.jadeLog.add({'t': clock(), 'n': n, 'why': why});
    if (s.jadeLog.length > jadeLogMax) s.jadeLog.removeRange(0, s.jadeLog.length - jadeLogMax);
  }

  void grantJade(int n, String why) {
    if (n <= 0) return;
    s.jade += n;
    _jadeLog(n, why);
    emit('jadeGranted', {'n': n, 'why': why, 'balance': s.jade});
  }

  /// Spends [n] Jade for [why]; false (nothing spent) when short.
  bool spendJade(int n, String why) {
    if (n < 0 || s.jade < n) return false;
    s.jade -= n;
    _jadeLog(-n, why);
    emit('jadeSpent', {'n': n, 'why': why, 'balance': s.jade});
    return true;
  }

  /// Runs a Jade purchase implemented elsewhere and logs whatever it spent.
  bool _jadeAction(String why, bool Function() buy) {
    final before = s.jade;
    final ok = buy();
    final spent = before - s.jade;
    if (ok && spent > 0) {
      _jadeLog(-spent, why);
      emit('jadeSpent', {'n': spent, 'why': why, 'balance': s.jade});
    }
    return ok;
  }

  // ------------------------------------------------------------------ rewarded ads
  int adUsedToday(String placement) => placement == 'dungeon_entry' ? dungeonAdEntriesToday : _dn('ad.$placement');

  /// Uses left today (null = no daily cap).
  int? adLeftToday(String placement) {
    final cap = adPlacements[placement]?.dailyCap;
    return cap == null ? null : math.max(0, cap - adUsedToday(placement));
  }

  /// Remove Ads: every placement grants at once without a video (the caps still apply).
  bool get adsInstant => s.removeAds;

  /// Why [placement] can't be offered now, or null. [dungeon]: the dungeon for an entry; [slot]: the
  /// worker for a speed-up; [offline]: the pending offline summary for ×2.
  String? adBlockReason(String placement, {String? dungeon, int? slot, OfflineSummary? offline}) {
    final p = adPlacements[placement];
    if (p == null) return 'unknown';
    if (s.playSeconds < adMinPlaySeconds) return 'locked';
    final left = adLeftToday(placement);
    if (left != null && left <= 0) return 'capped';
    switch (placement) {
      case 'offline_x2':
        if (offline == null || offline.doubled) return 'locked';
      case 'bt_bonus':
        if (gateChance == null) return 'locked';
      case 'dungeon_entry':
        if (dungeon == null || !canAdEntry(dungeon)) return 'locked';
      case 'qi_surge':
        if (buffLeft('qi_surge') >= qiSurgeMaxSeconds - 1e-6) return 'full';
      case 'speedup':
        if (slot == null || slot < 0 || slot >= workerSlots || s.workers.length <= slot || s.workers[slot].idle) return 'locked';
      case 'daily_chest':
        if (s.installDay >= 0 && today < s.installDay + dailyChestFromDay) return 'locked';
    }
    return null;
  }

  /// Call from onUserEarnedReward (or at once with Remove Ads): applies [placement]'s reward and counts
  /// it against today's cap. 'bt_bonus' only checks and counts: then call attemptQi(ad: true).
  GrantResult grantAd(String placement, {String? dungeon, int? slot, OfflineSummary? offline}) {
    final why = adBlockReason(placement, dungeon: dungeon, slot: slot, offline: offline);
    if (why != null) return GrantResult(false, why: why);
    GrantResult r;
    switch (placement) {
      case 'offline_x2':
        r = _doubleOffline(offline!);
      case 'bt_bonus':
        r = const GrantResult(true);
      case 'dungeon_entry':
        r = grantAdEntry(dungeon!) ? const GrantResult(true) : const GrantResult(false, why: 'capped');
        if (!r.ok) return r;
        emit('adGranted', {'placement': placement});
        return r; // dungeon.dart counts its own daily ad entries
      case 'qi_surge':
        s.buffs['qi_surge'] = math.min(qiSurgeMaxSeconds, buffLeft('qi_surge') + qiSurgeSeconds);
        emit('buffStarted', {'id': 'qi_surge', 'seconds': s.buffs['qi_surge']});
        r = const GrantResult(true);
      case 'speedup':
        advanceWorker(slot!, speedupSeconds);
        r = const GrantResult(true);
      case 'daily_chest':
        r = _dailyChest();
      default:
        return GrantResult.refused;
    }
    _dinc('ad.$placement');
    emit('adGranted', {'placement': placement, 'left': adLeftToday(placement)});
    return r;
  }

  GrantResult _doubleOffline(OfflineSummary sum) {
    sum.doubled = true;
    s.stones += sum.stonesGained;
    sum.itemsGained.forEach((id, n) => addItem(id, count: n));
    return GrantResult(true, stones: sum.stonesGained, items: Map.of(sum.itemsGained));
  }

  /// Daily chest contents (assumption, content/iap.dart): an hour of stone flow at your realm, 3 Beast
  /// Cores of your tier, 2 Refining Stones.
  Map<String, dynamic> get dailyChestContents => {
        'stones': dailyChestStonesByRealm[math.min(s.realm, dailyChestStonesByRealm.length - 1)],
        'items': {beastCoreByTier[tierOfRealm(s.realm)]: dailyChestCores, 'refining_stone': dailyChestRefining},
      };

  GrantResult _dailyChest() {
    final c = dailyChestContents;
    final stones = c['stones'] as double;
    final its = Map<String, int>.from(c['items'] as Map);
    s.stones += stones;
    its.forEach((id, n) => addItem(id, count: n));
    return GrantResult(true, stones: stones, items: its);
  }

  // ------------------------------------------------------------------ Monthly Card
  bool get monthlyClaimable => monthlyActive && s.monthlyClaimDay != today;

  /// 100 Jade for today's login (missed days are lost). Returns the Jade granted.
  int claimMonthlyCard() {
    if (!monthlyClaimable) return 0;
    s.monthlyClaimDay = today;
    grantJade(monthlyCardJade, 'monthly_card');
    return monthlyCardJade;
  }

  /// Days of the card left (F50/F67), rounded up.
  int get monthlyDaysLeft => monthlyActive ? ((s.monthlyUntilMs - clock()) / 86400000).ceil() : 0;

  // ------------------------------------------------------------------ entitlements and IAP
  /// Mirrors the store's entitlements (RevenueCat CustomerInfo on launch, resume, restore). A Starter
  /// Pack entitlement on a save that never got it grants its contents once (a reinstall without cloud save).
  void syncEntitlements({bool? removeAds, bool? immortalCave, bool? starterPack, int? monthlyUntilMs}) {
    if (removeAds != null) s.removeAds = removeAds;
    if (immortalCave != null && immortalCave != s.immortalCave) {
      s.immortalCave = immortalCave;
      emit('entitlement', {'id': 'immortal_cave', 'on': immortalCave});
    }
    if (monthlyUntilMs != null) s.monthlyUntilMs = monthlyUntilMs;
    if (starterPack == true && !s.starterBought) _grantStarter();
  }

  bool firstBuyAvailable(String packId) => products[packId]?.isJadePack == true && s.firstBuy[packId] != true;

  /// Jade a pack gives now: base (×2 on its first buy) + bonus (F51 "×2 FIRST BUY").
  int jadeForPack(String packId) {
    final p = products[packId];
    if (p == null || !p.isJadePack) return 0;
    return p.jade * (firstBuyAvailable(packId) ? firstBuyMult : 1) + p.bonus;
  }

  /// Grants a store purchase once per transaction id. [expiresMs]: the subscription period end.
  GrantResult grantPurchase(String productId, String txId, {int? expiresMs}) {
    final p = products[productId];
    if (p == null) return GrantResult.refused;
    if (txId.isEmpty || s.grantedTx.contains(txId)) return const GrantResult(false, why: 'duplicate');
    GrantResult r;
    switch (productId) {
      case 'remove_ads':
        s.removeAds = true;
        r = const GrantResult(true);
      case 'immortal_cave':
        s.immortalCave = true;
        emit('entitlement', {'id': 'immortal_cave', 'on': true});
        r = const GrantResult(true);
      case 'starter_pack':
        if (s.starterBought) {
          r = const GrantResult(false, why: 'owned');
        } else {
          r = _grantStarter();
        }
      case 'monthly_card':
        s.monthlyUntilMs = math.max(s.monthlyUntilMs, expiresMs ?? clock() + 30 * 86400000);
        final j = claimMonthlyCard();
        r = GrantResult(true, jade: j);
      default:
        final n = jadeForPack(productId);
        s.firstBuy[productId] = true;
        grantJade(n, productId);
        r = GrantResult(true, jade: n);
    }
    s.grantedTx.add(txId);
    if (s.grantedTx.length > 500) s.grantedTx.removeRange(0, s.grantedTx.length - 500);
    emit('purchase', {'product': productId, 'tx': txId, 'ok': r.ok, 'jade': r.jade});
    return r;
  }

  /// Starter Pack: Spirit robe, bracers and boots at your current tier, 3 Qi Gathering Pills, 300 Jade.
  GrantResult _grantStarter() {
    final tier = tierOfRealm(s.realm);
    final gear = <int>[];
    for (final k in starterGearKinds) {
      final g = addGear(armorByTier[k]![tier - 1], starterRarity, src: ct('src.starterPack', 'Starter Pack'));
      if (g != null) gear.add(g.uid);
    }
    starterPills.forEach((id, n) => addItem(id, count: n, stats: {'grade': 1}));
    final jade = products['starter_pack']!.jade;
    grantJade(jade, 'starter_pack');
    s.starterBought = true;
    return GrantResult(true, jade: jade, items: Map.of(starterPills), gear: gear);
  }

  /// The Starter Pack offer modal (F52): not bought, after day 1 and 10 min of play, at most once a day.
  bool get starterOfferDue =>
      !s.starterBought && s.playSeconds >= adMinPlaySeconds && s.installDay >= 0 && today >= s.installDay + 1 && _dn('offer.starter') == 0;

  void markStarterOfferShown() => _dinc('offer.starter');

  /// Other offer pop-ups: none in the first 3 days, at most one a day.
  bool get offerPopupAllowed => s.installDay >= 0 && today >= s.installDay + offerQuietDays && _dn('offer.any') == 0;
  void markOfferShown() => _dinc('offer.any');

  // ------------------------------------------------------------------ Jade shop (F57, M1 items)
  /// Price of a Jade-shop item now (null = sold out / not available).
  int? jadeShopPrice(String id) => switch (id) {
        'auto_breakthrough' => s.autoBtOwned ? null : autoBreakthroughJade,
        'bag_slots' => nextBagBuyPrice,
        'dungeon_entry' => dungeonEntryJade,
        'pavilion_refresh' => pavilionRefreshJade,
        'speedup' => speedupJade,
        'name_talisman' => nameTalismanJade,
        _ => null,
      };

  /// Buys a Jade-shop item, reusing each system's own purchase. [dungeon] for entries, [slot] for speed-ups.
  bool jadeShopBuy(String id, {String? dungeon, int? slot}) {
    switch (id) {
      case 'auto_breakthrough':
        return _jadeAction(id, buyAutoBreakthrough);
      case 'bag_slots':
        return _jadeAction(id, buyBagSlots);
      case 'dungeon_entry':
        return dungeon != null && _jadeAction(id, () => buyDungeonEntry(dungeon));
      case 'pavilion_refresh':
        return _jadeAction(id, refreshPavilion);
      case 'name_talisman':
        return _jadeAction(id, buyNameTalisman);
      case 'speedup':
        if (slot == null || slot < 0 || slot >= workerSlots || s.workers.length <= slot || s.workers[slot].idle) return false;
        if (!spendJade(speedupJade, 'speedup')) return false;
        return advanceWorker(slot, speedupSeconds);
    }
    return false;
  }
}
