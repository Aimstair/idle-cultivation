// In-app purchases (M1-PLAN §5.1). The shop screens talk to `Store.current` only. Android builds made
// with the RevenueCat key (env/<flavor>.json -> REVENUECAT_GOOGLE_KEY) use [RevenueCatStore]. Dev builds
// (web captures, tests) without it keep the dev fake; a prod build without it (or whose RevenueCat setup
// fails) gets [NoStore], where every purchase fails, so a release never grants anything for free. Either
// way the caller grants through the core
// (`Sim.grantPurchase(productId, txId)`, deduplicated by transaction id).
//
// RevenueCat setup (dashboard): Jade packs are consumables with no entitlement; remove_ads,
// immortal_cave, starter_pack and monthly_card (base plan p1m) each unlock the entitlement of the same
// name. The RevenueCat app user id is the Supabase user id (services/account.dart), so purchases follow
// the player's account after a Google link or on a new phone.

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../../core/data.dart';
import '../env.dart';
import 'account.dart';
import 'region.dart';
import 'telemetry.dart';

const _rcKey = String.fromEnvironment('REVENUECAT_GOOGLE_KEY');

enum PurchaseStatus { ok, cancelled, pending, failed }

class PurchaseOutcome {
  final PurchaseStatus status;
  final String txId;
  /// Subscription period end (Monthly Card), ms since epoch.
  final int? expiresMs;
  const PurchaseOutcome(this.status, {this.txId = '', this.expiresMs});
}

/// What the store says the player owns (RevenueCat CustomerInfo), mirrored into the save by
/// `Sim.syncEntitlements`.
class Entitlements {
  final bool removeAds, immortalCave, starterPack;
  final int? monthlyUntilMs;
  const Entitlements({this.removeAds = false, this.immortalCave = false, this.starterPack = false, this.monthlyUntilMs});
}

abstract class StoreService {
  /// Billing line under the shop ("billed through Google Play").
  String get billedThrough;
  /// The store's local price string ("$4.99"); USD reference prices until the store answers.
  String price(String productId);
  /// The currency [price] is in ("USD" for the reference prices, else the Play storefront's currency).
  String get currency => 'USD';
  Future<PurchaseOutcome> buy(String productId);
  Future<Entitlements> restore();
  /// What the store says the player owns right now (launch, resume), or null when unknown / offline.
  Future<Entitlements?> entitlements();
}

/// Dev / test-release fake: every purchase succeeds at once with a unique transaction id.
class FakeStore extends StoreService {
  int _n = 0;
  @override
  String get billedThrough => 'Google Play';

  @override
  String price(String productId) => '\$${(products[productId]?.usd ?? 0).toStringAsFixed(2)}';

  @override
  Future<PurchaseOutcome> buy(String productId) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final sub = products[productId]?.kind == 'subscription';
    return PurchaseOutcome(PurchaseStatus.ok, txId: 'fake-$productId-$now-${_n++}', expiresMs: sub ? now + 30 * 86400000 : null);
  }

  @override
  Future<Entitlements> restore() async => const Entitlements();

  @override
  Future<Entitlements?> entitlements() async => null;
}

/// A prod build with no store behind it: prices show the USD reference, every purchase fails (the shop
/// says so) and nothing is owned.
class NoStore extends StoreService {
  @override
  String get billedThrough => 'Google Play';

  @override
  String price(String productId) => '\$${(products[productId]?.usd ?? 0).toStringAsFixed(2)}';

  @override
  Future<PurchaseOutcome> buy(String productId) async => const PurchaseOutcome(PurchaseStatus.failed);

  @override
  Future<Entitlements> restore() async => const Entitlements();

  @override
  Future<Entitlements?> entitlements() async => null;
}

abstract final class Store {
  static StoreService current = FakeStore();

  /// Swaps in RevenueCat on Android when the key is built in. Call after Account.init. Without it the dev
  /// flavour keeps [FakeStore] and prod gets [NoStore].
  static Future<void> init() async {
    if (!Env.current.isDev) current = NoStore();
    if (_rcKey == '' || kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final rc = RevenueCatStore();
      await rc.init();
      current = rc;
    } catch (e, st) {
      Telemetry.nonFatal(e, st, 'revenuecat init');
    }
  }
}

/// Google Play billing through RevenueCat (purchases_flutter).
class RevenueCatStore extends StoreService {
  final Map<String, StoreProduct> _products = {};
  String? _userId;

