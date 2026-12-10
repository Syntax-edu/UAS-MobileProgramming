import 'package:flutter_test/flutter_test.dart';
import 'package:uts_mobile_api/services/api_service.dart';

void main() {
  test(
    'API asli: katalog dan detail diparsing service produksi',
    () async {
      final service = ApiService();
      addTearDown(service.close);
      final games = await service.fetchGames();
      expect(games, isNotEmpty);
      expect(games.first.thumbnail, startsWith('https://'));
      final detail = await service.fetchGameDetail(games.first.id);
      expect(detail.game.id, games.first.id);
      expect(detail.description, isNotEmpty);
      // ignore: avoid_print
      print(
        'LIVE API: ${games.length} game, ${games.map((g) => g.genre).toSet().length} genre; '
        'detail ${detail.game.id}: ${detail.game.title}, ${detail.screenshots.length} screenshot.',
      );
    },
    skip: !const bool.fromEnvironment('RUN_LIVE_API'),
    timeout: const Timeout(Duration(seconds: 60)),
  );
}
