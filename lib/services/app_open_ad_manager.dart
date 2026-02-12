import 'dart:ui';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../utils/common.dart';

class AppOpenAdManager {
  static final AppOpenAdManager _instance = AppOpenAdManager._internal();
  factory AppOpenAdManager() => _instance;
  AppOpenAdManager._internal();

  AppOpenAd? _appOpenAd;
  bool _isShowingAd = false;

  bool get isAdLoaded => _appOpenAd != null;

  void loadAd() {
    AppOpenAd.load(
      adUnitId: Common.app_open_ad_id,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          print("AppOpenAdLoaded");
          _appOpenAd = ad;
        },
        onAdFailedToLoad: (error) {
          print('AppOpenAd failed to load: $error');
        },
      ),
      // orientation: AppOpenAd.orientationPortrait,
    );
  }

  void showAdIfAvailable() async {
    if (_isShowingAd) {
      print('AppOpenAd: Ad is already showing');
      return;
    }

    if (_appOpenAd == null) {
      print('AppOpenAd: Ad not loaded, loading now...');
      loadAd();
      return;
    }

    try {
      _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdShowedFullScreenContent: (ad) {
          _isShowingAd = true;
          print('AppOpenAd: Ad showed successfully');
        },
        onAdDismissedFullScreenContent: (ad) {
          print('AppOpenAd: Ad dismissed');
          _isShowingAd = false;
          _appOpenAd = null;
          loadAd(); // Preload next ad
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          print('AppOpenAd: Failed to show ad: $error');
          _isShowingAd = false;
          _appOpenAd = null;
          loadAd();
        },
      );

      await _appOpenAd!.show();
    } catch (e) {
      print('AppOpenAd: Error showing ad: $e');
      _isShowingAd = false;
      _appOpenAd = null;
      loadAd();
    }
  }

  void showAdWithCallback({required VoidCallback onAdDismissed}) async {
    if (_appOpenAd == null || _isShowingAd) {
      onAdDismissed();
      return;
    }

    _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) => _isShowingAd = true,
      onAdDismissedFullScreenContent: (ad) {
        _isShowingAd = false;
        _appOpenAd = null;
        loadAd();
        onAdDismissed();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        print("AdError----- $error");
        _isShowingAd = false;
        _appOpenAd = null;
        loadAd();
        onAdDismissed();
      },
    );

    _appOpenAd!.show();
  }
}
