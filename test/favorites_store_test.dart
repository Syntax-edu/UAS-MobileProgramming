import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:uts_mobile_api/models/game.dart';
import 'package:uts_mobile_api/services/favorites_store.dart';

import 'fake_preferences.dart';
import 'fixtures.dart';

void main() {
  final overwatch = Game.fromJson(overwatchJson);
  final elvenar = Game.fromJson(elvenarJson);
  late FakePreferences preferences;

  FavoritesStore openStore() {
    final store = FavoritesStore(preferences: preferences);
    addTearDown(store.dispose);
    return store;
  }

  setUp(() => preferences = FakePreferences());

  test('Plugin penyimpanan yang belum terdaftar dapat ditangani', () async {
    final store = FavoritesStore();
    addTearDown(store.dispose);
    await store.load();
    expect(store.loadFailed, isTrue);
    expect(store.canToggle, isFalse);
  });

  test('Tambah, baca ulang snapshot, dan simpan hasil penghapusan', () async {
    final store = openStore();
    expect(store.canToggle, isFalse);
    await store.load();
    await store.toggle(overwatch);
    expect(store.contains(overwatch.id), isTrue);

    final reopened = openStore();
    await reopened.load();
    expect(reopened.games.single.id, overwatch.id);
    expect(reopened.games.single.title, overwatch.title);
    expect(reopened.games.single.genre, overwatch.genre);
    expect(reopened.games.single.platform, overwatch.platform);
    expect(reopened.games.single.shortDescription, overwatch.shortDescription);
    await reopened.toggle(overwatch);
    expect(reopened.contains(overwatch.id), isFalse);

    final reopenedAgain = openStore();
    await reopenedAgain.load();
    expect(reopenedAgain.games, isEmpty);
  });

  test('ID duplikat dan entri rusak tidak menggandakan favorit', () async {
    preferences.values[FakePreferences.favoritesKey] = jsonEncode([
      overwatchJson,
      {'id': 'rusak'},
      null,
      {...overwatchJson, 'title': 'Duplikat'},
      elvenarJson,
    ]);
    final store = openStore();
    await store.load();
    expect(store.games.map((game) => game.title), [
      overwatch.title,
      elvenar.title,
    ]);
    await store.toggle(overwatch);
    expect(store.games.single.id, elvenar.id);
  });

  for (final corrupted in <Object>['{', '{}', 42]) {
    test('Snapshot rusak dapat dipulihkan: $corrupted', () async {
      preferences.values[FakePreferences.favoritesKey] = corrupted;
      final store = openStore();
      await store.load();
      expect(store.games, isEmpty);
      expect(store.canToggle, isTrue);
      await store.toggle(overwatch);
      expect(store.games.single.id, overwatch.id);
    });
  }

  test(
    'Perubahan langsung terlihat dan kegagalan tulis memulihkan state',
    () async {
      final store = openStore();
      await store.load();
      preferences.controls.writeGate = Completer<void>();
      final pending = store.toggle(overwatch);
      expect(store.contains(overwatch.id), isTrue);
      expect(store.canToggle, isFalse);
      await store.toggle(overwatch);
      expect(store.games.single.id, overwatch.id);
      preferences.controls.rejectWrites = true;
      preferences.controls.writeGate!.complete();
      await expectLater(pending, throwsStateError);
      expect(store.games, isEmpty);
      expect(store.canToggle, isTrue);
      expect(preferences.values, isEmpty);
    },
  );
}
