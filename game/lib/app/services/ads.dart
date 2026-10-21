// Rewarded ads (M1-PLAN §5.2, 05-Monetization placements). Screens call `Ads.current.show(placement)`
// and grant through the core (`Sim.grantAd`) only when it completes with true (AdMob's
// onUserEarnedReward). S5 swaps in a google_mobile_ads implementation: one rewarded unit per
// placement, preloaded, UMP consent the first time a placement unlocks. Until then the dev fake
// "plays" every ad at once.

abstract class AdsService {
  /// Shows the rewarded ad for [placement]; true when the reward was earned.
  Future<bool> show(String placement);
}

class FakeAds implements AdsService {
  @override
  Future<bool> show(String placement) async => true;
}

abstract final class Ads {
  static AdsService current = FakeAds();
}
