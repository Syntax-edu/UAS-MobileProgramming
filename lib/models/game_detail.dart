import 'game.dart';

/// GET /api/game?id=... mengembalikan object, bukan list.
class GameDetail {
  const GameDetail({
    required this.game,
    required this.description,
    required this.status,
    required this.requirements,
    required this.screenshots,
  });

  final Game game;
  final String description;
  final String status;
  final SystemRequirements? requirements;
  final List<String> screenshots;

  factory GameDetail.fromJson(Map<String, dynamic> json) {
    final game = Game.fromJson(json);
    final requirements = json['minimum_system_requirements'];
    final screenshots = json['screenshots'];
    return GameDetail(
      game: game,
      description: jsonText(
        json['description'],
        fallback: game.shortDescription,
      ),
      status: jsonText(json['status'], fallback: 'Tidak diketahui'),
      requirements: requirements is Map<String, dynamic>
          ? SystemRequirements.fromJson(requirements)
          : null,
      screenshots: screenshots is List
          ? screenshots
                .whereType<Map<String, dynamic>>()
                .map((item) => jsonText(item['image']))
                .where((url) => url.isNotEmpty)
                .toList(growable: false)
          : const [],
    );
  }
}

class SystemRequirements {
  const SystemRequirements({
    required this.os,
    required this.processor,
    required this.memory,
    required this.graphics,
    required this.storage,
  });
  final String os;
  final String processor;
  final String memory;
  final String graphics;
  final String storage;

  factory SystemRequirements.fromJson(Map<String, dynamic> json) {
    return SystemRequirements(
      os: jsonText(json['os'], fallback: '-'),
      processor: jsonText(json['processor'], fallback: '-'),
      memory: jsonText(json['memory'], fallback: '-'),
      graphics: jsonText(json['graphics'], fallback: '-'),
      storage: jsonText(json['storage'], fallback: '-'),
    );
  }
}
