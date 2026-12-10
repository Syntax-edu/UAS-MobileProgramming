/// Model katalog dari GET /api/games. ID wajib valid untuk route detail.
class Game {
  const Game({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.shortDescription,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
    required this.gameUrl,
    required this.profileUrl,
  });

  final int id;
  final String title;
  final String thumbnail;
  final String shortDescription;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final DateTime? releaseDate;
  final String gameUrl;
  final String profileUrl;

  factory Game.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! int || id <= 0) {
      throw const FormatException('ID game tidak valid.');
    }
    return Game(
      id: id,
      title: jsonText(json['title'], fallback: 'Tanpa judul'),
      thumbnail: jsonText(json['thumbnail']),
      shortDescription: jsonText(
        json['short_description'],
        fallback: 'Deskripsi belum tersedia.',
      ),
      genre: jsonText(json['genre'], fallback: 'Tidak diketahui'),
      platform: jsonText(json['platform'], fallback: 'Tidak diketahui'),
      publisher: jsonText(json['publisher'], fallback: '-'),
      developer: jsonText(json['developer'], fallback: '-'),
      releaseDate: DateTime.tryParse(jsonText(json['release_date'])),
      gameUrl: jsonText(json['game_url']),
      profileUrl: jsonText(json['freetogame_profile_url']),
    );
  }

  String get formattedReleaseDate {
    final date = releaseDate;
    if (date == null) return 'Tidak tersedia';
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

String jsonText(Object? value, {String fallback = ''}) {
  return value is String && value.trim().isNotEmpty ? value.trim() : fallback;
}
