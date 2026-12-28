import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/app_icon.dart';
import 'package:testing_project/core/app_icons.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/core/ui/app_widgets.dart';
import 'package:testing_project/features/home/home_screen.dart';
import 'package:testing_project/features/quran/quran_screen.dart';
import 'package:testing_project/features/quran/reader_screen.dart';
import 'package:testing_project/features/tools/leaderboard_screen.dart';

import 'support/harness.dart';

void main() {
  final repo = loadRepo();
  setUpAll(loadFonts);
  tearDown(() => L10n.lang = AppLang.en);

  Future<void> open(
    WidgetTester tester, {
    Widget? screen,
    bool login = true,
    Size size = const Size(360, 780),
    double textScale = 1,
    Map<String, Object> settings = const {},
  }) async {
    mockPlugins();
    setScreen(tester, size);
    await tester.pumpWidget(
      app(
        Scaffold(body: SafeArea(child: screen ?? HomeScreen(onNavigate: (_) {}))),
        settings: await makeSettings({'locName': 'Peshawar', ...settings}),
        repo: repo,
        auth: login ? FakeAuth() : null,
        textScale: textScale,
      ),
    );
    await tester.pump();
  }

  testWidgets('the leaderboard is on Home without scrolling', (tester) async {
    await open(tester);
    final row = find.byType(LeaderboardRow);
    // 72 is the height of the tab bar.
    expect(tester.getRect(row).bottom, lessThan(780 - 72));
    await tester.tap(row);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LeaderboardScreen), findsOneWidget);
    expect(find.text('Log in to see the leaderboard'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('no leaderboard while login is not set up', (tester) async {
    await open(tester, login: false);
    expect(find.text('Leaderboard'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('tool labels are never cut or broken inside a word', (
    tester,
  ) async {
    for (final lang in AppLang.values) {
      for (final (size, scale) in [
        (const Size(360, 3000), 1.0),
        (const Size(320, 6000), 2.0),
      ]) {
        await open(
          tester,
          size: size,
          textScale: scale,
          settings: {'lang': lang.code},
        );
        final cells = find.descendant(
          of: find.byType(ToolGrid),
          matching: find.byType(RichText),
        );
        var labels = 0;
        for (final e in cells.evaluate()) {
          final box = e.renderObject! as RenderBox;
          labels++;
          expect(
            box.getMinIntrinsicWidth(double.infinity),
            lessThanOrEqualTo(box.size.width + 0.5),
            reason: '${lang.code} $scale ${(e.widget as RichText).text}',
          );
        }
        expect(labels, 8);
        await tester.pumpWidget(const SizedBox());
      }
    }
  });

  testWidgets('the Quran tab continues where the reader stopped', (
    tester,
  ) async {
    await open(
      tester,
      screen: const QuranScreen(),
      settings: {'lastSurah': 18, 'lastAyah': 10},
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is AppIcon && w.asset == AppIcons.bookmark,
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Al-Kahf, ayah 10'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(
      tester.widget<ReaderScreen>(find.byType(ReaderScreen)).startAyah,
      10,
    );
    await tester.pumpWidget(const SizedBox());

    await open(tester, screen: const QuranScreen());
    expect(find.text('Continue reading'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
