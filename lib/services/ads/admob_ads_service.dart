import 'dart:async';
import 'dart:io' show Platform;

import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ads_service.dart';

/// Real rewarded ads through Google AdMob.
///
/// Your own Android ids go in `release.json` (ADMOB_APP_ID and
/// ADMOB_REWARDED_ID). While they are empty the build uses Google's public TEST
/// ids, which show ads marked "Test Ad" and earn nothing. iOS is not prepared
/// for release and always uses the test unit.
class AdMobAdsService extends AdsService {
  // https://developers.google.com/admob/android/test-ads
  static const String _androidTestUnit = 'ca-app-pub-3940256099942544/5224354917';
  static const String _iosTestUnit = 'ca-app-pub-3940256099942544/1712485313';
  static const String _androidOwnUnit = String.fromEnvironment('ADMOB_REWARDED_ID');

  RewardedAd? _ad;
  bool _loading = false;
  bool _started = false;
  Future<void>? _starting;

  String get _unit {
    if (Platform.isIOS) return _iosTestUnit;
    return _androidOwnUnit.isEmpty ? _androidTestUnit : _androidOwnUnit;
  }

  @override
  Future<void> initialize() => preload();

  /// Asks for consent where the law requires it, then starts the SDK. If ads
  /// may not be requested yet (no answer, no network) the next call tries again.
  Future<void> _start() async {
    if (_started) return;
    try {
      // Test ids have no consent message behind them, so asking would only fail.
      if (_androidOwnUnit.isNotEmpty) {
        await _gatherConsent();
        if (!await ConsentInformation.instance.canRequestAds()) return;
      }
      await MobileAds.instance.initialize();
      _started = true;
    } finally {
      _starting = null;
    }
  }

  Future<void> _gatherConsent() {
    final done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) => finish()),
      (_) => finish(),
    );
    return done.future;
  }

  @override
  Future<bool> needsPrivacyOptions() async =>
      await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
      PrivacyOptionsRequirementStatus.required;

  @override
  Future<void> showPrivacyOptions() => ConsentForm.showPrivacyOptionsForm((_) {});

  @override
  bool get isReady => _ad != null;

  @override
  Future<void> preload() async {
    await (_starting ??= _start());
    if (!_started || _ad != null || _loading) return;
    _loading = true;
    final done = Completer<void>();
    RewardedAd.load(
      adUnitId: _unit,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _ad = ad;
          _loading = false;
          done.complete();
        },
        onAdFailedToLoad: (_) {
          _loading = false;
          done.complete();
        },
      ),
    );
    await done.future;
  }

  @override
  Future<AdShowResult> showOne() async {
    final ad = _ad;
    if (ad == null) return AdShowResult.unavailable;
    _ad = null;
    final closed = Completer<AdShowResult>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        if (!closed.isCompleted) {
          closed.complete(earned ? AdShowResult.completed : AdShowResult.dismissed);
        }
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        if (!closed.isCompleted) closed.complete(AdShowResult.unavailable);
      },
    );
    ad.show(onUserEarnedReward: (_, __) => earned = true);
    return closed.future;
  }
}
