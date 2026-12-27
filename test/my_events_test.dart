import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/core/my_events.dart';
import 'package:testing_project/core/notification_service.dart';
import 'package:testing_project/core/prayer_service.dart';
import 'package:testing_project/core/settings.dart';
import 'package:testing_project/features/tools/hijri_screen.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'support/harness.dart';

MyEvent _event({
  String title = 'Umrah',
  int month = 9,
  int day = 1,
  int? year,
  bool remind = true,
}) => MyEvent(
  id: 0,
  title: title,
  month: month,
  day: day,
  year: year,
  remind: remind,
);

void main() {
  tzdata.initializeTimeZones();
  final karachi = tz.getLocation('Asia/Karachi');
  tearDown(() => L10n.lang = AppLang.en);

  test('gregorianFor undoes hijriFor with every adjustment', () {
    for (var off = -2; off <= 2; off++) {
      for (var i = 0; i < 800; i++) {
        final d = DateTime(2026, 12, 27 + i);
        final h = hijriFor(d, off);
        expect(gregorianFor(h.hYear, h.hMonth, h.hDay, off), d);
      }
    }
  });

  test('a yearly event moves to the next Hijri year after its day', () {
    final e = _event();
    expect(e.nextDate(DateTime(2026, 12, 27), 0), DateTime(2027, 2, 8));
    expect(e.nextDate(DateTime(2027, 2, 8, 23), 0), DateTime(2027, 2, 8));
    expect(
      e.nextDate(DateTime(2027, 2, 9), 0),
      gregorianFor(1449, 9, 1, 0),
    );
    expect(e.nextDate(DateTime(2026, 12, 27), -1), DateTime(2027, 2, 9));
  });

  test('a single event keeps its date; day 30 fits months of 29 days', () {
    final once = _event(year: 1448);
    expect(once.nextDate(DateTime(2028), 0), DateTime(2027, 2, 8));
    expect(once.dayIn(1449), null);
    final last = _event(month: 6, day: 30);
    for (var y = 1448; y < 1460; y++) {
      expect(last.dayIn(y), HijriCalendar().getDaysInMonth(y, 6));
    }
  });

  test('coming events are listed first, then passed ones', () {
    final list = myEventsByDate([
      _event(title: 'old', month: 1, year: 1448),
      _event(title: 'older', month: 1, year: 1447),
      _event(title: 'far', month: 12),
      _event(title: 'near', month: 9),
    ], DateTime(2026, 12, 27, 15), 0);
    expect([for (final e in list) e.event.title], [
      'near',
      'far',
      'old',
      'older',
    ]);
    expect(list.first.daysAway, 43);
  });

  test('events are saved, changed and deleted, and reschedule alerts', () async {
    final s = await makeSettings();
    var synced = 0;
    s.onScheduleChanged = () => synced++;
    s.saveMyEvent(_event(title: 'A "quoted" نام'));
    s.saveMyEvent(_event(title: 'B', year: 1450));
    expect([for (final e in s.myEvents) e.id], [1, 2]);
    s.saveMyEvent(_event(title: 'C').withId(2));
    s.deleteMyEvent(1);
    s.saveMyEvent(_event(title: 'D', day: 30, year: 1449, remind: false));
    expect(synced, 5);
    final again = AppSettings(await SharedPreferences.getInstance()).myEvents;
    expect(
      [for (final e in again) (e.id, e.title, e.day, e.year, e.remind)],
      [(2, 'C', 1, null, true), (3, 'D', 30, 1449, false)],
    );
  });

  test('damaged saved events do not stop the app', () async {
    for (final saved in ['{oops', '[1, {"id": 1}, {"id":1,"title":"x","month":13,"day":1}]']) {
      expect((await makeSettings({'myEvents': saved})).myEvents, isEmpty);
    }
  });

  test('reminders fire at 7 AM, only when asked for, nearest ten', () async {
    final s = await makeSettings({'lang': 'ur'});
    s.saveMyEvent(_event(title: 'Safar 5'));
    s.saveMyEvent(_event(title: 'quiet', remind: false));
    s.saveMyEvent(_event(title: 'past', month: 1, year: 1448));
    tz.TZDateTime at(int y, int m, int d, int h) =>
        tz.TZDateTime(karachi, y, m, d, h);
    final a = myEventAlertsFor(s, at(2027, 2, 8, 6)).single;
    expect(a.at, at(2027, 2, 8, 7));
    expect(a.title, 'Safar 5');
    expect(a.body, '1 رمضان 1448 ھ');
    final next = myEventAlertsFor(s, at(2027, 2, 8, 7)).single;
    expect(next.at.year, 2028);
    for (var d = 1; d <= 12; d++) {
      s.saveMyEvent(_event(title: '$d', month: 10, day: d));
    }
    final all = myEventAlertsFor(s, at(2027, 2, 8, 6));
    expect(all.length, 10);
    expect(all.last.title, '9');
  });

  testWidgets('add from a day, edit and delete in the calendar', (
    tester,
  ) async {
    setScreen(tester, const Size(400, 1600));
    final s = await makeSettings();
    await tester.pumpWidget(
      app(const HijriScreen(), settings: s, repo: loadRepo()),
    );
    await tester.tap(find.text('12').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Write a name for the event'), findsOneWidget);
    await tester.enterText(find.byType(TextField), ' Walima ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final today = hijriFor(DateTime.now(), 0);
    final saved = s.myEvents.single;
    expect((saved.title, saved.month, saved.yearly), (
      'Walima',
      today.hMonth,
      true,
    ));

    await tester.tap(find.text('Walima'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Every year'));
    await tester.pumpAndSettle();
    // Tests run on a desktop, where notifications are always refused.
    await tester.tap(find.text('Remind me'));
    await tester.pumpAndSettle();
    expect(
      find.text('Notifications are blocked. Allow them in system settings.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(s.myEvents.single.year, today.hYear);
    expect(s.myEvents.single.remind, false);

    await tester.tap(find.text('Walima'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete event'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(s.myEvents, isEmpty);
    expect(find.text('Walima'), findsNothing);
  });

  test('all new texts have an Urdu version', () {
    L10n.lang = AppLang.ur;
    for (final t in [
      'Next on 8 Feb 2027',
      'On 8 Feb 2027',
      '1 Ramadan every year, next 8 Feb 2027',
      '30 Jumada al-Awwal every year, next 8 Feb 2027',
      '1 Ramadan 1448, 8 Feb 2027',
      'Last updated 27 Dec 2026',
    ]) {
      expect(RegExp('[A-Za-z]').hasMatch(tr(t)), false, reason: tr(t));
    }
  });
}
