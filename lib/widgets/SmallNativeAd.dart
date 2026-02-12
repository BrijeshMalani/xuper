import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../utils/common.dart';

class SmallNativeAd extends StatefulWidget {
  const SmallNativeAd({super.key});

  @override
  State<SmallNativeAd> createState() => _SmallNativeAdState();
}

class _SmallNativeAdState extends State<SmallNativeAd>
    with SingleTickerProviderStateMixin {
  NativeAd? _nativeAd;
  bool _isAdLoaded = false;
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _slideAnimation =
        Tween<Offset>(
          begin: const Offset(0.0, 1.0), // Start from bottom
          end: Offset.zero, // End at normal position
        ).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );
    _loadNativeAdSmall();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nativeAd?.dispose();
    super.dispose();
  }

  void _loadNativeAdSmall() {
    _nativeAd = NativeAd(
      adUnitId: Common.native_ad_id,
      factoryId: 'smallNative',
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isAdLoaded = true;
          });
          // Start slide-up animation when ad loads
          _animationController.forward();
        },
        onAdFailedToLoad: (ad, error) {
          print('Native ad failed to load: ${error.message}');
          setState(() {
            _isAdLoaded = false;
          });
          ad.dispose();
          _nativeAd = null;
        },
        onAdClosed: (ad) {
          ad.dispose();
          _nativeAd = null;
          _isAdLoaded = false;
        },
      ),
    )..load();
  }

  @override
  Widget build(BuildContext context) {
    if (Common.inAppPurchase ||
        !Common.addOnOff ||
        Common.native_ad_id.isEmpty) {
      return const SizedBox.shrink();
    }
    return _isAdLoaded && _nativeAd != null
        ? SlideTransition(
            position: _slideAnimation,
            child: Container(height: 150, child: AdWidget(ad: _nativeAd!)),
          )
        : SizedBox();
  }
}
