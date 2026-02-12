import 'package:flutter/material.dart';
import '../utils/common.dart';
import '../services/ad_manager.dart';
import '../services/tmdb_api_service.dart';
import '../models/movie.dart';
import '../models/tv_show.dart';
import '../models/person.dart';
import '../widgets/SmallNativeAd.dart';
import '../widgets/movie_card.dart';
import '../widgets/tv_show_card.dart';
import '../widgets/person_card.dart';
import '../utils/animations.dart';

class SearchActivity extends StatefulWidget {
  const SearchActivity({super.key});

  @override
  State<SearchActivity> createState() => _SearchActivityState();
}

class _SearchActivityState extends State<SearchActivity>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  List<Movie> searchMovies = [];
  List<TVShow> searchTVShows = [];
  List<Person> searchPeople = [];
  bool isLoading = false;
  String _currentQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        searchMovies.clear();
        searchTVShows.clear();
        searchPeople.clear();
        _currentQuery = '';
        isLoading = false;
      });
      return;
    }

    setState(() {
      isLoading = true;
      _currentQuery = query;
    });

    try {
      final results = await Future.wait([
        TMDBAPIService.searchMovies(query: query),
        TMDBAPIService.searchTV(query: query),
        TMDBAPIService.searchPeople(
          query: query,
        ), // Now using proper people search
      ]);

      setState(() {
        searchMovies = (results[0]['results'] as List)
            .map((json) => Movie.fromJson(json))
            .toList();
        searchTVShows = (results[1]['results'] as List)
            .map((json) => TVShow.fromJson(json))
            .toList();
        searchPeople = (results[2]['results'] as List)
            .map((json) => Person.fromJson(json))
            .toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(),
        title: const Text(
          'Search',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(130),
          child: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: const Color(0xFF2196F3).withOpacity(0.4),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search movies, TV shows, people...',
                      hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                      ),
                      prefixIcon: const Icon(Icons.search, color: Colors.white),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.clear,
                                color: Colors.white,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                _performSearch('');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {});
                      if (value.length > 2) {
                        _performSearch(value);
                      }
                    },
                    onSubmitted: _performSearch,
                  ),
                ),
              ),
              // Tab Bar
              _buildCustomTabBar(),
            ],
          ),
        ),
      ),
      body: _currentQuery.isEmpty
          ? _buildEmptyState()
          : TabBarView(
              controller: _tabController,
              children: [
                _buildSearchResults('Movies', searchMovies, (movie) {
                  if (Common.adsopen == "2") {
                    Common.openUrl();
                  }
                  AdManager().showInterstitialAd();
                  return Navigator.pushNamed(
                    context,
                    '/movie-details',
                    arguments: movie.id,
                  );
                }),
                _buildSearchResults('TV Shows', searchTVShows, (tvShow) {
                  if (Common.adsopen == "2") {
                    Common.openUrl();
                  }
                  AdManager().showInterstitialAd();
                  return Navigator.pushNamed(
                    context,
                    '/tv-details',
                    arguments: tvShow.id,
                  );
                }),
                _buildPeopleResults(),
              ],
            ),
      bottomNavigationBar: SmallNativeAd(),
    );
  }

  Widget _buildCustomTabBar() {
    final tabs = ['Movies', 'TV Shows', 'People'];

    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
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
              margin: const EdgeInsets.only(right: 12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
                        )
                      : null,
                  color: isSelected ? null : const Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF2196F3).withOpacity(0.9)
                        : const Color(0xFF2196F3).withOpacity(0.8),
                    width: 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF2196F3).withOpacity(0.4),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    tabs[index],
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 100, color: Colors.white.withOpacity(0.6)),
          const SizedBox(height: 24),
          Text(
            'Search for movies, TV shows, and people',
            style: TextStyle(
              fontSize: 20,
              color: Colors.white.withOpacity(0.9),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Type at least 3 characters to start searching',
            style: TextStyle(
              fontSize: 15,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(
    String title,
    List<dynamic> items,
    Function(dynamic) onTap,
  ) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No $title found for "$_currentQuery"',
              style: const TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _performSearch(_currentQuery),
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          crossAxisSpacing: 0,
          mainAxisSpacing: 0,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return StaggeredAnimation(
            index: index,
            delay: const Duration(milliseconds: 50),
            child: ScaleAnimation(
              duration: Duration(milliseconds: 300 + (index % 10) * 30),
              child: item is Movie
                  ? MovieCard(movie: item, onTap: () => onTap(item))
                  : TVShowCard(tvShow: item, onTap: () => onTap(item)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPeopleResults() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (searchPeople.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_search, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No people found for "$_currentQuery"',
              style: const TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _performSearch(_currentQuery),
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          crossAxisSpacing: 0,
          mainAxisSpacing: 0,
        ),
        itemCount: searchPeople.length,
        itemBuilder: (context, index) {
          final person = searchPeople[index];
          return StaggeredAnimation(
            index: index,
            delay: const Duration(milliseconds: 50),
            child: ScaleAnimation(
              duration: Duration(milliseconds: 300 + (index % 10) * 30),
              child: PersonCard(
                person: person,
                onTap: () {
                  if (Common.adsopen == "2") {
                    Common.openUrl();
                  }
                  AdManager().showInterstitialAd();
                  Navigator.pushNamed(
                    context,
                    '/person-details',
                    arguments: person.id,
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
