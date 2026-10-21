// Rewarded ads (05-Monetization placements): the older call used by F03 (+10% chance) and F21 (retry
// now). It goes through the ads service (services/ads.dart), whose dev fake grants at once until
// google_mobile_ads is wired in S5.

import 'dart:async';
import 'ads.dart';

/// Shows the rewarded ad for [placement] and completes with true when the reward is earned.
Future<bool> showRewardedAd(String placement) => Ads.current.show(placement);
