// Fixture pengujian diambil dari contoh respons FreeToGame, bukan data runtime.
const overwatchJson = <String, Object?>{
  'id': 540,
  'title': 'Overwatch',
  'thumbnail': '',
  'short_description':
      'A hero-focused first-person team shooter from Blizzard Entertainment.',
  'genre': 'Shooter',
  'platform': 'PC (Windows)',
  'publisher': 'Activision Blizzard',
  'developer': 'Blizzard Entertainment',
  'release_date': '2022-10-04',
  'game_url': 'https://www.freetogame.com/open/overwatch',
  'freetogame_profile_url': 'https://www.freetogame.com/overwatch',
};
const elvenarJson = <String, Object?>{
  'id': 347,
  'title': 'Elvenar',
  'thumbnail': '',
  'short_description':
      'A browser based city-building strategy MMO set in the fantasy world of Elvenar.',
  'genre': 'Strategy',
  'platform': 'Web Browser',
  'publisher': 'InnoGames',
  'developer': 'InnoGames',
  'release_date': '2015-04-08',
};
final detailJson = <String, Object?>{
  ...overwatchJson,
  'description':
      'The tale of the hero organization Overwatch continues in Overwatch 2.',
  'status': 'Live',
  'minimum_system_requirements': {
    'os': 'Windows 10 64-bit',
    'processor': 'Intel Core i3 or AMD Phenom X3 8650',
    'memory': '6 GB RAM',
    'graphics': 'NVIDIA GeForce GTX 600 series, AMD Radeon HD 7000 series',
    'storage': '50 GB',
  },
  'screenshots': <Object?>[],
};