  Future<void> init() async {
    final cfg = PurchasesConfiguration(_rcKey);
    final uid = Account.i.user?.id;
    if (uid != null) cfg.appUserID = uid;
    _userId = uid;
    await Purchases.configure(cfg);
    // the guest account may arrive after launch (offline first run), and a Google sign-in can switch it
    Account.i.addListener(_followAccount);
    unawaited(_loadProducts());
    unawaited(_loadStorefront());
  }

  /// The Play storefront country: the Fortune Wheel's paid-spin rule (no Jade spins in BE / NL) reads it
  /// through services/region.dart; until it answers the device locales stand in.
  Future<void> _loadStorefront() async {
    try {
      final sf = await Purchases.storefront;
      if (sf != null && sf.countryCode.isNotEmpty) Region.storeCountry = sf.countryCode;
    } catch (e, st) {
      Telemetry.nonFatal(e, st, 'revenuecat storefront');
    }
  }

  void _followAccount() {
    final uid = Account.i.user?.id;
    if (uid == null || uid == _userId) return;
    _userId = uid;
    unawaited(Purchases.logIn(uid).then((_) {}, onError: (Object e, StackTrace st) => Telemetry.nonFatal(e, st, 'revenuecat logIn')));
  }

  Future<void> _loadProducts() async {
    try {
      final inApp = products.values.where((p) => p.kind != 'subscription').map((p) => p.id).toList();
      final subs = products.values.where((p) => p.kind == 'subscription').map((p) => p.id).toList();
      final found = [
        ...await Purchases.getProducts(inApp, productCategory: ProductCategory.nonSubscription),
        ...await Purchases.getProducts(subs, productCategory: ProductCategory.subscription),
      ];
      // Play subscriptions come back as "monthly_card:p1m"
      for (final p in found) {
        _products[p.identifier.split(':').first] = p;
      }
    } catch (e, st) {
      Telemetry.nonFatal(e, st, 'revenuecat products');
    }
  }

  @override
  String get billedThrough => 'Google Play';

  @override
  String get currency => _products.values.firstOrNull?.currencyCode ?? 'USD';

  @override
  String price(String productId) => _products[productId]?.priceString ?? '\$${(products[productId]?.usd ?? 0).toStringAsFixed(2)}';

  @override
  Future<PurchaseOutcome> buy(String productId) async {
    if (!_products.containsKey(productId)) await _loadProducts();
    final p = _products[productId];
    if (p == null) return const PurchaseOutcome(PurchaseStatus.failed);
    try {
      final r = await Purchases.purchase(PurchaseParams.storeProduct(p));
      final tx = r.storeTransaction.transactionIdentifier;
      int? expires;
      if (products[productId]?.kind == 'subscription') {
        expires = _expiryMs(r.customerInfo.entitlements.all[productId]?.expirationDate);
      }
      return PurchaseOutcome(PurchaseStatus.ok, txId: tx.isEmpty ? 'rc-$productId-${r.storeTransaction.purchaseDate}' : tx, expiresMs: expires);
    } on PlatformException catch (e, st) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      if (code == PurchasesErrorCode.purchaseCancelledError) return const PurchaseOutcome(PurchaseStatus.cancelled);
      if (code == PurchasesErrorCode.paymentPendingError) return const PurchaseOutcome(PurchaseStatus.pending);
      Telemetry.nonFatal(e, st, 'purchase $productId ($code)');
      return const PurchaseOutcome(PurchaseStatus.failed);
    }
  }

  static int? _expiryMs(String? iso) => iso == null ? null : DateTime.tryParse(iso)?.millisecondsSinceEpoch;

  static Entitlements _from(CustomerInfo c) {
    final a = c.entitlements.active;
    return Entitlements(
      removeAds: a.containsKey('remove_ads'),
      immortalCave: a.containsKey('immortal_cave'),
      starterPack: a.containsKey('starter_pack'),
      monthlyUntilMs: _expiryMs(a['monthly_card']?.expirationDate),
    );
  }

  @override
  Future<Entitlements> restore() async {
    try {
      return _from(await Purchases.restorePurchases());
    } catch (e, st) {
      Telemetry.nonFatal(e, st, 'restore purchases');
      return const Entitlements();
    }
  }

  @override
  Future<Entitlements?> entitlements() async {
    try {
      return _from(await Purchases.getCustomerInfo());
    } catch (_) {
      return null; // offline: the save's mirror stays as it is
    }
  }
}
