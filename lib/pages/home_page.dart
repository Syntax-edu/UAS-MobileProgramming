import 'package:flutter/material.dart';
import '../models/game.dart';
import '../services/api_service.dart';
import '../services/favorites_store.dart';
import '../widgets/external_link.dart';
import '../widgets/favorite_button.dart';
import '../widgets/game_card.dart';
import '../widgets/request_state.dart';
import 'detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.apiService, this.favorites});
  final ApiService? apiService;
  final FavoritesStore? favorites;
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final ApiService _api;
  late Future<List<Game>> _games;
  bool _loadingCatalog = true;
  final _searchController = TextEditingController();
  String _query = '';
  String? _genre;

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? ApiService();
    _games = _fetchGames();
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (widget.apiService == null) _api.close();
    super.dispose();
  }

  Future<List<Game>> _fetchGames() async {
    List<Game>? updatedGames;
    try {
      updatedGames = await _api.fetchGames();
      return updatedGames;
    } finally {
      if (mounted) {
        final games = updatedGames;
        setState(() {
          _loadingCatalog = false;
          if (games != null && !games.any((game) => game.genre == _genre)) {
            _genre = null;
          }
        });
      }
    }
  }

  Future<void> _reload() async {
    if (_loadingCatalog) return;
    final request = _fetchGames();
    setState(() {
      _loadingCatalog = true;
      _games = request;
    });
    // FutureBuilder menangani error; indikator refresh tetap diselesaikan.
    try {
      await request;
    } catch (_) {}
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _genre = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Explorer'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang katalog',
            onPressed: _loadingCatalog ? null : _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      bottomNavigationBar: const SafeArea(
        top: false,
        child: ExternalLink(
          url: 'https://www.freetogame.com',
          label: 'Sumber data: FreeToGame.com',
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: FutureBuilder<List<Game>>(
              future: _games,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Memuat katalog game...'),
                      ],
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return RequestState(
                    icon: Icons.wifi_off_outlined,
                    message: 'Data gagal dimuat.\n${snapshot.error}',
                    onRetry: _reload,
                  );
                }
                final games = snapshot.data ?? const <Game>[];
                if (games.isEmpty) {
                  return RequestState(
                    message: 'Data tidak tersedia.',
                    onRetry: _reload,
                  );
                }
                final genres = games.map((game) => game.genre).toSet().toList()
                  ..sort();
                final selectedGenre = _genre;
                final visibleGames = games
                    .where((game) {
                      return (selectedGenre == null ||
                              game.genre == selectedGenre) &&
                          game.title.toLowerCase().contains(_query);
                    })
                    .toList(growable: false);
                return RefreshIndicator(
                  onRefresh: _reload,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: visibleGames.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Temukan game berikutnya',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Jelajahi katalog game free-to-play untuk PC dan browser.',
                            ),
                            const SizedBox(height: 20),
                            TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                labelText: 'Cari judul game',
                                prefixIcon: const Icon(Icons.search),
                                suffixIcon: _query.isEmpty
                                    ? null
                                    : IconButton(
                                        tooltip: 'Hapus pencarian',
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() => _query = '');
                                        },
                                        icon: const Icon(Icons.close),
                                      ),
                              ),
                              onChanged: (value) => setState(
                                () => _query = value.trim().toLowerCase(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              key: ValueKey(selectedGenre),
                              initialValue: selectedGenre,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Genre',
                              ),
                              items: [
                                const DropdownMenuItem<String>(
                                  value: null,
                                  child: Text('Semua genre'),
                                ),
                                ...genres.map(
                                  (genre) => DropdownMenuItem(
                                    value: genre,
                                    child: Text(genre),
                                  ),
                                ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _genre = value),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '${visibleGames.length} dari ${games.length} game',
                            ),
                            const SizedBox(height: 12),
                            if (visibleGames.isEmpty) ...[
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 24),
                                child: Text(
                                  'Tidak ada game yang sesuai pencarian dan genre.',
                                ),
                              ),
                              OutlinedButton(
                                onPressed: _resetFilters,
                                child: const Text('Reset filter'),
                              ),
                            ],
                          ],
                        );
                      }
                      final game = visibleGames[index - 1];
                      final favorites = widget.favorites;
                      return GameCard(
                        game: game,
                        favoriteAction: favorites == null
                            ? null
                            : FavoriteButton(game: game, favorites: favorites),
                        onTap: () => DetailPage.open(
                          context,
                          game: game,
                          apiService: _api,
                          favorites: favorites,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
