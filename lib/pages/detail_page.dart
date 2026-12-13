import 'package:flutter/material.dart';
import '../models/game.dart';
import '../models/game_detail.dart';
import '../services/api_service.dart';
import '../services/favorites_store.dart';
import '../widgets/external_link.dart';
import '../widgets/favorite_button.dart';
import '../widgets/game_image.dart';
import '../widgets/request_state.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({
    super.key,
    required this.game,
    required this.apiService,
    this.favorites,
  });
  final Game game;
  final ApiService apiService;
  final FavoritesStore? favorites;

  static Future<void> open(
    BuildContext context, {
    required Game game,
    required ApiService apiService,
    FavoritesStore? favorites,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          DetailPage(game: game, apiService: apiService, favorites: favorites),
    ),
  );

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late Future<GameDetail> _detail;
  @override
  void initState() {
    super.initState();
    _detail = widget.apiService.fetchGameDetail(widget.game.id);
  }

  void _retry() => setState(() {
    _detail = widget.apiService.fetchGameDetail(widget.game.id);
  });

  @override
  Widget build(BuildContext context) {
    final favorites = widget.favorites;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.game.title),
        actions: [
          if (favorites != null)
            FavoriteButton(game: widget.game, favorites: favorites),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: FutureBuilder<GameDetail>(
              future: _detail,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return RequestState(
                    message: 'Detail gagal dimuat.\n${snapshot.error}',
                    onRetry: _retry,
                  );
                }
                final detail = snapshot.data;
                if (detail == null) {
                  return RequestState(
                    message: 'Data tidak tersedia.',
                    onRetry: _retry,
                  );
                }
                final game = detail.game;
                final requirements = detail.requirements;
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: AspectRatio(
                        aspectRatio: 365 / 206,
                        child: GameImage(
                          url: game.thumbnail,
                          label: game.title,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      game.title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Chip(label: Text(game.genre)),
                        Chip(label: Text(game.platform)),
                        Chip(label: Text(detail.status)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Tentang game',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    SelectableText(detail.description),
                    const SizedBox(height: 20),
                    _InfoRow(label: 'Pengembang', value: game.developer),
                    _InfoRow(label: 'Penerbit', value: game.publisher),
                    _InfoRow(
                      label: 'Tanggal rilis',
                      value: game.formattedReleaseDate,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Spesifikasi minimum',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    if (requirements == null)
                      const Text(
                        'Spesifikasi minimum tidak disediakan untuk game ini.',
                      )
                    else ...[
                      _InfoRow(label: 'Sistem operasi', value: requirements.os),
                      _InfoRow(
                        label: 'Prosesor',
                        value: requirements.processor,
                      ),
                      _InfoRow(label: 'RAM', value: requirements.memory),
                      _InfoRow(label: 'Grafis', value: requirements.graphics),
                      _InfoRow(
                        label: 'Penyimpanan',
                        value: requirements.storage,
                      ),
                    ],
                    const SizedBox(height: 20),
                    Text(
                      'Screenshot',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    if (detail.screenshots.isEmpty)
                      const Text('Screenshot belum tersedia.')
                    else
                      SizedBox(
                        height: 170,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: detail.screenshots.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 12),
                          itemBuilder: (context, index) => SizedBox(
                            width: 280,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: GameImage(
                                url: detail.screenshots[index],
                                label: 'Screenshot ${index + 1} ${game.title}',
                              ),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    if (game.gameUrl.isNotEmpty)
                      ExternalLink(
                        url: game.gameUrl,
                        label: 'Kunjungi situs game',
                      ),
                    if (game.profileUrl.isNotEmpty)
                      ExternalLink(
                        url: game.profileUrl,
                        label: 'Profil di FreeToGame',
                      ),
                    const ExternalLink(
                      url: 'https://www.freetogame.com',
                      label: 'Sumber data: FreeToGame.com',
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 2),
        SelectableText(value),
      ],
    ),
  );
}
