import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ads_service.dart';
import 'admob_stub.dart' if (dart.library.io) 'admob_factory.dart';
import 'mock_ads_service.dart';

/// Whether to use real AdMob ads. [mode] is `--dart-define=ADS=...`: `admob` or
/// `mock` force the choice; otherwise Android release builds use AdMob and
/// everything else (debug, desktop, web, tests) uses the mock.
bool usesAdMob({required String mode, required bool release, required TargetPlatform platform, bool web = false}) {
  if (mode == 'admob') return true;
  if (mode == 'mock') return false;
  return release && !web && platform == TargetPlatform.android;
}

final adsServiceProvider = Provider<AdsService>((ref) {
  final real = usesAdMob(
    mode: const String.fromEnvironment('ADS'),
    release: kReleaseMode,
    platform: defaultTargetPlatform,
    web: kIsWeb,
  );
  return real ? createAdMobService() : MockAdsService();
});
