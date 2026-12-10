import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uts_mobile_api/models/game.dart';
import 'package:uts_mobile_api/models/game_detail.dart';
import 'package:uts_mobile_api/services/api_service.dart';
import 'fixtures.dart';

void main() {
  test('Model mengubah JSON asli dan tanggal menjadi tipe Dart', () {
    final game = Game.fromJson(Map<String, dynamic>.from(overwatchJson));
    expect(game.id, 540);
    expect(game.title, 'Overwatch');
    expect(game.formattedReleaseDate, '04/10/2022');
  });
  test('Null aman dan ID tidak valid ditolak', () {
    final game = Game.fromJson({
      'id': 540,
      'title': null,
      'release_date': null,
    });
    expect(game.title, 'Tanpa judul');
    expect(game.formattedReleaseDate, 'Tidak tersedia');
    expect(() => Game.fromJson({'id': null}), throwsFormatException);
    expect(() => Game.fromJson({'id': '540'}), throwsFormatException);
  });
  test('Detail dengan field opsional null aman', () {
    final detail = GameDetail.fromJson({
      ...overwatchJson,
      'description': null,
      'minimum_system_requirements': null,
      'screenshots': [
        null,
        {'image': null},
        {'image': 'https://www.freetogame.com/g/540/overwatch-2-1.jpg'},
      ],
    });
    expect(detail.requirements, isNull);
    expect(detail.description, overwatchJson['short_description']);
    expect(detail.screenshots, hasLength(1));
  });
  test('GET katalog dan decode list model', () async {
    final service = ApiService(
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.toString(), 'https://www.freetogame.com/api/games');
        expect(request.headers['Accept'], 'application/json');
        return http.Response(jsonEncode([overwatchJson, elvenarJson]), 200);
      }),
    );
    addTearDown(service.close);
    expect((await service.fetchGames()).map((g) => g.title), [
      'Overwatch',
      'Elvenar',
    ]);
  });
  test('GET detail memakai ID dan mem-parsing spesifikasi', () async {
    final service = ApiService(
      client: MockClient((request) async {
        expect(request.url.path, '/api/game');
        expect(request.url.queryParameters, {'id': '540'});
        return http.Response(jsonEncode(detailJson), 200);
      }),
    );
    addTearDown(service.close);
    final detail = await service.fetchGameDetail(540);
    expect(detail.requirements?.memory, '6 GB RAM');
    expect(detail.status, 'Live');
  });
  for (final status in [404, 429, 500]) {
    test('HTTP $status menjadi pesan error', () async {
      final service = ApiService(
        client: MockClient((_) async => http.Response('error', status)),
      );
      addTearDown(service.close);
      await expectLater(
        service.fetchGames(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('$status'),
          ),
        ),
      );
    });
  }
  for (final body in ['not JSON', '{}', '[null]', '[{"id":"invalid"}]']) {
    test('Katalog rusak ditolak: $body', () async {
      final service = ApiService(
        client: MockClient((_) async => http.Response(body, 200)),
      );
      addTearDown(service.close);
      await expectLater(service.fetchGames(), throwsA(isA<ApiException>()));
    });
  }
  test('Daftar kosong valid', () async {
    final service = ApiService(
      client: MockClient((_) async => http.Response('[]', 200)),
    );
    addTearDown(service.close);
    expect(await service.fetchGames(), isEmpty);
  });
  test('ID detail berbeda ditolak', () async {
    final service = ApiService(
      client: MockClient(
        (_) async => http.Response(jsonEncode(detailJson), 200),
      ),
    );
    addTearDown(service.close);
    await expectLater(
      service.fetchGameDetail(347),
      throwsA(isA<ApiException>()),
    );
  });
  test('Koneksi gagal dan timeout menjadi ApiException', () async {
    for (final error in [
      http.ClientException('offline'),
      TimeoutException('slow'),
    ]) {
      final service = ApiService(client: MockClient((_) async => throw error));
      addTearDown(service.close);
      await expectLater(service.fetchGames(), throwsA(isA<ApiException>()));
    }
  });
}
