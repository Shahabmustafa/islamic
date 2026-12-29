import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:noorvia/core/l10n.dart';
import 'package:noorvia/core/prayer_streak.dart';
import 'package:noorvia/core/settings.dart';
import 'package:noorvia/core/ui/app_widgets.dart';
import 'package:noorvia/features/home/home_screen.dart';
import 'package:noorvia/features/tools/streak_screen.dart';

import 'support/harness.dart';

const all = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

DateTime at(int hour, [int day = 27]) => DateTime(2026, 12, day, hour);

DateTime day(int d) => DateTime(2026, 12, d);

void main() {
  late AppSettings s;
  setUp(() async {
    s = await makeSettings();
    // A place in the time zone of this machine, so that noon is about 12:00.
    final offset = at(12).timeZoneOffset.inMinutes / 60;
    s.setLocation(
      AppLocation(
        name: 'Here',
        lat: 24.86,
        lon: offset * 15,
        utcOffsetHours: offset,
      ),
    );
    L10n.lang = AppLang.en;
  });
  tearDown(() => L10n.lang = AppLang.en);

  void full(Iterable<int> days) {
    for (final d in days) {
      s.markPrayed(day(d), all);
    }
  }

  void expectStreak(DateTime now, StreakStatus status, int days) {
    final r = prayerStreakAt(s, now);
    expect((r.status, r.days), (status, days));
  }

  test('nothing marked is no streak, not a broken one', () {
    expectStreak(at(14), StreakStatus.none, 0);
    expect(encodeStreak(s, at(14)).split('|').last, '');
  });

  test('one prayer is enough for a day', () {
    s.markPrayed(day(25), ['fajr']);
    s.markPrayed(day(26), ['isha']);
    expectStreak(at(10), StreakStatus.open, 2);
    s.markPrayed(day(27), ['dhuhr']);
    expectStreak(at(15), StreakStatus.counted, 3);
    full([27]);
    expectStreak(at(23), StreakStatus.counted, 3);
  });

  test('missed prayers do not break it while the day has one', () {
    s.markPrayed(day(26), ['fajr']);
    s.markPrayed(day(27), ['fajr']);
    expectStreak(at(23), StreakStatus.counted, 2);
  });

  test('a day without any prayer breaks it after its Isha is over', () {
    full([24, 25]);
    expectStreak(at(23, 26), StreakStatus.open, 2);
    expectStreak(at(1), StreakStatus.ishaOpen, 2);
    expectStreak(at(10), StreakStatus.broken, 0);
    expectStreak(at(10, 28), StreakStatus.none, 0);
    // The next prayer starts a new one.
    s.markPrayed(day(27), ['dhuhr']);
    expectStreak(at(14), StreakStatus.counted, 1);
    // A late tick for a prayer that was prayed brings the old one back.
    s.markPrayed(day(26), ['maghrib']);
    expectStreak(at(14), StreakStatus.counted, 4);
  });

  test('the widget gets the moment at which the streak breaks', () {
    s.markPrayed(day(26), ['asr']);
    s.markPrayed(day(27), ['fajr']);
    final lines = encodeStreak(s, at(14)).split('\n').map((l) => l.split('|')).toList();
    expect(lines.map((l) => l[1]), ['2-day streak', 'Streak broken', '']);
    final breaks = DateTime.fromMillisecondsSinceEpoch(int.parse(lines[1][0]));
    // Fajr after the day without a prayer.
    expect(breaks.isAfter(at(4, 29)) && breaks.isBefore(at(8, 29)), true);
  });

  test('marking tells the app to refresh the widget', () {
    var calls = 0;
    s.onPrayedChanged = () => calls++;
    s.togglePrayed(day(27), 'fajr');
    expect(calls, 1);
  });

  group('history', () {
    PrayerHistory history(int hour) => PrayerHistory(s, at(hour));

    test('a full day is a point, and the longest streak stays', () {
      full([1, 2, 3, 10, 11, 26]);
      s.markPrayed(day(25), all.take(4));
      s.markPrayed(day(12), ['isha']);
      expect(history(1).points, 6);
      expect(history(1).longest, 3);
      s.markPrayed(day(13), ['isha']);
      expect(history(1).longest, 4);
      expect(history(1).total, 6 * 5 + 4 + 2);
    });

    test('every point is kept, also after more than a year', () {
      s.markPrayed(DateTime(2024, 1, 1), all);
      full([26]);
      expect(history(1).points, 2);
    });

    test('a prayer is qaza once its time ends without a mark', () {
      full([25]);
      s.markPrayed(day(26), all.where((k) => k != 'asr'));
      expect(history(17).marksOf(day(26)), [
        for (final k in all) k == 'asr' ? PrayerMark.qaza : PrayerMark.prayed,
      ]);
      expect(history(17).marksOf(day(27)), [
        PrayerMark.qaza,
        PrayerMark.qaza,
        PrayerMark.open,
        PrayerMark.upcoming,
        PrayerMark.upcoming,
      ]);
      expect(history(17).markOf(day(28), 'fajr'), PrayerMark.upcoming);
    });

    test('Isha of yesterday is qaza only after Fajr', () {
      s.markPrayed(day(26), all.take(4));
      expect(history(1).markOf(day(26), 'isha'), PrayerMark.open);
      expect(history(10).markOf(day(26), 'isha'), PrayerMark.qaza);
    });

    test('nothing is qaza before the first mark', () {
      expect(history(23).marksOf(day(27)).toSet(), {
        PrayerMark.untracked,
        PrayerMark.open,
      });
      s.togglePrayed(day(26), 'asr');
      expect(history(1).marksOf(day(26)), [
        PrayerMark.untracked,
        PrayerMark.untracked,
        PrayerMark.prayed,
        PrayerMark.qaza,
        PrayerMark.open,
      ]);
      expect(history(1).markOf(day(25), 'isha'), PrayerMark.untracked);
    });
  });

  group('Streak screen', () {
    setUpAll(loadFonts);

    for (final (name, lang, dark, scale) in [
      ('en', AppLang.en, false, 1.0),
      ('ur-dark', AppLang.ur, true, 1.0),
      ('en-320-large', AppLang.en, false, 1.6),
      ('ta-320-large', AppLang.ta, false, 1.6),
    ]) {
      testWidgets('a missed prayer can be ticked in the calendar: $name', (
        tester,
      ) async {
        setScreen(tester, Size(name.contains('320') ? 320 : 360, 1200));
        s.setLang(lang);
        s.setThemeMode(dark ? ThemeMode.dark : ThemeMode.light);
        full([2, 3, 4, 5, 6, 7, 8, 10, 11, 12, 15, 16, 17, 18, 20, 21, 22, 23, 24, 26]);
        s.markPrayed(day(9), all.take(3));
        s.markPrayed(day(13), all.skip(1));
        s.markPrayed(day(19), ['fajr', 'maghrib']);
        s.markPrayed(day(25), all.where((k) => k != 'asr'));
        s.markPrayed(day(27), all.take(3));
        await tester.pumpWidget(
          app(
            StreakScreen(clock: () => at(17)),
            settings: s,
            repo: loadRepo(),
            textScale: scale,
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        // No prayer on the 14th; the days after it have at least one.
        expect(find.text(tr('13-day streak')), findsOneWidget);

        final cell = find.text('25');
        await tester.scrollUntilVisible(cell, 100, scrollable: find.byType(Scrollable).first);
        await tester.tap(cell);
        await tester.pump();
        expect(find.text(tr('4 prayed, 1 qaza')), findsOneWidget);
        expect(find.byType(HonestyNote), findsOneWidget);

        final asr = find.text(tr('Asr'));
        await tester.scrollUntilVisible(asr, 100, scrollable: find.byType(Scrollable).first);
        await tester.tap(asr);
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(s.isPrayed(day(25), 'asr'), true);
        expect(prayerStreakAt(s, at(17)).days, 13);
      });
    }
  });

  testWidgets('every part of the streak screen fits in every language', (
    tester,
  ) async {
    await tester.runAsync(loadFonts);
    // High enough to show the whole list at once.
    setScreen(tester, const Size(320, 3000));
    full([25]);
    s.markPrayed(day(26), all.skip(1));
    for (final lang in AppLang.values) {
      s.setLang(lang);
      await tester.pumpWidget(
        app(
          StreakScreen(key: ValueKey(lang), clock: () => at(17)),
          settings: s,
          repo: loadRepo(),
          textScale: 2,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: lang.code);
      expect(find.text(tr('Isha')), findsOneWidget);
    }
  });

  group('Home', () {
    setUpAll(loadFonts);
    DateTime ago(int n) => day(27 - n);

    for (final (name, lang, dark, scale, broken) in [
      ('en', AppLang.en, false, 1.0, false),
      ('ur-dark', AppLang.ur, true, 1.0, true),
      ('en-320-large', AppLang.en, false, 1.6, true),
      ('ur-320-large', AppLang.ur, false, 1.6, false),
    ]) {
      testWidgets('shows the streak: $name', (tester) async {
        mockPlugins();
        setScreen(tester, Size(name.contains('320') ? 320 : 360, 820));
        s.setLang(lang);
        s.setThemeMode(dark ? ThemeMode.dark : ThemeMode.light);
        for (var d = 2; d < 9; d++) {
          s.markPrayed(ago(d), all);
        }
        s.markPrayed(ago(1), broken ? const [] : all);
        s.markPrayed(ago(0), broken ? const [] : all);
        await tester.pumpWidget(
          app(
            Scaffold(body: SafeArea(child: HomeScreen(onNavigate: (_) {}, clock: () => at(broken ? 10 : 21)))),
            settings: s,
            repo: loadRepo(),
            textScale: scale,
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        final label = broken ? 'Streak broken' : '9-day streak';
        expect(find.text(tr(label)), findsOneWidget);
        expect(find.byType(HonestyNote), findsOneWidget);
        if (broken) {
          final button = find.text(tr('Open yesterday'));
          await tester.scrollUntilVisible(button, 100);
          await tester.ensureVisible(button);
          await tester.pump();
          await tester.tap(button);
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          final screen = find.byType(StreakScreen);
          expect(tester.widget<StreakScreen>(screen).day, ago(1));
          await tester.tap(find.byType(BackButton));
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          // A tick for one prayer is enough to bring it back.
          s.markPrayed(ago(1), ['fajr']);
          await tester.pump();
          expect(find.text(tr(label)), findsNothing);
        }
      });
    }
  });
}
