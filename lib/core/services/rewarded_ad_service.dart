import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:grandmaster_chess/core/constants/app_ads_config.dart';

class RewardedAdService {
  RewardedAd? _rewardedAd;
  int _loadAttempts = 0;
  static const int _maxLoadAttempts = 3;
  static const bool _isTestMode = false;

  static const _testAndroid = 'ca-app-pub-3940256099942544/5224354917';
  static const _testIos = 'ca-app-pub-3940256099942544/1712485313';

  String get _adUnitId {
    if (_isTestMode) {
      return Platform.isAndroid ? _testAndroid : _testIos;
    }
    return AppAdsConfig.rewardedAdUnitId;
  }

  bool get isAdReady => _rewardedAd != null;

  void loadAd() {
    if (!AppAdsConfig.adsEnabled) return;
    RewardedAd.load(
      adUnitId: _adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _loadAttempts = 0;
        },
        onAdFailedToLoad: (error) {
          debugPrint('RewardedAd failed to load: $error');
          _rewardedAd = null;
          _loadAttempts++;
          if (_loadAttempts < _maxLoadAttempts) {
            loadAd();
          }
        },
      ),
    );
  }

  Future<bool> showRewardedAd() async {
    if (!AppAdsConfig.adsEnabled) return false;
    final ad = _rewardedAd;
    if (ad == null) {
      loadAd();
      return false;
    }

    final completer = Completer<bool>();
    var earned = false;
    _rewardedAd = null;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        loadAd();
        if (!completer.isCompleted) completer.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        loadAd();
        if (!completer.isCompleted) completer.complete(false);
      },
    );

    await ad.show(
      onUserEarnedReward: (_, __) {
        earned = true;
      },
    );

    return completer.future;
  }

  void dispose() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
  }
}

final rewardedAdServiceProvider = Provider<RewardedAdService>((ref) {
  final service = RewardedAdService()..loadAd();
  ref.onDispose(service.dispose);
  return service;
});
