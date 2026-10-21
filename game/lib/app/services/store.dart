// In-app purchases (M1-PLAN §5.1). The shop screens talk to `Store.current` only; S5 swaps in a
// RevenueCat implementation (`purchases_flutter`: offerings for prices, purchasePackage, CustomerInfo
// for entitlements, restorePurchases). Until then the dev fake answers at once, and the caller grants
// through the core (`Sim.grantPurchase(productId, txId)`, deduplicated by transaction id).

import '../../core/data.dart';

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
  Future<PurchaseOutcome> buy(String productId);
  Future<Entitlements> restore();
}

/// Dev / test-release fake: every purchase succeeds at once with a unique transaction id.
class FakeStore implements StoreService {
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
}

abstract final class Store {
  static StoreService current = FakeStore();
}
