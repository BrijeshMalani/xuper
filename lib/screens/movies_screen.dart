import 'package:flutter/material.dart';
import '../utils/common.dart';
import '../services/ad_manager.dart';
import '../services/tmdb_api_service.dart';
import '../models/movie.dart';
import '../widgets/SmallNativeAd.dart';
import '../widgets/movie_card.dart';
import '../widgets/loading_widget.dart';
import '../utils/animations.dart';

class MoviesActivity extends StatefulWidget {
  const MoviesActivity({super.key});

  @override
  State<MoviesActivity> createState() => _MoviesActivityState();
}

class _MoviesActivityState extends State<MoviesActivity>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Movie> popularMovies = [];
  List<Movie> topRatedMovies = [];
  List<Movie> nowPlayingMovies = [];
  List<Movie> upcomingMovies = [];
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

      final results = await Future.wait([
        TMDBAPIService.getAllMovies(sortBy: 'popularity.desc'),
        TMDBAPIService.getAllMovies(sortBy: 'vote_average.desc'),
        TMDBAPIService.getAllMovies(sortBy: 'release_date.desc'),
        TMDBAPIService.getAllMovies(sortBy: 'release_date.asc'),
      ]);

      setState(() {
        popularMovies = (results[0]['results'] as List)
            .map((json) => Movie.fromJson(json))
            .toList();
        topRatedMovies = (results[1]['results'] as List)
            .map((json) => Movie.fromJson(json))
            .toList();
        nowPlayingMovies = (results[2]['results'] as List)
            .map((json) => Movie.fromJson(json))
            .toList();
        upcomingMovies = (results[3]['results'] as List)
            .map((json) => Movie.fromJson(json))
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
          Container(height: 2, color: Colors.blue.withOpacity(0.3)),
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
        _buildMovieGrid(popularMovies),
        _buildMovieGrid(topRatedMovies),
        _buildMovieGrid(nowPlayingMovies),
        _buildMovieGrid(upcomingMovies),
      ],
    );
  }

  Widget _buildCustomTabBar() {
    final tabs = ['Popular', 'Top Rated', 'Now Playing', 'Upcoming'];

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

  Widget _buildMovieGrid(List<Movie> movies) {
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
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final movie = movies[index];
          return StaggeredAnimation(
            index: index,
            delay: const Duration(milliseconds: 50),
            child: ScaleAnimation(
              duration: Duration(milliseconds: 300 + (index % 10) * 30),
              child: MovieCard(
                movie: movie,
                onTap: () {
                  if (Common.adsopen == "2") {
                    Common.openUrl();
                  }
                  AdManager().showInterstitialAd();
                  Navigator.pushNamed(
                    context,
                    '/movie-details',
                    arguments: movie.id,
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
