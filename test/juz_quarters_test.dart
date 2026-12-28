import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/data/juz_quarters.dart';
import 'package:testing_project/features/quran/quran_screen.dart';
import 'package:testing_project/features/quran/reader_screen.dart';

import 'support/harness.dart';

void main() {
  setUpAll(loadFonts);
  final repo = loadRepo();

  test('the quarters fit the juz and the signs in the Quran text', () {
    expect(juzQuarters, hasLength(30));
    var last = 0;
    for (final (j, quarters) in juzQuarters.indexed) {
      expect(quarters, hasLength(4));
      final start = repo.juzStarts[j];
      expect(quarters.first, (start.surah.number, start.ayah));
      for (final (surah, number) in quarters) {
        final ayah = repo.surah(surah).ayahs[number - 1];
        expect(ayah.juz, j + 1, reason: '$surah:$number');
        expect(ayah.global, greaterThan(last));
        last = ayah.global;
        // The text marks each of these places, except at the head of a surah.
        expect(
          number == 1 || ayah.arabic.contains('\u06DE'),
          true,
          reason: '$surah:$number',
        );
      }
    }
  });

  testWidgets('a juz opens at the part that is chosen', (tester) async {
    mockPlugins();
    setScreen(tester, const Size(360, 780));
    await tester.pumpWidget(
      app(
        const Scaffold(body: QuranScreen()),
        settings: await makeSettings({}),
        repo: repo,
        audio: FakeAudio(),
      ),
    );
    await tester.tap(find.text('Juz'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Juz 2'));
    await tester.pumpAndSettle();
    expect(find.text('From the start'), findsOneWidget);
    await tester.tap(find.text('From the half'));
    await tester.pumpAndSettle();
    final reader = tester.widget<ReaderScreen>(find.byType(ReaderScreen));
    expect((reader.surah.number, reader.startAyah), juzQuarters[1][2]);
    expect(find.text('From the half'), findsNothing);
  });
}
