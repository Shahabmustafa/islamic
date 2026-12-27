import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:testing_project/features/quran/reader_screen.dart';

import 'support/harness.dart';

void main() {
  final repo = loadRepo();
  setUpAll(loadFonts);

  testWidgets('the reader is not pulled back to the recitation', (
    tester,
  ) async {
    mockPlugins();
    setScreen(tester, const Size(360, 780));
    final audio = FakeAudio(repo.surah(2))..ayahIndex = 0;
    await tester.pumpWidget(
      app(
        ReaderScreen(surah: repo.surah(2)),
        settings: await makeSettings({}),
        repo: repo,
        audio: audio,
      ),
    );
    await tester.pumpAndSettle();
    Set<int> visible() => {
      for (final p
          in tester
              .widget<ScrollablePositionedList>(
                find.byType(ScrollablePositionedList),
              )
              .itemPositionsNotifier!
              .itemPositions
              .value)
        p.index,
    };
    void playing(int index) => audio
      ..ayahIndex = index
      ..notifyListeners();

    // Reading along: the page moves with the voice.
    for (var i = 1; i <= 8; i++) {
      playing(i);
      await tester.pumpAndSettle();
      expect(visible(), contains(i + 1));
    }

    // Reading on alone: later ayahs do not bring the page back.
    for (var i = 0; i < 6; i++) {
      await tester.drag(
        find.byType(ScrollablePositionedList),
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();
    }
    final here = visible();
    expect(here, isNot(contains(9)));
    playing(9);
    await tester.pumpAndSettle();
    expect(visible(), here);
  });
}
