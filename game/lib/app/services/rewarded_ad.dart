// Rewarded ads (05-Monetization placements): the call used by F03 (+10% chance), F21 (retry now) and
// F61 (offline ×2). It goes through the ads service (services/ads.dart); players who own Remove Ads get
// the reward at once with no video ([instant], set by the controller from `Sim.adsInstant`).

import 'dart:async';
import 'ads.dart';

/// True when the player owns Remove Ads (wired by the controller).
bool Function() instant = () => false;

/// Shows the rewarded ad for [placement] and completes with true when the reward is earned.
Future<bool> showRewardedAd(String placement) async => instant() || await Ads.current.show(placement);
