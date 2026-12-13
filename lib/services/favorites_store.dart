import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/game.dart';

class FavoritesStore extends ChangeNotifier {
  FavoritesStore({this._preferences});

  static const _storageKey = 'game_explorer.favorites.v1';
  SharedPreferencesAsync? _preferences;
  Map<int, Game> _games = {};
  bool _loaded = false;
  bool _loading = false;
  bool _loadFailed = false;
  bool _saving = false;
  bool _disposed = false;

  List<Game> get games => List.unmodifiable(_games.values);
  bool get isLoading => !_loaded && !_loadFailed;
  bool get loadFailed => _loadFailed;
  bool get canToggle => _loaded && !_saving;
  SharedPreferencesAsync get _storage =>
      _preferences ??= SharedPreferencesAsync();

  bool contains(int gameId) => _games.containsKey(gameId);

  Future<void> load() async {
    if (_loaded || _loading || _disposed) return;
    _loading = true;
    _loadFailed = false;
    notifyListeners();
    try {
      final values = await _storage.getAll(allowList: {_storageKey});
      _games = _decodeGames(values[_storageKey]);
      _loaded = true;
    } catch (_) {
      _loadFailed = true;
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> toggle(Game game) async {
    if (!canToggle || _disposed) return;
    final previous = _games;
    final updated = Map.of(previous);
    if (updated.remove(game.id) == null) updated[game.id] = game;

    _saving = true;
    _games = updated;
    notifyListeners();
    try {
      final snapshots = [
        for (final favorite in updated.values)
          {
            'id': favorite.id,
            'title': favorite.title,
            'thumbnail': favorite.thumbnail,
            'short_description': favorite.shortDescription,
            'genre': favorite.genre,
            'platform': favorite.platform,
          },
      ];
      await _storage.setString(_storageKey, jsonEncode(snapshots));
    } catch (_) {
      _games = previous;
      rethrow;
    } finally {
      _saving = false;
      if (!_disposed) notifyListeners();
    }
  }

  Map<int, Game> _decodeGames(Object? stored) {
    if (stored is! String) return {};
    final Object? decoded;
    try {
      decoded = jsonDecode(stored);
    } on FormatException {
      return {};
    }
    if (decoded is! List) return {};

    final games = <int, Game>{};
    for (final item in decoded.whereType<Map<String, dynamic>>()) {
      final id = item['id'];
      if (id is int && id > 0) {
        games.putIfAbsent(id, () => Game.fromJson(item));
      }
    }
    return games;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
