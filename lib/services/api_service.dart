import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/game.dart';
import '../models/game_detail.dart';

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  static const _baseUrl = 'https://www.freetogame.com/api';

  Future<Object?> _getJson(Uri uri) async {
    try {
      final response = await _client
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw ApiException(
          response.statusCode == 404
              ? 'Game atau endpoint tidak ditemukan (HTTP 404).'
              : 'Server gagal memuat data (HTTP ${response.statusCode}).',
        );
      }
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on TimeoutException {
      throw const ApiException('Waktu tunggu habis. Silakan coba lagi.');
    } on http.ClientException {
      throw const ApiException(
        'Tidak dapat terhubung ke FreeToGame. Periksa koneksi internet.',
      );
    } on FormatException {
      throw const ApiException('Format data dari server tidak valid.');
    }
  }

  Future<List<Game>> fetchGames() async {
    final json = await _getJson(Uri.parse('$_baseUrl/games'));
    if (json is! List) {
      throw const ApiException('Respons katalog bukan daftar game.');
    }
    try {
      return json
          .map((item) {
            if (item is! Map<String, dynamic>) {
              throw const FormatException('Item game bukan object.');
            }
            return Game.fromJson(item);
          })
          .toList(growable: false);
    } on FormatException {
      throw const ApiException('Struktur data game tidak valid.');
    }
  }

  Future<GameDetail> fetchGameDetail(int id) async {
    final json = await _getJson(
      Uri.parse('$_baseUrl/game').replace(queryParameters: {'id': '$id'}),
    );
    if (json is! Map<String, dynamic>) {
      throw const ApiException('Respons detail bukan object game.');
    }
    try {
      final detail = GameDetail.fromJson(json);
      if (detail.game.id != id) {
        throw const FormatException('ID detail tidak sesuai.');
      }
      return detail;
    } on FormatException {
      throw const ApiException('Struktur detail game tidak valid.');
    }
  }

  void close() => _client.close();
}
