import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

class FakePreferences implements SharedPreferencesAsync {
  static const favoritesKey = 'game_explorer.favorites.v1';

  final values = <String, Object?>{};
  final controls = PreferenceControls();

  @override
  Future<Map<String, Object?>> getAll({Set<String>? allowList}) async {
    await controls.readGate?.future;
    if (controls.rejectReads) {
      throw StateError('Penyimpanan tidak dapat dibaca');
    }
    return Map.of(values)
      ..removeWhere((key, _) => !(allowList?.contains(key) ?? true));
  }

  @override
  Future<void> setString(String key, String value) async {
    await controls.writeGate?.future;
    if (controls.rejectWrites) {
      throw StateError('Penyimpanan tidak dapat ditulis');
    }
    values[key] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class PreferenceControls {
  Completer<void>? readGate;
  Completer<void>? writeGate;
  bool rejectReads = false;
  bool rejectWrites = false;
}
