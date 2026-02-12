import 'package:flutter/material.dart';
import '../utils/common.dart';
import '../services/ad_manager.dart';
import '../services/tmdb_api_service.dart';
import '../models/tv_show.dart';
import '../widgets/SmallNativeAd.dart';
import '../widgets/tv_show_card.dart';
import '../widgets/loading_widget.dart';
import '../utils/animations.dart';

class TVShowsActivity extends StatefulWidget {
  const TVShowsActivity({super.key});

  @override
  State<TVShowsActivity> createState() => _TVShowsActivityState();
}

class _TVShowsActivityState extends State<TVShowsActivity>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<TVShow> popularTVShows = [];
  List<TVShow> topRatedTVShows = [];
  List<TVShow> airingTodayTVShows = [];
  List<TVShow> onTheAirTVShows = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      setState(() {
        isLoading = true;
      });

      // Load data with individual error handling for each request
      final List<Future<Map<String, dynamic>>> futures = [
        TMDBAPIService.discoverTV(sortBy: 'popularity.desc'),
        TMDBAPIService.discoverTV(sortBy: 'vote_average.desc'),
        TMDBAPIService.getTVAiringToday(),
        TMDBAPIService.getTVOnTheAir(),
      ];

      final results = await Future.wait(futures);

      setState(() {
        popularTVShows = (results[0]['results'] as List)
            .map((json) => TVShow.fromJson(json))
            .toList();
        topRatedTVShows = (results[1]['results'] as List)
            .map((json) => TVShow.fromJson(json))
            .toList();
        airingTodayTVShows = (results[2]['results'] as List)
            .map((json) => TVShow.fromJson(json))
            .toList();
        onTheAirTVShows = (results[3]['results'] as List)
            .map((json) => TVShow.fromJson(json))
            .toList();
        isLoading = false;
      });
    } catch (e) {
      // Keep showing loader and retry automatically
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          _loadData();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildCustomTabBar(),
          Container(height: 2, color: Colors.blue.withOpacity(0.3)),
          Expanded(child: _buildBody()),
        ],
      ),
      // floatingActionButton: Container(
      //   decoration: BoxDecoration(
      //     color: Color(0xFF2196F3),
      //     borderRadius: BorderRadius.circular(30),
      //     boxShadow: [
      //       BoxShadow(
      //         color: const Color(0xFF2196F3).withOpacity(0.4),
      //         blurRadius: 20,
      //         offset: const Offset(0, 10),
      //       ),
      //     ],
      //   ),
      //   child: IconButton(
      //     onPressed: () {
      //       if (Common.adsopen == "2") {
      //         Common.openUrl();
      //       }
      //       AdManager().showInterstitialAd();
      //       Navigator.push(
      //         context,
      //         MaterialPageRoute(builder: (context) => SearchActivity()),
      //       );
      //     },
      //     icon: const Icon(Icons.search, color: Colors.white, size: 30),
      //   ),
      // ),
      bottomNavigationBar: SmallNativeAd(),
    );
  }

  Widget _buildBody() {
    // Show loader until data loads successfully
    if (isLoading) {
      return const LoadingWidget();
    }

    return TabBarView(
      controller: _tabController,
      children: [
        _buildTVShowGrid(popularTVShows),
        _buildTVShowGrid(topRatedTVShows),
        _buildTVShowGrid(airingTodayTVShows),
        _buildTVShowGrid(onTheAirTVShows),
      ],
    );
  }

  Widget _buildCustomTabBar() {
    final tabs = ['Popular', 'Top Rated', 'Airing Today', 'On The Air'];

    return Container(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          final isSelected = _tabController.index == index;
          return GestureDetector(
            onTap: () {
              _tabController.animateTo(index);
            },
            child: Container(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
                        )
                      : null,
                  color: isSelected ? null : const Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF2196F3)
                        : const Color(0xFF2196F3).withOpacity(0),
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    tabs[index],
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTVShowGrid(List<TVShow> tvShows) {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          crossAxisSpacing: 0,
          mainAxisSpacing: 0,
        ),
        itemCount: tvShows.length,
        itemBuilder: (context, index) {
          final tvShow = tvShows[index];
          return StaggeredAnimation(
            index: index,
            delay: const Duration(milliseconds: 50),
            child: ScaleAnimation(
              duration: Duration(milliseconds: 300 + (index % 10) * 30),
              child: TVShowCard(
                tvShow: tvShow,
                onTap: () {
                  if (Common.adsopen == "2") {
                    Common.openUrl();
                  }
                  AdManager().showInterstitialAd();
                  Navigator.pushNamed(
                    context,
                    '/tv-details',
                    arguments: tvShow.id,
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
