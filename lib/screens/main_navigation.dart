import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xuper10/screens/search_screen.dart';
import '../utils/common.dart';
import '../services/ad_manager.dart';
import '../widgets/SmallNativeAd.dart';
import 'movies_screen.dart';
import 'tv_shows_screen.dart';
import 'account_screen.dart';
import 'games_screen.dart';
import 'favorites_list_screen.dart';
import 'quiz_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation>
    with TickerProviderStateMixin {
  late TabController _tabController;
  DateTime? _lastBackPress;

  List<Widget> get _screens {
    final screens = <Widget>[const MoviesActivity(), const TVShowsActivity()];

    if (Common.QurekaButtonShow == "2") {
      screens.add(_QurekaPlaceholderWidget());
    }

    screens.addAll([const QuizActivity(), const GamesActivity()]);

    return screens;
  }

  int get _qurekaTabIndex => Common.QurekaButtonShow == "2" ? 2 : -1;

  List<String> get _tabLabels {
    final labels = <String>['Movies', 'TV Shows'];
    if (Common.QurekaButtonShow == "2") {
      labels.add('Qureka');
    }
    labels.addAll(['Quiz', 'Games']);
    return labels;
  }

  List<IconData> get _tabIcons {
    final icons = <IconData>[Icons.movie, Icons.tv];
    if (Common.QurekaButtonShow == "2") {
      icons.add(Icons.sports_esports);
    }
    icons.addAll([Icons.quiz, Icons.games]);
    return icons;
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _screens.length, vsync: this);
    _tabController.addListener(_handleTabChange);
  }

  void _handleTabChange() {
    final currentIndex = _tabController.index;
    if (currentIndex == _qurekaTabIndex) {
      // Open URL when Qureka tab is selected
      Common.openUrl();
      // Switch back to TV Shows tab (index 1) immediately
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _tabController.index == _qurekaTabIndex) {
          _tabController.animateTo(1);
        }
      });
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    // If Qureka tab is tapped, open URL and stay on current tab
    if (index == _qurekaTabIndex) {
      Common.openUrl();
      // Don't change tab, stay on current one
      return;
    }
    _tabController.animateTo(index);
  }

  Future<bool> _onWillPop() async {
    // If on Qureka tab, go back to TV Shows tab
    if (_tabController.index == _qurekaTabIndex) {
      _tabController.animateTo(1);
      return false;
    }

    final now = DateTime.now();
    if (_lastBackPress == null ||
        now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
      _lastBackPress = now;
      _showExitDialog();
      return false;
    }
    return true;
  }

  void _showExitDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (BuildContext context) {
        return _ExitDialog();
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(),
      leading: Builder(
        builder: (context) =>
            Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF2196F3), // Blue
                borderRadius: BorderRadius.circular(5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2196F3).withOpacity(0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.menu, color: Colors.white, size: 24),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
                tooltip: 'Menu',
                padding: EdgeInsets.zero,
              ),
            ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.2),
              borderRadius: BorderRadius.circular(25),
            ),
            child: IconButton(
              onPressed: () {
                if (Common.adsopen == "2") {
                  Common.openUrl();
                }
                AdManager().showInterstitialAd();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                    const FavoritesListActivity(
                      type: 'favorites',
                      mediaType: 'all',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.favorite_border, color: Colors.red),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.2),
              borderRadius: BorderRadius.circular(25),
            ),
            child: IconButton(
              onPressed: () {
                if (Common.adsopen == "2") {
                  Common.openUrl();
                }
                AdManager().showInterstitialAd();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                    const FavoritesListActivity(
                      type: 'bookmarks',
                      mediaType: 'all',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.bookmark, color: Colors.blue),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(25),
            ),
            child: IconButton(
              onPressed: () {
                if (Common.adsopen == "2") {
                  Common.openUrl();
                }
                AdManager().showInterstitialAd();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SearchActivity()),
                );
              },
              icon: const Icon(Icons.search, color: Colors.white),
            ),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.transparent,
            // borderRadius: BorderRadius.circular(5),
            // border: Border.all(color: Colors.blue.withOpacity(0.4), width: 1),
          ),
          child: _buildCustomTabBar(),
        ),
      ),
    );
  }

  Widget _buildCustomTabBar() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(
          _tabLabels.length,
              (index) =>
              Expanded(
                child: GestureDetector(
                  onTap: () => _onTabTapped(index),
                  child: AnimatedBuilder(
                    animation: _tabController,
                    builder: (context, child) {
                      final isSelected = _tabController.index == index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                        margin: const EdgeInsets.symmetric(horizontal: 0),
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? const LinearGradient(
                            colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
                          )
                              : null,
                          color: isSelected ? null : Colors.transparent,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _tabIcons[index],
                              size: 18,
                              color: isSelected
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.7),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              _tabLabels[index],
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Drawer(
      backgroundColor: Colors.transparent,
      elevation: 0,
      width: MediaQuery
          .of(context)
          .size
          .width * 0.85,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.2),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.5),
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.movie,
                        color: Colors.white,
                        size: 35,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 6),
                          Text(
                            'Your Entertainment Hub',
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Menu Items
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    const SizedBox(height: 8),
                    _buildDrawerItem(
                      icon: Icons.movie,
                      title: 'Movies',
                      subtitle: 'Browse popular movies',
                      index: 0,
                      colorScheme: colorScheme,
                    ),
                    _buildDrawerItem(
                      icon: Icons.tv,
                      title: 'TV Shows',
                      subtitle: 'Discover TV series',
                      index: 1,
                      colorScheme: colorScheme,
                    ),
                    _buildDrawerItem(
                      icon: Icons.quiz,
                      title: 'Quiz',
                      subtitle: 'Test your knowledge',
                      index: Common.QurekaButtonShow == "2" ? 3 : 2,
                      colorScheme: colorScheme,
                    ),
                    _buildDrawerItem(
                      icon: Icons.games,
                      title: 'Games',
                      subtitle: 'Play fun games',
                      index: Common.QurekaButtonShow == "2" ? 4 : 3,
                      colorScheme: colorScheme,
                    ),
                    _buildDrawerItem(
                      icon: Icons.person,
                      title: 'Account',
                      subtitle: 'Profile & settings',
                      onTap: () {
                        if (Common.adsopen == "2") {
                          Common.openUrl();
                        }
                        AdManager().showInterstitialAd();
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AccountActivity(),
                          ),
                        );
                      },
                      colorScheme: colorScheme,
                    ),
                    const Divider(height: 32),
                    // Additional Options
                    _buildDrawerItem(
                      icon: Icons.search,
                      title: 'Search',
                      subtitle: 'Find movies & TV shows',
                      onTap: () {
                        if (Common.adsopen == "2") {
                          Common.openUrl();
                        }
                        AdManager().showInterstitialAd();
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/search');
                      },
                      colorScheme: colorScheme,
                    ),
                    _buildDrawerItem(
                      icon: Icons.favorite,
                      title: 'Favorites',
                      subtitle: 'Your favorite content',
                      onTap: () {
                        if (Common.adsopen == "2") {
                          Common.openUrl();
                        }
                        AdManager().showInterstitialAd();
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                            const FavoritesListActivity(
                              type: 'favorites',
                              mediaType: 'all',
                            ),
                          ),
                        );
                      },
                      colorScheme: colorScheme,
                    ),
                    _buildDrawerItem(
                      icon: Icons.bookmark,
                      title: 'Bookmarks',
                      subtitle: 'Saved for later',
                      onTap: () {
                        if (Common.adsopen == "2") {
                          Common.openUrl();
                        }
                        AdManager().showInterstitialAd();
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                            const FavoritesListActivity(
                              type: 'bookmarks',
                              mediaType: 'all',
                            ),
                          ),
                        );
                      },
                      colorScheme: colorScheme,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required String subtitle,
    int? index,
    VoidCallback? onTap,
    required ColorScheme colorScheme,
  }) {
    final isSelected = index != null && _tabController.index == index;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFF2196F3) // Blue
            : const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? const Color(0xFF2196F3).withOpacity(0.5)
              : const Color(0xFF2196F3).withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: isSelected
            ? [
          BoxShadow(
            color: const Color(0xFF2196F3).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ]
            : null,
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF2196F3).withOpacity(0.3)
                : const Color(0xFF2196F3).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: isSelected ? Colors.white : Colors.white.withOpacity(0.8),
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: Colors.white,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7)),
        ),
        onTap:
        onTap ??
                () {
              if (Common.adsopen == "2") {
                Common.openUrl();
              }
              AdManager().showInterstitialAd();
              Navigator.pop(context);
              if (index != null) {
                _onTabTapped(index);
              }
            },
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (!didPop) {
          _onWillPop();
        }
      },
      child: Scaffold(
        drawer: _buildDrawer(),
        appBar: _buildAppBar(),
        body: TabBarView(controller: _tabController, children: _screens),
      ),
    );
  }
}

