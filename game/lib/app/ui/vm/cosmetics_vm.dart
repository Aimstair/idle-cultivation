// Player actions and display helpers for the M2 cosmetics slice (F35 Cosmetics, F58 Event, F59
// Fortune Wheel, the live F57 rows): every buy goes through the core (`buyCosmetic`, `eventShopBuy`,
// `spinWheel`, `buyBoost` ... on the Jade ledger) and reports as an F71 lane row. The wheel passes the
// store country (services/region.dart) so Belgium and the Netherlands never get Jade spins.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../services/region.dart';
import '../kit/kit.dart';
import '../modals/modal_queue.dart';
import '../modals/toast_center.dart';

abstract final class CosmActions {
  static String? get region => Region.current;

  static void row(GameController g, String text, {String icon = 'gift'}) => g.modals.addRow(LaneRow('notice', text, icon: icon));

  static void _fail(GameController g, String text) {
    g.audio.sfx('ui_error');
    row(g, text, icon: 'error');
    g.act((_) {});
  }

  static bool buy(GameController g, L10n t, String id) {
    final price = g.sim.cosmeticPrice(id);
    if (price == null) return false;
    if (g.state.jade < price) {
      _fail(g, t.shShortJade);
      return false;
    }
    late bool ok;
    g.act((s) {
      ok = s.buyCosmetic(id);
      if (ok) s.equipCosmetic(id);
    }, sfx: 'ui_claim');
    if (ok) row(g, t.cosOwnedNow(cosmeticName(t, id)));
    g.save();
    return ok;
  }

  static void equip(GameController g, String id) {
    g.act((s) => s.equipCosmetic(id), sfx: 'ui_tap');
    g.save();
  }

  static void shopBuy(GameController g, L10n t, String id) {
    final why = g.sim.eventShopBlock(id);
    if (why != null) {
      _fail(g, why == 'short' ? t.evShortLanterns : why == 'sold' ? t.evSoldOut : t.evEnded);
      return;
    }
    g.act((s) => s.eventShopBuy(id), sfx: 'ui_claim');
    g.save();
  }

  static void topUp(GameController g, L10n t) {
    final why = g.sim.topUpBlock(region: region);
    if (why != null) {
      _fail(g, why == 'short' ? t.shShortJade : why == 'capped' ? t.shAdCapped : t.evTopUpLocked('$topUpLastDays'));
      return;
    }
    g.act((s) => s.eventTopUp(region: region), sfx: 'ui_claim');
    g.save();
  }

  /// Spins [n] times; the prizes come back as lane rows.
  static SpinResult? spin(GameController g, L10n t, int n) {
    late SpinResult r;
    g.act((s) => r = s.spinWheel(n, region: region), sfx: 'ui_claim');
    if (!r.ok) {
      _fail(g, switch (r.why) {
        'inactive' => t.evEnded,
        'region' => t.whRegionNoJade,
        'capped' => t.whCapped('$wheelJadeSpinsPerDay'),
        _ => t.shShortJade,
      });
      return null;
    }
    final sum = <String, double>{};
    for (final p in [...r.prizes, ...r.milestones]) {
      final k = p.kind == 'chase' && !p.duplicate ? 'c:${p.cosmetic}' : p.kind == 'chase' ? 'lanterns' : p.kind;
      sum[k] = (sum[k] ?? 0) + (p.kind == 'stones' ? p.stones : p.amount.toDouble());
    }
    for (final e in sum.entries) {
      if (e.key.startsWith('c:')) {
        row(g, t.cosOwnedNow(cosmeticName(t, e.key.substring(2))));
      } else {
        row(g, '+${fmtNum(e.value)} ${prizeName(t, e.key, g.sim)}');
      }
    }
    g.save();
    return r;
  }

  static void boost(GameController g, L10n t, String id) {
    final why = g.sim.boostBlock(id);
    if (why != null) {
      _fail(g, why == 'short' ? t.shShortJade : why == 'full' ? t.boostFull(t.shHours((boostMaxSeconds / 3600).round())) : t.shAdCapped);
      return;
    }
    g.act((s) => s.buyBoost(id), sfx: 'ui_claim');
    g.save();
  }

  static void adSkip(GameController g, L10n t, String placement, {int? slot}) {
    late GrantResult r;
    g.act((s) => r = s.grantAdWithJade(placement, slot: slot), sfx: 'ui_claim');
    if (!r.ok) {
      _fail(g, r.why == 'capped' ? t.shAdCapped : r.why == 'short' ? t.shShortJade : t.shAdLater);
      return;
    }
    if (r.stones > 0) g.modals.toasts.gainAll(gainsOf({'stones': r.stones})); // flies to the counter (F71A)
    g.save();
  }

  static void finishNow(GameController g, L10n t, int slot) {
    final cost = g.sim.finishNowCost(slot) ?? 0;
    if (g.state.jade < cost) return _fail(g, t.shShortJade);
    g.act((s) => s.finishNow(slot), sfx: 'ui_claim');
    g.save();
  }

  static void cure(GameController g, L10n t) {
    if (g.state.jade < injuryCureJade) return _fail(g, t.shShortJade);
    g.act((s) => s.cureInjuries(), sfx: 'ui_claim');
    g.save();
  }
}

String cosmeticName(L10n t, String id) => cosmeticById(id)?.name ?? id;

String prizeName(L10n t, String kind, Sim sim) => switch (kind) {
      'lanterns' => t.evLanterns,
      'stones' => t.evStones,
      'materials' => items[sim.eventMaterial]?.name ?? kind,
      _ => t.evJade,
    };

/// "1d 13h" / "10d 06h" / "5h 12m" for the event countdown.
String fmtLeft(L10n t, int ms, {bool pad = false}) {
  final m = ms ~/ 60000;
  final d = m ~/ 1440, h = (m % 1440) ~/ 60, mm = m % 60;
  String two(int x) => pad ? x.toString().padLeft(2, '0') : '$x';
  if (d > 0) return t.tuDH('$d', two(h));
  if (h == 0) return t.tuM('$mm');
  return t.tuHM('$h', two(mm));
}

/// The hero's aura colours on Hub, Train, Battle and Gear (05-Monetization: the glow around the hero).
/// The realm aura keeps each screen's own glow; the others tint it with their art colours.
Color? heroAuraColor(Sim sim) {
  final a = sim.wornAura;
  if (a == defaultAura) return null;
  final c = cosmeticById(a)?.colors;
  if (c == null || c.length < 2) return null;
  return Color(c[1]).withAlpha(0xA6);
}

/// Compact amounts on the wheel and event (F59 "×2.5K", "12.5K Stones"): K from 1,000 up, one decimal.
String fmtK(double v) {
  if (v.abs() < 1000) return v.round().toString();
  if (v.abs() >= 1e4) return fmtNum(v);
  final s = (v / 1000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
  return '${s}K';
}
