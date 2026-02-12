import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/common.dart';
import '../services/ad_manager.dart';
import '../services/api_service.dart';
import '../services/app_open_ad_manager.dart';
import '../utils/initialization_helper.dart';
import '../widgets/NativeAdService.dart';
import '../widgets/SmallNativeAdService.dart';
import '../widgets/animated_background.dart';
import 'main_navigation.dart';
import 'intro_screen.dart';

class SplashActivity extends StatefulWidget {
  const SplashActivity({super.key});

  @override
  State<SplashActivity> createState() => _SplashActivityState();
}

class _SplashActivityState extends State<SplashActivity>
    with TickerProviderStateMixin {
  final _initializationHelper = InitializationHelper();
  late AnimationController _logoController;
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoRotationAnimation;
  late Animation<double> _fadeAnimation;
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  Future<void> _initialize() async {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _initializationHelper.initialize();
    });
  }

  final AppOpenAdManager _appOpenAdManager = AppOpenAdManager();

  @override
  void initState() {
    super.initState();

    // Logo animation controller
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _logoScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );

    _logoRotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeInOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeIn),
      ),
    );

    // Progress animation controller
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4500),
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );

    // Start animations
    _logoController.forward();
    _progressController.forward();

    // Initialize app
    _initialize();
    setupRemoteConfig();

    // Navigate to intro or main screen
    Timer(const Duration(milliseconds: 5000), () {
      _checkIntroStatus();
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  Future<void> _checkIntroStatus() async {
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final introCompleted = prefs.getBool('intro_completed') ?? false;

    // Show app open ad on app start if enabled
    if (mounted && Common.addOnOff && !Common.inAppPurchase) {
      print('Attempting to show app open ad on app start');
      _appOpenAdManager.showAdWithCallback(
        onAdDismissed: () {
          print('App open ad dismissed, navigating...');
          // Navigate after ad is dismissed
          if (mounted) {
            Navigator.of(context).pushReplacement(
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    introCompleted
                    ? const MainNavigation()
                    : const IntroActivity(),
                transitionDuration: const Duration(milliseconds: 800),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                      return FadeTransition(opacity: animation, child: child);
                    },
              ),
            );
          }
        },
      );
    } else {
      print('App open ad conditions not met - navigating directly');
      // Navigate immediately if ads are disabled or not available
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                introCompleted ? const MainNavigation() : const IntroActivity(),
            transitionDuration: const Duration(milliseconds: 800),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
          ),
        );
      }
    }
  }

  Future<void> setupRemoteConfig() async {
    try {
      final data = await AppDataService.fetchAppData();
      print('API Response: $data');

      if (data != null) {
        if (data.rewardedFull.isNotEmpty) {
          print('Setting privacy policy: ${data.rewardedFull}');
          Common.privacy_policy = data.rewardedFull;
        }
        if (data.rewardedFull2.isNotEmpty) {
          print('Setting terms and conditions: ${data.rewardedFull2}');
          Common.terms_conditions = data.rewardedFull2;
        }
        if (data.startAppFull.isNotEmpty) {
          print('Setting playstore link: ${data.startAppFull}');
          Common.playstore_link = data.startAppFull;
        }
        if (data.gamezopId.isNotEmpty) {
          print('Interstitial show count: ${data.gamezopId}');
          Common.ads_int_open_count = int.parse(data.gamezopId);
        }
        if (data.rewardedFull1.isNotEmpty) {
          print('Ads Open Count: ${data.rewardedFull1}');
          Common.ads_open_qreka_count = data.rewardedFull1;
        }
        if (data.startAppNative.isNotEmpty) {
          print('video show: ${data.startAppNative}');
          Common.showvideos = data.startAppNative;
        }
        if (data.startAppId.isNotEmpty) {
          print('Ads Open qreka Count: ${data.startAppId}');
          // Common.ads_open_qreka_count = data.startAppId;
        }
        if (data.startAppRewarded.isNotEmpty) {
          print('Ads open area: ${data.startAppRewarded}');
          Common.adsopen = data.startAppRewarded;
        }

        if (data.qurekaId.isNotEmpty) {
          print('qureka link: ${data.qurekaId}');
          Common.Qurekaid = data.qurekaId;
        }
        if (data.fbId.isNotEmpty) {
          print('qureka button show: ${data.fbId}');
          Common.QurekaButtonShow = data.fbId;
        }
        if (data.fbFull.isNotEmpty) {
          print('Apple app bundle Id: ${data.fbFull}');
          Common.appBundleId = data.fbFull;
        }
        //Google ads
        if (data.admobId.isNotEmpty) {
          print('Setting banner ad ID: ${data.admobId}');
          Common.bannar_ad_id = data.admobId;
          // Common.bannar_ad_id = "ca-app-pub-3940256099942544/6300978111";
        }
        if (data.admobFull.isNotEmpty) {
          print('Setting interstitial ad ID: ${data.admobFull}');
          Common.interstitial_ad_id = data.admobFull;
          // Common.interstitial_ad_id = "ca-app-pub-3940256099942544/1033173712";
        }
        if (data.admobFull1.isNotEmpty) {
          print('Setting interstitial ad ID1: ${data.admobFull1}');
          Common.interstitial_ad_id1 = data.admobFull1;
          // Common.interstitial_ad_id1 = "ca-app-pub-3940256099942544/1033173712";
        }
        if (data.admobFull2.isNotEmpty) {
          print('Setting interstitial ad ID2: ${data.admobFull2}');
          Common.interstitial_ad_id2 = data.admobFull2;
        }
        if (data.admobNative.isNotEmpty) {
          print('Setting native ad ID: ${data.admobNative}');
          Common.native_ad_id = data.admobNative;
          // Common.native_ad_id = "ca-app-pub-3940256099942544/2247696110";
        }
        if (data.rewardedInt.isNotEmpty) {
          print('Setting app open ad ID: ${data.rewardedInt}');
          Common.app_open_ad_id = data.rewardedInt;
          // Common.app_open_ad_id = "ca-app-pub-3940256099942544/9257395921";
        }
      }

      // Initialize Mobile Ads SDK
      try {
        await MobileAds.instance.initialize();
        print('MobileAds initialized successfully in splash screen');
      } catch (e) {
        print('Error initializing MobileAds in splash screen: $e');
      }

      Common.addOnOff = true;

      try {
        // Initialize only the necessary ad services
        AdManager().initialize();
        SmallNativeAdService().initialize();
        NativeAdService().initialize();
      } catch (e) {
        print('Error initializing ad services: $e');
      }
    } catch (e) {
      print('Error in setupRemoteConfig: $e');
      // Initialize MobileAds even if API fails
      try {
        await MobileAds.instance.initialize();
      } catch (initError) {
        print('Error initializing MobileAds after API failure: $initError');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),
              // Animated App Icon with glassmorphism
              AnimatedBuilder(
                animation: _logoController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _logoScaleAnimation.value,
                    child: Transform.rotate(
                      angle: _logoRotationAnimation.value * 0.1,
                      child: Opacity(
                        opacity: _fadeAnimation.value,
                        child: Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF2196F3),
                                Color(0xFF1976D2),
                                Color(0xFF1565C0),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(35),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF2196F3).withOpacity(0.6),
                                blurRadius: 40,
                                spreadRadius: 10,
                                offset: const Offset(0, 15),
                              ),
                              BoxShadow(
                                color: const Color(0xFF2196F3).withOpacity(0.3),
                                blurRadius: 60,
                                spreadRadius: 20,
                                offset: const Offset(0, 25),
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Inner glow effect
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(35),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.3),
                                    width: 2,
                                  ),
                                ),
                              ),
                              // Icon with gradient
                              ShaderMask(
                                shaderCallback: (bounds) =>
                                    const LinearGradient(
                                      colors: [Colors.white, Colors.white70],
                                    ).createShader(bounds),
                                child: const Icon(
                                  Icons.movie,
                                  size: 80,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),
              // App Title with fade animation
              AnimatedBuilder(
                animation: _fadeAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: _fadeAnimation.value,
                    child: Column(
                      children: [
                        Text(
                          'Your Entertainment Hub',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white.withOpacity(0.95),
                            letterSpacing: 2,
                            shadows: [
                              Shadow(
                                color: const Color(0xFF2196F3).withOpacity(0.5),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Movies • Series • Entertainment',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.7),
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const Spacer(flex: 3),
              // Professional loading indicator
              AnimatedBuilder(
                animation: _progressAnimation,
                builder: (context, child) {
                  return Column(
                    children: [
                      Container(
                        width: 250,
                        height: 4,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.white.withOpacity(0.1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 5,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: _progressAnimation.value,
                            backgroundColor: Colors.transparent,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              const Color(0xFF2196F3),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${(_progressAnimation.value * 100).toInt()}%',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.6),
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}
