import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import '../utils/common.dart';
import '../services/ad_manager.dart';
import '../widgets/SmallNativeAd.dart';
import '../widgets/animated_background.dart';
import 'main_navigation.dart';

class IntroActivity extends StatefulWidget {
  const IntroActivity({super.key});

  @override
  State<IntroActivity> createState() => _IntroActivityState();
}

class _IntroActivityState extends State<IntroActivity> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<IntroPageData> _pages = [
    IntroPageData(
      icon: Icons.movie_outlined,
      title: 'Discover Movies',
      description:
          'Explore thousands of movies from around the world. Find trending, popular, and top-rated films at your fingertips.',
      gradient: const [Color(0xFF2196F3), Color(0xFF1976D2)],
      iconColor: const Color(0xFF2196F3),
    ),
    IntroPageData(
      icon: Icons.tv_outlined,
      title: 'Browse TV Shows',
      description:
          'Dive into amazing TV series and shows. Discover what\'s airing today, on the air, and popular series.',
      gradient: const [Color(0xFF4FACFE), Color(0xFF00F2FE)],
      iconColor: const Color(0xFF4FACFE),
    ),
    IntroPageData(
      icon: Icons.search_outlined,
      title: 'Search Everything',
      description:
          'Search for movies, TV shows, and celebrities. Find exactly what you\'re looking for with our powerful search.',
      gradient: const [Color(0xFFFA709A), Color(0xFFFEE140)],
      iconColor: const Color(0xFFFA709A),
    ),
    IntroPageData(
      icon: Icons.person_outline,
      title: 'Explore Actors',
      description:
          'Learn about your favorite actors and actresses. View their biography, filmography, and photos.',
      gradient: const [Color(0xFFA8EDEA), Color(0xFFFED6E3)],
      iconColor: const Color(0xFFA8EDEA),
    ),
    IntroPageData(
      icon: Icons.play_circle_outline,
      title: 'Watch Trailers',
      description:
          'Watch trailers and videos directly in the app. Get all the details about movies and TV shows you love.',
      gradient: const [Color(0xFF2196F3), Color(0xFF1976D2)],
      iconColor: const Color(0xFF2196F3),
    ),
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
  }

  Future<void> _completeIntro() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('intro_completed', true);

    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const MainNavigation(),
          transitionDuration: const Duration(milliseconds: 800),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    }
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      if (Common.adsopen == "2") {
        Common.openUrl();
      }
      AdManager().showInterstitialAd();
      _completeIntro();
    }
  }

  void _skipIntro() {
    if (Common.adsopen == "2") {
      Common.openUrl();
    }
    AdManager().showInterstitialAd();
    _completeIntro();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        colors: _pages[_currentPage].gradient,
        child: SafeArea(
          child: Column(
            children: [
              // Skip button
              if (_currentPage < _pages.length - 1)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: TextButton(
                        onPressed: _skipIntro,
                        child: const Text(
                          'Skip',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // Page View
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    return _buildPage(_pages[index]);
                  },
                ),
              ),

              // Page indicator
              _buildPageIndicator(),

              const SizedBox(height: 20),

              // Next/Get Started button
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: AnimatedGradientButton(
                  text: _currentPage == _pages.length - 1
                      ? 'Get Started'
                      : 'Next',
                  icon: _currentPage == _pages.length - 1
                      ? Icons.arrow_forward
                      : Icons.arrow_forward_ios,
                  onPressed: _nextPage,
                  colors: _pages[_currentPage].gradient,
                  width: double.infinity,
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SmallNativeAd(),
    );
  }

  Widget _buildPage(IntroPageData pageData) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    pageData.iconColor.withOpacity(0.3),
                    pageData.iconColor.withOpacity(0.1),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: pageData.iconColor.withOpacity(0.4),
                    blurRadius: 40,
                    spreadRadius: 10,
                    offset: const Offset(0, 10),
                  ),
                ],
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Icon(pageData.icon, size: 100, color: Colors.white),
            ),
            const SizedBox(height: 40),
            // Title
            Text(
              pageData.title,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.5,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            // Description
            Text(
              pageData.description,
              style: TextStyle(
                fontSize: 17,
                color: Colors.white.withOpacity(0.95),
                height: 1.7,
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        _pages.length,
        (index) => _buildIndicator(index == _currentPage),
      ),
    );
  }

  Widget _buildIndicator(bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      height: isActive ? 10 : 8,
      width: isActive ? 40 : 8,
      decoration: BoxDecoration(
        gradient: isActive
            ? LinearGradient(colors: _pages[_currentPage].gradient)
            : null,
        color: isActive ? null : Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(isActive ? 5 : 4),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: _pages[_currentPage].gradient.first.withOpacity(0.5),
                  blurRadius: 10,
                  spreadRadius: 2,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
    );
  }
}

class IntroPageData {
  final IconData icon;
  final String title;
  final String description;
  final List<Color> gradient;
  final Color iconColor;

  IntroPageData({
    required this.icon,
    required this.title,
    required this.description,
    required this.gradient,
    required this.iconColor,
  });
}
