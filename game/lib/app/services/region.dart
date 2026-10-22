// The player's store country for the Fortune Wheel's paid-spin rule (05-Monetization: no Jade spins in
// Belgium or the Netherlands, "region check on the store country"). S5 swaps in the store's country
// (Google Play billing / RevenueCat storefront); until then the device locale's country stands in.
// Dev builds take `?region=BE` to test the block.

import 'dart:ui' show PlatformDispatcher;
import '../env.dart';

abstract final class Region {
  /// Set by the store service once it knows the storefront country (ISO 3166 alpha-2).
  static String? storeCountry;

  static String? get current {
    if (Env.current.debugTools) {
      final q = Uri.base.queryParameters['region'];
      if (q != null && q.isNotEmpty) return q.toUpperCase();
    }
    return storeCountry ?? PlatformDispatcher.instance.locale.countryCode?.toUpperCase();
  }
}
