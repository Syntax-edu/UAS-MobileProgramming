import 'package:flutter/material.dart';

import '../models/game.dart';
import '../services/favorites_store.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.game,
    required this.favorites,
  });

  final Game game;
  final FavoritesStore favorites;

  Future<void> _toggle(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await favorites.toggle(game);
    } catch (_) {
      if (!messenger.mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Perubahan favorit gagal disimpan. Coba lagi.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: favorites,
      builder: (context, _) {
        final selected = favorites.contains(game.id);
        return AbsorbPointer(
          absorbing: !favorites.canToggle,
          child: IconButton.filledTonal(
            isSelected: selected,
            tooltip: favorites.isLoading
                ? 'Memuat favorit'
                : favorites.loadFailed
                ? 'Favorit tidak tersedia'
                : selected
                ? 'Hapus ${game.title} dari favorit'
                : 'Tambahkan ${game.title} ke favorit',
            onPressed: favorites.canToggle ? () => _toggle(context) : null,
            selectedIcon: const Icon(Icons.favorite),
            icon: favorites.isLoading
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : favorites.loadFailed
                ? const Icon(Icons.heart_broken_outlined)
                : const Icon(Icons.favorite_border),
          ),
        );
      },
    );
  }
}
