import 'dart:io';

class AppAdsConfig {
  const AppAdsConfig._();

  /// Master switch to turn all ads (banner, interstitial, rewarded) on or off.
  static const bool adsEnabled = true;

  static String get bannerAdUnitId => Platform.isIOS
      ? 'ca-app-pub-2227439392595568/8422219680'
      : 'ca-app-pub-2227439392595568/4022423258';

  static String get interstitialAdUnitId => Platform.isIOS
      ? 'ca-app-pub-2227439392595568/7137571528'
      : 'ca-app-pub-2227439392595568/2448954300';

  static String get rewardedAdUnitId => Platform.isIOS
      ? 'ca-app-pub-2227439392595568/4759140999'
      : 'ca-app-pub-2227439392595568/1861514919';
}
