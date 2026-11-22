// The player's store country for the Fortune Wheel's paid-spin rule (05-Monetization: no Jade spins in
// Belgium or the Netherlands, "region check on the store country"). The store service fills
// [Region.storeCountry] from the Google Play storefront (RevenueCat, services/store.dart); until it
// answers (or on web) the device's locales stand in, and any preferred locale in Belgium or the
// Netherlands counts (a Belgian phone set to en-US still has nl-BE or fr-BE in its list).
// Dev builds take `?region=BE` to test the block.

import 'dart:ui' show PlatformDispatcher;
import '../../core/data.dart' show paidSpinsAllowed;
import '../env.dart';

abstract final class Region {
  /// Set by the store service once it knows the storefront country (ISO 3166 alpha-2).
  static String? storeCountry;

  static String? get current {
    if (Env.current.debugTools) {
      final q = Uri.base.queryParameters['region'];
      if (q != null && q.isNotEmpty) return q.toUpperCase();
    }
    final store = storeCountry;
    if (store != null && store.isNotEmpty) return store.toUpperCase();
    final countries = [
      for (final l in PlatformDispatcher.instance.locales)
        if ((l.countryCode ?? '').isNotEmpty) l.countryCode!.toUpperCase(),
    ];
    // no store answer yet: a blocked country anywhere in the device's languages wins
    return countries.where((c) => !paidSpinsAllowed(c)).firstOrNull ??
        countries.firstOrNull ??
        PlatformDispatcher.instance.locale.countryCode?.toUpperCase();
  }
}
