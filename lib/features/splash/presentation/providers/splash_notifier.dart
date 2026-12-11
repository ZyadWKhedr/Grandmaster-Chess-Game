import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:grandmaster_chess/core/providers/ad_provider.dart';
import 'package:grandmaster_chess/features/splash/presentation/providers/splash_state.dart';

class SplashNotifier extends StateNotifier<SplashState> {
  final Ref _ref;
  Timer? _minTimer;
  Timer? _maxTimer;

  SplashNotifier(this._ref) : super(const SplashState()) {
    _initialize();
  }

  void _initialize() {
    _loadAds();
    _startTimers();
  }

  Future<void> _loadAds() async {
    try {
      final bannerNotifier = _ref.read(bannerAdProvider.notifier);
      unawaited(bannerNotifier.loadAd());
      _ref.read(interstitialAdProvider).loadAd();

      await Future.delayed(const Duration(milliseconds: 250));

      if (mounted) {
        state = state.copyWith(
          adsLoaded: true,
          status: state.minTimeElapsed
              ? SplashStatus.ready
              : SplashStatus.adsLoaded,
        );
      }
    } catch (_) {
      if (mounted) {
        state = state.copyWith(
          adsLoaded: true,
          status: state.minTimeElapsed
              ? SplashStatus.ready
              : SplashStatus.adsLoaded,
        );
      }
    }
  }

  void _startTimers() {
    _minTimer = Timer(const Duration(milliseconds: 950), () {
      if (mounted) {
        state = state.copyWith(
          minTimeElapsed: true,
          status: state.adsLoaded ? SplashStatus.ready : state.status,
        );
      }
    });

    _maxTimer = Timer(const Duration(milliseconds: 1150), () {
      if (mounted && !state.isReady) {
        state = state.copyWith(
          adsLoaded: true,
          minTimeElapsed: true,
          status: SplashStatus.ready,
        );
      }
    });
  }

  @override
  void dispose() {
    _minTimer?.cancel();
    _maxTimer?.cancel();
    super.dispose();
  }
}

final splashProvider =
    StateNotifierProvider.autoDispose<SplashNotifier, SplashState>((ref) {
  return SplashNotifier(ref);
});
