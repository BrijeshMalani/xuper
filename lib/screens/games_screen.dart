import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../utils/common.dart';
import '../services/ad_manager.dart';
import '../services/game_api_service.dart';
import '../models/game.dart';
import '../widgets/LargeNativeAd.dart';
import '../widgets/loading_widget.dart';
import '../utils/animations.dart';
import 'game_details_screen.dart';

class GamesActivity extends StatefulWidget {
  const GamesActivity({super.key});

  @override
  State<GamesActivity> createState() => _GamesActivityState();
}

class _GamesActivityState extends State<GamesActivity>
    with SingleTickerProviderStateMixin {
  List<Game> allGames = [];
  List<Game> filteredGames = [];
  bool isLoading = true;
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _searchAnimationController;

  @override
  void initState() {
    super.initState();
    _searchAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5),
    );
    _searchController.addListener(() {
      setState(() {}); // Rebuild to update suffixIcon
    });
    _loadGames();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadGames() async {
    try {
      setState(() {
        isLoading = true;
      });

      final games = await GameAPIService.getGames();

      setState(() {
        allGames = games;
        filteredGames = games;
        isLoading = false;
      });
    } catch (e) {
      // Retry automatically
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          _loadGames();
        }
      });
    }
  }

  void _filterGames(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredGames = allGames;
      } else {
        filteredGames = allGames.where((game) {
          final name = game.name.toLowerCase();
          final description = game.description.toLowerCase();
          final categories = game.categories.join(' ').toLowerCase();
          final tags = game.tags.join(' ').toLowerCase();
          final searchQuery = query.toLowerCase();

          return name.contains(searchQuery) ||
              description.contains(searchQuery) ||
              categories.contains(searchQuery) ||
              tags.contains(searchQuery);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: isLoading
          ? const LoadingWidget()
          : Column(
              children: [
                // Search Bar
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF161B22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ScaleAnimation(
                    duration: const Duration(milliseconds: 500),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF21262D),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: colorScheme.primary.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: _filterGames,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Search games...',
                          hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: colorScheme.primary,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: Icon(
                                    Icons.clear,
                                    color: Colors.white.withValues(
                                      alpha: 0.7,
                                    ),
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    _filterGames('');
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Games List
                Expanded(
                  child: filteredGames.isEmpty
                      ? _buildEmptyState(colorScheme)
                      : RefreshIndicator(
                          onRefresh: _loadGames,
                          color: colorScheme.primary,
                          child: _buildGamesListWithAds(colorScheme),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildGamesListWithAds(ColorScheme colorScheme) {
    const int itemsPerAd = 8;
    final List<Widget> slivers = [];

    for (int i = 0; i < filteredGames.length; i += itemsPerAd) {
      // Add games for this section (up to 9 items)
      final endIndex = (i + itemsPerAd < filteredGames.length)
          ? i + itemsPerAd
          : filteredGames.length;
      final sectionGames = filteredGames.sublist(i, endIndex);

      // Add grid for this section of games
      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.08,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final gameIndex = i + index;
              return StaggeredAnimation(
                index: gameIndex,
                child: _buildGameCard(sectionGames[index], colorScheme),
              );
            }, childCount: sectionGames.length),
          ),
        ),
      );

      // Add ad after this section (after every group of 9 items)
      if (sectionGames.length == itemsPerAd) {
        slivers.add(
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
              child: LargeNativeAd(),
            ),
          ),
        );
      }
    }

    return CustomScrollView(slivers: slivers);
  }

  Widget _buildEmptyState(ColorScheme colorScheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.games_outlined,
            size: 80,
            color: Colors.white.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No games found',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try searching with different keywords',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameCard(Game game, ColorScheme colorScheme) {
    return ScaleAnimation(
      duration: const Duration(milliseconds: 300),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (Common.adsopen == "2") {
              Common.openUrl();
            }
            AdManager().showInterstitialAd();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => GameDetailsActivity(game: game),
              ),
            );
          },
          borderRadius: BorderRadius.circular(1),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(1),
              border: Border.all(
                color: Colors.blueAccent.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Game Image
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(1),
                    bottom: Radius.circular(1),
                  ),
                  child: Stack(
                    children: [
                      CachedNetworkImage(
                        imageUrl: game.assets.cover,
                        width: double.infinity,
                        height: 145,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Shimmer.fromColors(
                          baseColor: Colors.grey[800]!,
                          highlightColor: Colors.grey[700]!,
                          child: Container(
                            width: double.infinity,
                            height: 180,
                            color: Colors.grey[800],
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: double.infinity,
                          height: 180,
                          color: Colors.grey[800],
                          child: Icon(
                            Icons.games,
                            color: Colors.grey[600],
                            size: 50,
                          ),
                        ),
                      ),
                      // Rating Badge
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star,
                                color: Colors.amber,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                game.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Game Info
                      Positioned(
                        bottom: 0,
                        left: 0,
                        child: Container(
                          width: MediaQuery.of(context).size.width,
                          decoration: BoxDecoration(color: Colors.black54),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 4,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  game.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
