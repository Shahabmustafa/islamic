import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/core/prayer_streak.dart';
import 'package:testing_project/core/settings.dart';
import 'package:testing_project/features/home/home_screen.dart';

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

  void expectStreak(DateTime now, StreakStatus status, int days, [List<String> missed = const []]) {
    final r = prayerStreakAt(s, now);
    expect((r.status, r.days), (status, days));
    expect(r.missed, missed);
  }

  test('nothing marked is no streak, not a broken one', () {
    expectStreak(at(14), StreakStatus.none, 0);
    expect(encodeStreak(s, at(14)).split('|').last, '');
  });

  test('grows by a day once all five are marked', () {
    full([25, 26]);
    expectStreak(at(10), StreakStatus.brokenToday, 0, ['fajr']);
    s.togglePrayed(day(27), 'fajr');
    expectStreak(at(10), StreakStatus.open, 2);
    full([27]);
    expectStreak(at(20), StreakStatus.complete, 3);
  });

  test('breaks when the time of one prayer ends, and a late tick restores it', () {
    full([24, 25, 26]);
    s.togglePrayed(day(27), 'fajr');
    expectStreak(at(15), StreakStatus.open, 3); // Dhuhr has not ended
    expectStreak(at(17), StreakStatus.brokenToday, 0, ['dhuhr']);
    s.togglePrayed(day(27), 'dhuhr');
    expectStreak(at(17), StreakStatus.open, 3);
  });

  test('a day with a missed prayer does not count, the next starts at 1', () {
    full([24, 25, 27]);
    s.markPrayed(day(26), all.where((k) => k != 'asr'));
    expectStreak(at(20), StreakStatus.complete, 1);
  });

  test('Isha stays open after midnight until Fajr', () {
    full([24, 25]);
    s.markPrayed(day(26), all.take(4));
    expectStreak(at(23, 26), StreakStatus.open, 2);
    expectStreak(at(1), StreakStatus.ishaOpen, 2, ['isha']);
    s.markPrayed(day(26), ['isha']);
    expectStreak(at(1), StreakStatus.open, 3);
  });

  test('yesterday can be put right until today is over', () {
    full([24, 25]);
    s.markPrayed(day(26), all.take(4));
    s.togglePrayed(day(27), 'fajr');
    expectStreak(at(10), StreakStatus.brokenYesterday, 0, ['isha']);
    s.markPrayed(day(26), ['isha']);
    expectStreak(at(10), StreakStatus.open, 3);
  });

  test('the widget gets the moment at which the streak breaks', () {
    full([25, 26]);
    s.togglePrayed(day(27), 'fajr');
    final lines = encodeStreak(s, at(14)).split('\n').map((l) => l.split('|')).toList();
    expect(lines.map((l) => l[1]), ['2-day streak', 'Streak broken', '']);
    final breaks = DateTime.fromMillisecondsSinceEpoch(int.parse(lines[1][0]));
    // Hanafi Asr in late December.
    expect(breaks.isAfter(at(15)) && breaks.isBefore(at(17)), true);
  });

  test('marking tells the app to refresh the widget', () {
    var calls = 0;
    s.onPrayedChanged = () => calls++;
    s.togglePrayed(day(27), 'fajr');
    expect(calls, 1);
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
        s.markPrayed(ago(1), broken ? all.skip(1) : all);
        s.markPrayed(ago(0), broken ? const [] : all);
        await tester.pumpWidget(
          app(
            Scaffold(body: SafeArea(child: HomeScreen(onNavigate: (_) {}, clock: () => at(broken ? 5 : 21)))),
            settings: s,
            repo: loadRepo(),
            textScale: scale,
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        final label = broken ? 'Streak broken' : '9-day streak';
        expect(find.text(tr(label)), findsOneWidget);
        if (broken) {
          final button = find.text(tr('I prayed on time'));
          await tester.scrollUntilVisible(button, 100);
          await tester.tap(button);
          await tester.pump();
          expect(find.text(tr(label)), findsNothing);
          expect(s.isPrayed(ago(1), 'fajr'), true);
        }
      });
    }
  });
}
