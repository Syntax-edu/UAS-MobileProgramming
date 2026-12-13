import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uts_mobile_api/pages/home_page.dart';
import 'package:uts_mobile_api/services/api_service.dart';
import 'package:uts_mobile_api/widgets/game_card.dart';
import 'package:uts_mobile_api/widgets/game_image.dart';
import 'fixtures.dart';

void main() {
  Future<void> openHome(WidgetTester tester, MockClient client) async {
    final service = ApiService(client: client);
    addTearDown(service.close);
    await tester.pumpWidget(MaterialApp(home: HomePage(apiService: service)));
  }

  testWidgets('Loading berubah menjadi katalog', (tester) async {
    final response = Completer<http.Response>();
    await openHome(tester, MockClient((_) => response.future));
    expect(find.text('Game Explorer'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    response.complete(http.Response(jsonEncode([overwatchJson]), 200));
    await tester.pumpAndSettle();
    expect(find.text('Overwatch'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('1 dari 1 game'), findsOneWidget);
  });
  testWidgets('Error HTTP dan Coba Lagi', (tester) async {
    var requests = 0;
    await openHome(
      tester,
      MockClient((_) async {
        return ++requests == 1
            ? http.Response('error', 500)
            : http.Response(jsonEncode([overwatchJson]), 200);
      }),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Data gagal dimuat.'), findsOneWidget);
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(requests, 2);
    expect(find.text('Overwatch'), findsOneWidget);
  });
  testWidgets('Respons kosong menampilkan pesan', (tester) async {
    await openHome(tester, MockClient((_) async => http.Response('[]', 200)));
    await tester.pumpAndSettle();
    expect(find.text('Data tidak tersedia.'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
  });
  testWidgets('Pencarian, hasil kosong, dan reset tanpa request tambahan', (
    tester,
  ) async {
    var requests = 0;
    await openHome(
      tester,
      MockClient((_) async {
        requests++;
        return http.Response(jsonEncode([overwatchJson, elvenarJson]), 200);
      }),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'eLvEnAr');
    await tester.pumpAndSettle();
    expect(find.text('1 dari 2 game'), findsOneWidget);
    expect(
      tester.widget<GameCard>(find.byType(GameCard)).game.title,
      'Elvenar',
    );
    await tester.enterText(find.byType(TextField), 'zzzz-no-game');
    await tester.pumpAndSettle();
    expect(
      find.text('Tidak ada game yang sesuai pencarian dan genre.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Reset filter'));
    await tester.pumpAndSettle();
    expect(find.text('2 dari 2 game'), findsOneWidget);
    expect(requests, 1);
  });
  testWidgets('Genre dan pencarian dapat digabung', (tester) async {
    await openHome(
      tester,
      MockClient(
        (_) async =>
            http.Response(jsonEncode([overwatchJson, elvenarJson]), 200),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Strategy').last);
    await tester.pumpAndSettle();
    expect(find.text('1 dari 2 game'), findsOneWidget);
    expect(
      tester.widget<GameCard>(find.byType(GameCard)).game.genre,
      'Strategy',
    );
    await tester.enterText(find.byType(TextField), 'Overwatch');
    await tester.pumpAndSettle();
    expect(find.text('0 dari 2 game'), findsOneWidget);
    await tester.tap(find.text('Reset filter'));
    await tester.pumpAndSettle();
    expect(find.text('2 dari 2 game'), findsOneWidget);
  });
  testWidgets('Pull-to-refresh memperbarui daftar', (tester) async {
    var requests = 0;
    await openHome(
      tester,
      MockClient((_) async {
        return http.Response(
          jsonEncode(++requests == 1 ? [overwatchJson] : [elvenarJson]),
          200,
        );
      }),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(requests, 2);
    expect(find.text('Elvenar'), findsOneWidget);
  });
  testWidgets('Muat ulang mencegah request katalog tumpang tindih', (
    tester,
  ) async {
    final response = Completer<http.Response>();
    var requests = 0;
    await openHome(
      tester,
      MockClient((_) async {
        if (++requests == 1) {
          return http.Response(jsonEncode([overwatchJson]), 200);
        }
        return response.future;
      }),
    );
    await tester.pumpAndSettle();

    final reload = find.byWidgetPredicate(
      (widget) =>
          widget is IconButton && widget.tooltip == 'Muat ulang katalog',
    );
    final onPressed = tester.widget<IconButton>(reload).onPressed!;
    onPressed();
    onPressed();
    await tester.pump();
    expect(requests, 2);
    expect(tester.widget<IconButton>(reload).onPressed, isNull);

    response.complete(http.Response(jsonEncode([elvenarJson]), 200));
    await tester.pumpAndSettle();
    expect(find.text('Elvenar'), findsOneWidget);
    expect(tester.widget<IconButton>(reload).onPressed, isNotNull);
  });
  testWidgets('Genre yang hilang setelah refresh tidak aktif kembali', (
    tester,
  ) async {
    var requests = 0;
    await openHome(
      tester,
      MockClient((_) async {
        final games = ++requests == 2
            ? [overwatchJson]
            : [overwatchJson, elvenarJson];
        return http.Response(jsonEncode(games), 200);
      }),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Strategy').last);
    await tester.pumpAndSettle();
    expect(find.text('1 dari 2 game'), findsOneWidget);

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('Muat ulang katalog'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Semua genre'), findsOneWidget);
    expect(find.text('2 dari 2 game'), findsOneWidget);
  });
  testWidgets('Detail, retry detail, dan kembali', (tester) async {
    var detailRequests = 0;
    await openHome(
      tester,
      MockClient((request) async {
        if (request.url.path.endsWith('/games')) {
          return http.Response(jsonEncode([overwatchJson]), 200);
        }
        return ++detailRequests == 1
            ? http.Response('error', 404)
            : http.Response(jsonEncode(detailJson), 200);
      }),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Overwatch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Overwatch'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Detail gagal dimuat.'), findsOneWidget);
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Tentang game'), findsOneWidget);
    final description = find.text(
      detailJson['description'] as String,
      findRichText: true,
    );
    await tester.scrollUntilVisible(description, 200);
    expect(description, findsOneWidget);
    expect(detailRequests, 2);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Game Explorer'), findsOneWidget);
  });
  testWidgets('Gambar HTTP gagal memiliki fallback tanpa exception UI', (
    tester,
  ) async {
    // HTTP gambar pada widget test dikembalikan sebagai HTTP 400 oleh Flutter.
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 200,
            child: GameImage(
              url: 'https://www.freetogame.com/missing.jpg',
              label: 'Gagal',
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(
      () async => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Gambar tidak tersedia'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Layar 320 piksel aman dari overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await openHome(
      tester,
      MockClient((_) async => http.Response(jsonEncode([overwatchJson]), 200)),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
