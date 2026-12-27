import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/core/notification_service.dart';
import 'package:testing_project/core/prayer_service.dart';
import 'package:testing_project/features/tools/hijri_screen.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'support/harness.dart';

void main() {
  tzdata.initializeTimeZones();
  final karachi = tz.getLocation('Asia/Karachi');
  tz.TZDateTime at(int y, int m, int d, [int h = 0, int min = 0]) =>
      tz.TZDateTime(karachi, y, m, d, h, min);
  tearDown(() => L10n.lang = AppLang.en);

  EventAlert named(List<EventAlert> all, String start) =>
      all.firstWhere((a) => a.title.startsWith(start));

  test('days fire at 7 AM on the dates the calendar shows', () async {
    final s = await makeSettings();
    final all = eventAlertsFor(s, at(2026, 12, 27, 9));
    final ramadan = named(all, 'First of Ramadan');
    expect(ramadan.at, at(2027, 2, 8, 7));
    expect(ramadan.title, 'First of Ramadan is today');
    expect(
      ramadan.body,
      '1 Ramadan 1448 AH. Confirm with your local moon sighting.',
    );
    expect(named(all, 'Eid ul-Fitr').at, at(2027, 3, 9, 7));
    expect(named(all, 'Eid ul-Adha').at, at(2027, 5, 16, 7));
    for (final e in islamicEvents) {
      expect(all.any((a) => a.title.startsWith(e.name)), true, reason: e.name);
    }
  });

  test('Laylat al-Qadr fires at Maghrib on the evening before', () async {
    final s = await makeSettings();
    final a = named(
      eventAlertsFor(s, at(2026, 12, 27, 9)),
      'Laylat al-Qadr',
    );
    final maghrib = computePrayerDay(s, DateTime(2027, 3, 5)).byKey('maghrib');
    expect(a.at.isAtSameMomentAs(maghrib.instant), true);
    expect((a.at.day, a.at.hour), (5, 18));
    expect(a.title, endsWith('is tonight'));
  });

  test('the Hijri adjustment moves the alert and reschedules', () async {
    final s = await makeSettings();
    var synced = 0;
    s.onScheduleChanged = () => synced++;
    s.setHijriOffset(-1);
    expect(synced, 1);
    s.setEventAlerts(true);
    expect(synced, 2);
    final all = eventAlertsFor(s, at(2026, 12, 27, 9));
    expect(named(all, 'Eid ul-Fitr').at, at(2027, 3, 10, 7));
    expect(named(all, 'Eid ul-Fitr').body, startsWith('1 Shawwal 1448'));
  });

  test('an alert is kept until its time and never scheduled in the past', () async {
    final s = await makeSettings();
    expect(eventAlertsFor(s, at(2027, 3, 9, 6, 59)).first.at, at(2027, 3, 9, 7));
    for (final now in [at(2027, 3, 9, 7), at(2027, 3, 5, 23)]) {
      for (final a in eventAlertsFor(s, now)) {
        expect(a.at.isAfter(now), true);
      }
    }
  });

  test('texts are translated to Urdu', () async {
    final s = await makeSettings({'lang': 'ur'});
    for (final a in eventAlertsFor(s, at(2026, 12, 27, 9))) {
      expect(RegExp('[A-Za-z]').hasMatch(a.title + a.body), false,
          reason: '${a.title} / ${a.body}');
    }
  });

  testWidgets('switch stays off and explains when permission is refused', (
    tester,
  ) async {
    // Tests run on a desktop, where the service always answers "not allowed".
    setScreen(tester, const Size(360, 1200));
    final s = await makeSettings();
    await tester.pumpWidget(
      app(const HijriScreen(), settings: s, repo: loadRepo()),
    );
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(s.eventAlerts, false);
    expect(
      find.text('Notifications are blocked. Allow them in system settings.'),
      findsOneWidget,
    );
  });
}
