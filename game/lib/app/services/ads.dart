// Rewarded ads (M1-PLAN §5.2, 05-Monetization placements). Screens call `Ads.current.show(placement)`
// and grant through the core (`Sim.grantAd`) only when it completes with true (AdMob's
// onUserEarnedReward). Android uses [AdMobAds]: one rewarded unit per placement, loaded on first use and
// reloaded after each show; the UMP consent message (GDPR / US states) runs before the first ad request,
// which is the first time the player asks for an ad (no ads before 10:00 of play, so never at launch).
// The dev flavour always uses Google's test units. Dev web builds and tests keep the fake, which "plays"
// at once; a prod build off Android gets [NoAds] (no ad, no reward).
//
// RevenueCat ad tracking (purchases_admob_flutter, the AdMob adapter): ads load and show through
// `RevenueCatAdMob.loadAndTrackRewardedAd` / `showAndTrack`, which report loaded, displayed, opened,
// revenue (AdMob paid event; needs impression-level ad revenue on in AdMob), failed-to-load and reward
// earned to RevenueCat automatically, per placement. Events only count once Purchases is configured
// (Store.init at launch, before the first ad). The adapter pins google_mobile_ads to 8.x.
//
// AdMob app id: AndroidManifest meta-data from the `admobAppId` placeholder (android/app/build.gradle.kts,
// test id on dev, the real one on prod).

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:purchases_admob_flutter/purchases_admob_flutter.dart';
import '../env.dart';
import 'telemetry.dart';

abstract class AdsService {
  /// Shows the rewarded ad for [placement]; true when the reward was earned.
  Future<bool> show(String placement);
  /// The last [show] found no ad to play (no fill, offline, consent refused), as opposed to the player
  /// closing it early.
  bool get lastUnavailable => false;
  /// GDPR / US-states players must be able to change their ad consent (Settings).
  Future<bool> privacyOptionsRequired() async => false;
  Future<void> showPrivacyOptions() async {}
}

class FakeAds extends AdsService {
  @override
  Future<bool> show(String placement) async => true;
}

/// No ad network (a prod build off Android): every ad is unavailable, so nothing is granted for free.
class NoAds extends AdsService {
  @override
  Future<bool> show(String placement) async => false;
  @override
  bool get lastUnavailable => true;
}

abstract final class Ads {
  static AdsService current = FakeAds();

  static void init() {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      if (!Env.current.isDev) current = NoAds();
      return;
    }
    current = AdMobAds();
  }
}

/// AdMob rewarded unit ids (public ids, not secrets). Placements without their own unit (quest reroll,
/// tribulation retry) share the speed-up unit.
const _units = {
  'offline_x2': 'ca-app-pub-8621446085621887/9500280486',
  'bt_bonus': 'ca-app-pub-8621446085621887/4655147910',
  'dungeon_entry': 'ca-app-pub-8621446085621887/9667801444',
  'qi_surge': 'ca-app-pub-8621446085621887/2139123227',
  'speedup': 'ca-app-pub-8621446085621887/8512959884',
  'daily_chest': 'ca-app-pub-8621446085621887/2958922867',
};
const _testUnit = 'ca-app-pub-3940256099942544/5224354917'; // Google's rewarded test unit

class AdMobAds extends AdsService {
  bool _ready = false; // consent resolved and the SDK started
  Future<bool>? _starting;
  final Map<String, RewardedAd> _loaded = {};
  bool _unavailable = false;

  @override
  bool get lastUnavailable => _unavailable;

  /// Screens that name their placement differently share the matching unit.
  static const _alias = {'breakthrough_chance': 'bt_bonus'};
  static String _name(String placement) => _alias[placement] ?? placement;
  String _unit(String placement) => Env.current.isDev ? _testUnit : (_units[_name(placement)] ?? _units['speedup']!);

  /// UMP consent update (shows the GDPR / US-states form when required), then MobileAds.initialize.
  Future<bool> _start() => _starting ??= () async {
        final done = Completer<void>();
        ConsentInformation.instance.requestConsentInfoUpdate(ConsentRequestParameters(), () async {
          await ConsentForm.loadAndShowConsentFormIfRequired((err) {
            if (err != null) debugPrint('consent form: ${err.message}');
          });
          if (!done.isCompleted) done.complete();
        }, (err) {
          debugPrint('consent info: ${err.message}');
          if (!done.isCompleted) done.complete();
        });
        await done.future;
        if (!await ConsentInformation.instance.canRequestAds()) {
          _starting = null; // ask again next time
          return false;
        }
        await MobileAds.instance.initialize();
        _ready = true;
        return true;
      }();

  Future<RewardedAd?> _load(String placement) async {
    final c = Completer<RewardedAd?>();
    RevenueCatAdMob.loadAndTrackRewardedAd(
      adUnitId: _unit(placement),
      request: const AdRequest(),
      placement: _name(placement), // stable placement names on RevenueCat's Ads page
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => c.isCompleted ? ad.dispose() : c.complete(ad),
        onAdFailedToLoad: (err) {
          debugPrint('rewarded $placement failed to load: ${err.code} ${err.message}');
          if (!c.isCompleted) c.complete(null);
        },
      ),
    );
    return c.future.timeout(const Duration(seconds: 12), onTimeout: () => null);
  }

  void _preload(String placement) {
    if (!_ready || _loaded.containsKey(placement)) return;
    unawaited(_load(placement).then((ad) {
      if (ad != null) _loaded[placement] = ad;
    }));
  }

  @override
  Future<bool> show(String placement) async {
    _unavailable = false;
    try {
      if (!_ready && !await _start()) {
        _unavailable = true;
        return false;
      }
      final ad = _loaded.remove(placement) ?? await _load(placement);
      if (ad == null) {
        _unavailable = true;
        return false;
      }
      var earned = false;
      final closed = Completer<bool>();
      ad.setTrackingFullScreenContentCallback(FullScreenContentCallback(
        onAdDismissedFullScreenContent: (a) {
          a.dispose();
          if (!closed.isCompleted) closed.complete(earned);
        },
        onAdFailedToShowFullScreenContent: (a, err) {
          a.dispose();
          _unavailable = true;
          if (!closed.isCompleted) closed.complete(false);
        },
      ));
      await ad.showAndTrack(onUserEarnedReward: (_, _) => earned = true);
      final r = await closed.future;
      _preload(placement); // the next one is ready when the player comes back for it
      return r;
    } catch (e, st) {
      Telemetry.nonFatal(e, st, 'rewarded ad $placement');
      _unavailable = true;
      return false;
    }
  }

  @override
  Future<bool> privacyOptionsRequired() async {
    try {
      return await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> showPrivacyOptions() => ConsentForm.showPrivacyOptionsForm((err) {
        if (err != null) debugPrint('privacy options: ${err.message}');
      });
}
