import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uts_mobile_api/pages/detail_page.dart';
import 'package:uts_mobile_api/pages/explorer_shell.dart';
import 'package:uts_mobile_api/pages/home_page.dart';
import 'package:uts_mobile_api/services/api_service.dart';

import 'fake_preferences.dart';
import 'fixtures.dart';

void main() {
  late FakePreferences preferences;

  setUp(() => preferences = FakePreferences());

  Future<void> openApp(
    WidgetTester tester, {
    Future<http.Response> Function(http.Request)? onRequest,
  }) async {
    final service = ApiService(
      client: MockClient(
        onRequest ??
            (request) async {
              final response = request.url.path.endsWith('/games')
                  ? [overwatchJson]
                  : detailJson;
              return http.Response(jsonEncode(response), 200);
            },
      ),
    );
    addTearDown(service.close);
    await tester.pumpWidget(
      MaterialApp(
        home: ExplorerShell(apiService: service, preferences: preferences),
      ),
    );
  }

  Future<void> goTo(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(NavigationDestination, label));
    await tester.pumpAndSettle();
  }

  Finder addHeart(String title) =>
      find.byTooltip('Tambahkan $title ke favorit');
  Finder removeHeart(String title) =>
      find.byTooltip('Hapus $title dari favorit');

  testWidgets(
    'Favorit menunggu penyimpanan dan menyediakan retry ketika pembacaan gagal',
    (tester) async {
      preferences.controls.readGate = Completer<void>();
      await openApp(tester);
      await tester.tap(find.widgetWithText(NavigationDestination, 'Favorit'));
      await tester.pump();
      expect(find.bySemanticsLabel('Memuat game favorit'), findsOneWidget);
      expect(find.textContaining('Belum ada game favorit'), findsNothing);

      preferences.controls.rejectReads = true;
      preferences.controls.readGate!.complete();
      await tester.pumpAndSettle();
      expect(
        find.text('Favorit tidak dapat dimuat dari perangkat.'),
        findsOneWidget,
      );
      preferences.controls.rejectReads = false;
      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Belum ada game favorit'), findsOneWidget);
      await tester.tap(find.text('Jelajahi katalog'));
      await tester.pumpAndSettle();
      expect(find.text('Game Explorer'), findsOneWidget);
      expect(addHeart('Overwatch'), findsOneWidget);
    },
  );

  testWidgets(
    'Hati katalog independen dari tap kartu, Detail dari kedua tab sinkron',
    (tester) async {
      await openApp(tester);
      await tester.pumpAndSettle();
      await tester.ensureVisible(addHeart('Overwatch'));
      await tester.tap(addHeart('Overwatch'));
      await tester.pumpAndSettle();
      expect(find.byType(DetailPage), findsNothing);
      expect(removeHeart('Overwatch'), findsOneWidget);

      await tester.ensureVisible(find.text('Overwatch'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Overwatch'));
      await tester.pumpAndSettle();
      expect(find.byType(DetailPage), findsOneWidget);
      expect(removeHeart('Overwatch'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Game Explorer'), findsOneWidget);

      await goTo(tester, 'Favorit');
      expect(find.text('1 game favorit'), findsOneWidget);
      await tester.ensureVisible(find.text('Overwatch'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Overwatch'));
      await tester.pumpAndSettle();
      expect(find.byType(DetailPage), findsOneWidget);
      expect(removeHeart('Overwatch'), findsOneWidget);
      await tester.tap(removeHeart('Overwatch'));
      await tester.pumpAndSettle();
      expect(addHeart('Overwatch'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Game Favorit'), findsOneWidget);
      expect(find.textContaining('Belum ada game favorit'), findsOneWidget);
      await goTo(tester, 'Katalog');
      expect(addHeart('Overwatch'), findsOneWidget);
    },
  );

  testWidgets(
    'Favorit dapat dibuka ulang saat katalog gagal dan dihapus dari kartu',
    (tester) async {
      await openApp(tester);
      await tester.pumpAndSettle();
      await tester.ensureVisible(addHeart('Overwatch'));
      await tester.tap(addHeart('Overwatch'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox.shrink());
      await openApp(
        tester,
        onRequest: (_) async => http.Response('error', 500),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Data gagal dimuat.'), findsOneWidget);
      await goTo(tester, 'Favorit');
      expect(find.text('Overwatch'), findsOneWidget);
      await tester.tap(removeHeart('Overwatch'));
      await tester.pumpAndSettle();
      expect(find.byType(DetailPage), findsNothing);
      expect(find.textContaining('Belum ada game favorit'), findsOneWidget);
    },
  );

  testWidgets('Penghapusan yang gagal memulihkan kartu dan menampilkan pesan', (
    tester,
  ) async {
    preferences.values[FakePreferences.favoritesKey] = jsonEncode([
      overwatchJson,
    ]);
    await openApp(tester);
    await tester.pumpAndSettle();
    await goTo(tester, 'Favorit');

    preferences.controls.rejectWrites = true;
    await tester.tap(removeHeart('Overwatch'));
    await tester.pumpAndSettle();
    expect(find.text('Overwatch'), findsOneWidget);
    expect(
      find.text('Perubahan favorit gagal disimpan. Coba lagi.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Katalog mempertahankan query, genre, dan posisi scroll saat pindah tab',
    (tester) async {
      final games = List.generate(
        12,
        (index) => {
          ...overwatchJson,
          'id': 1000 + index,
          'title': 'Arena $index',
          'genre': index.isEven ? 'Shooter' : 'Strategy',
        },
      );
      var requests = 0;
      await openApp(
        tester,
        onRequest: (_) async {
          requests++;
          return http.Response(jsonEncode(games), 200);
        },
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'arena');
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Shooter').last);
      await tester.pumpAndSettle();
      expect(find.text('6 dari 12 game'), findsOneWidget);

      final list = find.descendant(
        of: find.byType(HomePage),
        matching: find.byType(ListView),
      );
      final scrollable = find
          .descendant(of: list, matching: find.byType(Scrollable))
          .first;
      await tester.drag(list, const Offset(0, -460));
      await tester.pumpAndSettle();
      final position = tester.state<ScrollableState>(scrollable).position;
      final offset = position.pixels;
      expect(offset, greaterThan(0));

      await goTo(tester, 'Favorit');
      await goTo(tester, 'Katalog');
      expect(tester.state<ScrollableState>(scrollable).position.pixels, offset);
      position.jumpTo(0);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'arena',
      );
      expect(
        tester
            .state<FormFieldState<String>>(
              find.byType(DropdownButtonFormField<String>),
            )
            .value,
        'Shooter',
      );
      expect(find.text('6 dari 12 game'), findsOneWidget);
      expect(requests, 1);
    },
  );
}
