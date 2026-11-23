// Purchases, rewarded ads and Jade-shop buys for the shell boards (F50 Shop, F51 Jade, F52 Starter
// offer, F57 Jade Shop). The store/ads services answer (dev fakes in dev builds without keys) and the pure core grants:
// `grantPurchase` (deduplicated by transaction id), `grantAd` (daily caps), `jadeShopBuy`. Results show
// as F71 lane rows over the screen.

import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../services/ads.dart';
import '../../services/store.dart';
import '../modals/modal_queue.dart';
import '../modals/toast_center.dart';

abstract final class ShopActions {
  static String price(String productId) => Store.current.price(productId);

  static void _row(GameController g, String text, {String icon = 'gift'}) =>
      g.modals.addRow(LaneRow('notice', text, icon: icon));

  /// Gains fly to their counters (F71A: icon and number only).
  static void _gains(GameController g, Map<String, num> m) => g.modals.toasts.gainAll(gainsOf(m));

  static void _jadeRow(GameController g, L10n t, int n) {
    if (n > 0) _gains(g, {'jade': n});
  }

  /// Buys a store product; returns true when it was granted.
  static Future<bool> buy(GameController g, L10n t, String productId) async {
    g.audio.sfx('ui_tap');
    final o = await Store.current.buy(productId);
    if (o.status != PurchaseStatus.ok) {
      if (o.status == PurchaseStatus.pending) _row(g, t.shPending);
      if (o.status == PurchaseStatus.failed) _row(g, t.shFailed, icon: 'error'); // no store (NoStore) or the store refused
      g.act((_) {});
      return false;
    }
    late GrantResult r;
    g.act((s) => r = s.grantPurchase(productId, o.txId, expiresMs: o.expiresMs), sfx: 'ui_claim');
    if (!r.ok) {
      _row(g, r.why == 'owned' ? t.shOwned : t.shFailed, icon: 'error');
    } else {
      _row(g, t.shThanks);
      _jadeRow(g, t, r.jade);
    }
    g.save();
    return r.ok;
  }

  static Future<void> restore(GameController g, L10n t) async {
    g.audio.sfx('ui_tap');
    final e = await Store.current.restore();
    g.act((s) => s.syncEntitlements(removeAds: e.removeAds ? true : null, immortalCave: e.immortalCave ? true : null,
        starterPack: e.starterPack ? true : null, monthlyUntilMs: e.monthlyUntilMs));
    _row(g, t.shRestored);
  }

  /// Plays a rewarded ad (or grants at once with Remove Ads) and applies its reward.
  /// [dungeon]: the dungeon for an entry ad; [slot]: the worker for a speed-up.
  static Future<bool> watchAd(GameController g, L10n t, String placement, {String? dungeon, int? slot}) async {
    final why = g.sim.adBlockReason(placement, dungeon: dungeon, slot: slot);
    if (why != null) {
      g.audio.sfx('ui_error');
      _row(g, why == 'capped' ? t.shAdCapped : t.shAdLater, icon: 'error');
      g.act((_) {});
      return false;
    }
    final earned = g.sim.adsInstant || await Ads.current.show(placement);
    if (!earned) {
      if (Ads.current.lastUnavailable) _row(g, t.shAdNone, icon: 'error');
      return false;
    }
    late GrantResult r;
    g.act((s) => r = s.grantAd(placement, dungeon: dungeon, slot: slot), sfx: 'ui_claim');
    if (r.ok) {
      _gains(g, {'stones': r.stones, ...r.items});
    }
    g.save();
    return r.ok;
  }

  /// A Jade-shop buy; false (and a lane row) when short of Jade or capped.
  static bool jadeBuy(GameController g, L10n t, String id, {String? dungeon, int? slot}) {
    final price = g.sim.jadeShopPrice(id) ?? 0;
    if (g.state.jade < price) {
      g.audio.sfx('ui_error');
      _row(g, t.shShortJade, icon: 'error');
      g.act((_) {});
      return false;
    }
    late bool ok;
    g.act((s) => ok = s.jadeShopBuy(id, dungeon: dungeon, slot: slot), sfx: 'ui_claim');
    if (!ok) {
      g.audio.sfx('ui_error');
      _row(g, t.shCantBuy, icon: 'error');
    }
    g.save();
    return ok;
  }
}
