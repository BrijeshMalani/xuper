import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:xuper10/screens/movie_details_screen.dart';
import 'package:xuper10/screens/person_details_screen.dart';
import 'package:xuper10/screens/search_screen.dart';
import 'package:xuper10/screens/splash_screen.dart';
import 'package:xuper10/screens/tv_show_details_screen.dart';
import 'package:xuper10/services/app_open_ad_manager.dart';
import 'package:xuper10/utils/common.dart';
import 'package:xuper10/utils/custom_page_transition.dart';
import 'package:xuper10/widgets/NativeAdService.dart';
import 'package:xuper10/widgets/SmallNativeAdService.dart';
import 'helper/TrackingPermissionHelper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  // Request tracking permission with error handling
  try {
    await TrackingPermissionHelper.requestTrackingPermission();
  } catch (e) {
    // Handle errors gracefully - this is expected on Android or when not configured
    print('Tracking permission request failed: $e');
  }

  runApp(const MediaStreamApp());
}

class MediaStreamApp extends StatefulWidget with WidgetsBindingObserver {
  const MediaStreamApp({super.key});

  @override
  State<MediaStreamApp> createState() => _MediaStreamAppState();
}

class _MediaStreamAppState extends State<MediaStreamApp>
    with WidgetsBindingObserver {
  final AppOpenAdManager _appOpenAdManager = AppOpenAdManager();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Initialize native ad service safely
    _initializeAds();
  }

  void _initializeAds() async {
    try {
      // Only initialize ads if they are enabled and IDs are provided
      if (Common.addOnOff && Common.native_ad_id.isNotEmpty) {
        SmallNativeAdService().initialize();
        NativeAdService().initialize();
      } else {
        print('Ads disabled or no ad IDs provided, skipping ad initialization');
      }

      // Load app open ad if enabled and ID is provided
      if (Common.addOnOff &&
          !Common.inAppPurchase &&
          Common.app_open_ad_id.isNotEmpty) {
        // _appOpenAdManager.loadAd();
      }
    } catch (e) {
      print('Error initializing ads: $e');
      // Continue without ads if initialization fails
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // App is going to background
      Common.isAppInBackground = true;
    } else if (state == AppLifecycleState.resumed) {
      // App is resuming from background
      if (!Common.inAppPurchase &&
          Common.addOnOff &&
          Common.isAppInBackground &&
          Common.app_open_ad_id.isNotEmpty) {
        if (!_recentlyShownInterstitial()) {
          // Add a small delay to ensure app is fully resumed before showing ad
          Future.delayed(const Duration(milliseconds: 300), () {
            try {
              _appOpenAdManager.showAdIfAvailable();
            } catch (e) {
              print('Error showing app open ad: $e');
            }
          });
        }
      }
      // Reset background flag after handling resume
      Common.isAppInBackground = false;
    }
  }

  bool _recentlyShownInterstitial() {
    // Check if recently opened flag is true
    if (Common.recentlyOpened) {
      return true;
    }

    // Check if interstitial ad was shown within the last 15 seconds
    if (Common.lastInterstitialAdTime != null) {
      final timeSinceLastAd = DateTime.now().difference(
        Common.lastInterstitialAdTime!,
      );
      if (timeSinceLastAd.inSeconds < 15) {
        return true;
      }
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    FirebaseAnalytics analytics = FirebaseAnalytics.instance;
    return MaterialApp(
      title: 'Peliculas TV Finder : y series',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: CustomPageTransitionBuilder(),
            TargetPlatform.iOS: CustomPageTransitionBuilder(),
          },
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2196F3),
          // Blue
          brightness: Brightness.dark,
          primary: const Color(0xFF2196F3),
          // Blue
          secondary: const Color(0xFF1976D2),
          // Darker Blue
          tertiary: const Color(0xFF42A5F5),
          // Light Blue
          surface: Colors.black,
          onSurface: Colors.white,
          onPrimary: Colors.white,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: Colors.black,
          selectedItemColor: const Color(0xFF2196F3),
          // Blue
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1A1A1A), // Dark gray/black
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(
              color: Color(0xFF2196F3),
              width: 1,
            ), // Blue border
          ),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white, fontSize: 16),
          bodyMedium: TextStyle(color: Colors.white70, fontSize: 14),
          titleLarge: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
          titleMedium: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
      ),
      home: const SplashActivity(),
      navigatorObservers: [
        FirebaseAnalyticsObserver(analytics: analytics), // ✅ track navigation
      ],
      routes: {
        '/movie-details': (context) {
          final args = ModalRoute.of(context)!.settings.arguments;
          return MovieDetailsActivity(movieId: args as int);
        },
        '/person-details': (context) {
          final args = ModalRoute.of(context)!.settings.arguments;
          return PersonDetailsActivity(personId: args as int);
        },
        '/tv-details': (context) {
          final args = ModalRoute.of(context)!.settings.arguments;
          return TVShowDetailsActivity(tvShowId: args as int);
        },
        '/search': (context) => const SearchActivity(),
      },
    );
  }
}
