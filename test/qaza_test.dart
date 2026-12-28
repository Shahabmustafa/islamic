import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testing_project/core/app_icon.dart';
import 'package:testing_project/core/app_icons.dart';
import 'package:testing_project/core/format.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/core/qaza_log.dart';
import 'package:testing_project/features/home/home_screen.dart';
import 'package:testing_project/features/tools/qaza_screen.dart';

import 'support/harness.dart';

void main() {
  final repo = loadRepo();
  setUpAll(loadFonts);
  tearDown(() => L10n.lang = AppLang.en);

  Future<QazaLog> makeLog([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    return QazaLog(await SharedPreferences.getInstance());
  }

  group('log', () {
    test('counts are saved and read back', () async {
      final log = await makeLog();
      log.addDays(395, QazaPrayer.values);
      log.makeUp(QazaPrayer.fajr);
      log.addMissed(QazaPrayer.asr);
      final again = QazaLog(await SharedPreferences.getInstance());
      expect(again.left(QazaPrayer.fajr), 394);
      expect(again.left(QazaPrayer.asr), 396);
      expect(again.total, 395 * 6);
      expect(again.madeUp, 1);
    });

    test('never goes below zero or above the limit', () async {
      final log = await makeLog();
      log.makeUp(QazaPrayer.isha);
      expect([log.left(QazaPrayer.isha), log.madeUp], [0, 0]);
      log.setLeft(QazaPrayer.isha, QazaLog.maxCount);
      log.addMissed(QazaPrayer.isha);
      log.addDays(500, [QazaPrayer.isha]);
      expect(log.left(QazaPrayer.isha), QazaLog.maxCount);
    });

    test('a snapshot brings back the counts and what was made up', () async {
      final log = await makeLog({'qaza_fajr': 5, 'qaza_made_up': 2});
      final before = log.snapshot();
      log.makeUp(QazaPrayer.fajr);
      log.clear();
      log.restore(before);
      expect([log.left(QazaPrayer.fajr), log.madeUp], [5, 2]);
    });

    test('Witr shows for Hanafi, or while some are left', () async {
      final log = await makeLog();
      expect(log.visible(hanafi: true), contains(QazaPrayer.witr));
      expect(log.visible(hanafi: false), isNot(contains(QazaPrayer.witr)));
      log.addMissed(QazaPrayer.witr);
      expect(log.visible(hanafi: false), contains(QazaPrayer.witr));
    });

    test('periods and thousands', () {
      expect(QazaLog.daysIn(years: 2, months: 3, days: 4), 824);
      expect(fmtCount(7), '7');
      expect(fmtCount(1825), '1,825');
      expect(fmtCount(1234567), '1,234,567');
    });
  });

  test('every text on the screen has an Urdu version', () {
    L10n.lang = AppLang.ur;
    for (final s in [
      for (final q in QazaPrayer.values) ...[
        q.label,
        'One ${q.label} made up',
        '${q.label} left to make up',
      ],
      '1,825 left to make up',
      '12 made up so far',
      '395 added to each prayer',
      'Adds 395 to each prayer',
      'Adds 395 to each prayer, with Witr',
    ]) {
      expect(tr(s), isNot(matches('[A-Za-z]')), reason: s);
    }
  });

  group('screen', () {
    Future<QazaLog> open(
      WidgetTester tester, {
      Map<String, Object> values = const {},
      Widget home = const QazaScreen(),
    }) async {
      mockPlugins();
      setScreen(tester, const Size(360, 780));
      final settings = await makeSettings(values);
      final log = emptyQaza;
      await tester.pumpWidget(
        app(home, settings: settings, repo: repo, qaza: log),
      );
      await tester.pump();
      return log;
    }

    Finder icon(String path) =>
        find.byWidgetPredicate((w) => w is AppIcon && w.asset == path);

    testWidgets('minus makes one up and can be undone', (tester) async {
      final log = await open(tester, values: {'qaza_fajr': 3});
      await tester.tap(icon(AppIcons.removeCircleOutline).first);
      await tester.pumpAndSettle();
      expect([log.left(QazaPrayer.fajr), log.madeUp], [2, 1]);
      expect(find.text('One Fajr made up'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect([log.left(QazaPrayer.fajr), log.madeUp], [3, 0]);
    });

    testWidgets('plus takes the old undo away', (tester) async {
      final log = await open(tester, values: {'qaza_fajr': 3});
      await tester.tap(icon(AppIcons.removeCircleOutline).first);
      await tester.pumpAndSettle();
      await tester.tap(icon(AppIcons.add).first);
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsNothing);
      expect(log.left(QazaPrayer.fajr), 3);
    });

    testWidgets('a missed period is added to every prayer', (tester) async {
      final log = await open(tester);
      expect(find.textContaining('Nothing counted yet'), findsOneWidget);
      await tester.tap(find.text('Add missed days'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), '1');
      await tester.enterText(find.byType(TextField).at(1), '1');
      await tester.pump();
      expect(find.text('Adds 395 to each prayer, with Witr'), findsOneWidget);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(log.total, 395 * 6);
      expect(find.text('2,370'), findsOneWidget);
    });

    testWidgets('a count can be typed', (tester) async {
      final log = await open(tester);
      await tester.tap(find.text('0').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '40');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(log.left(QazaPrayer.fajr), 40);
    });

    testWidgets('clearing asks first', (tester) async {
      final log = await open(tester, values: {'qaza_asr': 9});
      await tester.tap(icon(AppIcons.restartAlt));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keep'));
      await tester.pumpAndSettle();
      expect(log.total, 9);
      await tester.tap(icon(AppIcons.restartAlt));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(log.total, 0);
    });

    testWidgets('dialog and sheet fit a small phone with large text', (
      tester,
    ) async {
      for (final lang in AppLang.values) {
        for (final target in ['12,345', 'Add missed days']) {
          setScreen(tester, const Size(320, 568));
          final settings = await makeSettings({
            'lang': lang.code,
            'qaza_fajr': 12345,
            'qaza_dhuhr': 1,
          });
          await tester.pumpWidget(
            app(
              const QazaScreen(),
              settings: settings,
              repo: repo,
              textScale: 2,
            ),
          );
          await tester.pump();
          final finder = find.text(tr(target));
          await tester.scrollUntilVisible(
            finder,
            100,
            scrollable: find.byType(Scrollable).first,
          );
          // A long label can leave the middle of the button off the screen.
          await tester.ensureVisible(finder);
          await tester.pump();
          await tester.tap(finder);
          await tester.pumpAndSettle();
          tester.view.viewInsets = const FakeViewPadding(bottom: 260);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$lang $target');
          expect(find.byType(TextField), findsWidgets);
          await tester.pumpWidget(const SizedBox());
          tester.view.resetViewInsets();
        }
      }
    });

    testWidgets('Home shows the total and opens the screen', (tester) async {
      await open(
        tester,
        values: {'qaza_fajr': 1200, 'qaza_isha': 34},
        home: Scaffold(body: HomeScreen(onNavigate: (_) {})),
      );
      await tester.tap(find.text('1,234 left to make up'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(QazaScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