class _QurekaPlaceholderWidget extends StatelessWidget {
  const _QurekaPlaceholderWidget();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

class _ExitDialog extends StatefulWidget {
  const _ExitDialog();

  @override
  State<_ExitDialog> createState() => _ExitDialogState();
}

class _ExitDialogState extends State<_ExitDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _exitApp() {
    SystemNavigator.pop();
  }

  void _cancel() {
    _controller.reverse().then((_) {
      Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.surface,
                    colorScheme.surface.withValues(alpha: 0.95),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 30,
                    spreadRadius: 5,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Animated Icon
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.red.withValues(alpha: 0.2),
                          Colors.orange.withValues(alpha: 0.2),
                        ],
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer pulsing circle
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.8, end: 1.0),
                          duration: const Duration(seconds: 1),
                          curve: Curves.easeInOut,
                          builder: (context, value, child) {
                            return Transform.scale(
                              scale: value,
                              child: Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.red.withValues(alpha: 0.3),
                                    width: 2,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        // Icon
                        Icon(Icons.exit_to_app, size: 50, color: Colors.red),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Title
                  Text(
                    'Exit ?',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Message
                  Text(
                    'Are you sure you want to exit?\nYour favorites and bookmarks are saved.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SmallNativeAd(),
                  const SizedBox(height: 16),
                  // Buttons
                  Row(
                    children: [
                      // Cancel Button
                      Expanded(
                        child: _AnimatedButton(
                          label: 'Cancel',
                          onPressed: _cancel,
                          isPrimary: false,
                          colorScheme: colorScheme,
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Exit Button
                      Expanded(
                        child: _AnimatedButton(
                          label: 'Exit',
                          onPressed: _exitApp,
                          isPrimary: true,
                          colorScheme: colorScheme,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isPrimary;
  final ColorScheme colorScheme;

  const _AnimatedButton({
    required this.label,
    required this.onPressed,
    required this.isPrimary,
    required this.colorScheme,
  });

  @override
  State<_AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<_AnimatedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    _controller.reverse();
    widget.onPressed();
  }

  void _handleTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: 1.0 - (_controller.value * 0.05),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: widget.isPrimary
                    ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.red, Colors.red.shade700],
                )
                    : null,
                color: widget.isPrimary
                    ? null
                    : widget.colorScheme.surface.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: widget.isPrimary
                    ? null
                    : Border.all(
                  color: widget.colorScheme.onSurface.withValues(
                    alpha: 0.2,
                  ),
                  width: 1,
                ),
                boxShadow: widget.isPrimary
                    ? [
                  BoxShadow(
                    color: Colors.red.withValues(alpha: 0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ]
                    : null,
              ),
              child: Center(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: widget.isPrimary
                        ? Colors.white
                        : widget.colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
