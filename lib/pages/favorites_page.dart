import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/favorites_store.dart';
import '../widgets/favorite_button.dart';
import '../widgets/game_card.dart';
import '../widgets/request_state.dart';
import 'detail_page.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({
    super.key,
    required this.apiService,
    required this.favorites,
    required this.onBrowseCatalog,
  });

  final ApiService apiService;
  final FavoritesStore favorites;
  final VoidCallback onBrowseCatalog;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Game Favorit')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListenableBuilder(
              listenable: favorites,
              builder: (context, _) {
                if (favorites.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      semanticsLabel: 'Memuat game favorit',
                    ),
                  );
                }
                if (favorites.loadFailed) {
                  return RequestState(
                    icon: Icons.error_outline,
                    message: 'Favorit tidak dapat dimuat dari perangkat.',
                    onRetry: favorites.load,
                  );
                }
                final games = favorites.games;
                if (games.isEmpty) {
                  return RequestState(
                    icon: Icons.favorite_border,
                    message:
                        'Belum ada game favorit.\nKetuk ikon hati pada game yang kamu sukai.',
                    onRetry: onBrowseCatalog,
                    actionLabel: 'Jelajahi katalog',
                    actionIcon: Icons.grid_view_rounded,
                  );
                }
                return ListView.builder(
                  primary: false,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: games.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text('${games.length} game favorit'),
                      );
                    }
                    final game = games[index - 1];
                    return GameCard(
                      key: ValueKey(game.id),
                      game: game,
                      favoriteAction: FavoriteButton(
                        game: game,
                        favorites: favorites,
                      ),
                      onTap: () => DetailPage.open(
                        context,
                        game: game,
                        apiService: apiService,
                        favorites: favorites,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
