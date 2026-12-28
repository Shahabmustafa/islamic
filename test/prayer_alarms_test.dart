import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/core/notification_service.dart';
import 'package:testing_project/core/prayer_alarms.dart';
import 'package:testing_project/core/prayer_service.dart';
import 'package:testing_project/features/home/home_screen.dart';
import 'package:testing_project/features/more/alert_check_screen.dart';

import 'support/harness.dart';

void main() {
  final status = NotificationService.instance.status;
  tearDown(() {
    status.value = null;
    L10n.lang = AppLang.en;
  });

  group('saved alerts', () {
    test('cover a whole year without opening the app', () async {
      final s = await makeSettings();
      final now = DateTime.now();
      final alerts = prayerAlertsFor(s, now, PrayerAlarms.daysSaved);

      expect(alerts.length, greaterThanOrEqualTo(5 * 364));
      expect(alerts.first.at.isAfter(now), true);
      for (var i = 1; i < alerts.length; i++) {
        final gap = alerts[i].at.difference(alerts[i - 1].at);
        expect(gap > Duration.zero, true, reason: '$i is out of order');
        expect(gap < const Duration(hours: 12), true, reason: 'gap before $i');
      }
      expect(alerts.last.at.difference(now).inDays, greaterThan(360));
    });

    test('use the times the app shows, for the chosen prayers only', () async {
      final s = await makeSettings({
        'alertPrayers': ['fajr', 'maghrib'],
      });
      final now = DateTime.now();
      final alerts = prayerAlertsFor(s, now, 3);
      expect(alerts.map((a) => a.prayer.key).toSet(), {'fajr', 'maghrib'});
      final tomorrow = computePrayerDay(
        s,
        DateTime(now.year, now.month, now.day + 1),
      );
      expect(
        alerts.map((a) => a.at),
        containsAll([
          tomorrow.byKey('fajr').instant,
          tomorrow.byKey('maghrib').instant,
        ]),
      );
    });

    test('keep today of a city whose date is behind the phone', () async {
      final s = await makeSettings({
        'locName': 'Honolulu',
        'locLat': 21.3,
        'locLon': -157.86,
        'locOffset': -10.0,
      });
      // 01:00 UTC on the 28th is 15:00 on the 27th in Honolulu.
      final now = DateTime.utc(2026, 12, 28, 1);
      final first = prayerAlertsFor(s, now, 2).first;
      expect(first.at.difference(now) < const Duration(hours: 4), true);
    });

    test('are written one per line, whatever the city is called', () async {
      final s = await makeSettings({
        'locName': 'A|B\nC',
        'locLat': 34.0,
        'locLon': 71.5,
      });
      final alerts = prayerAlertsFor(s, DateTime.now(), 2);
      final lines = PrayerAlarms.encode(alerts).split('\n');
      expect(lines.length, alerts.length);
      for (final l in lines) {
        expect(l.split('|').length, 3);
        final [at, voice] = l.split('|').first.split(',');
        expect(int.tryParse(at), isNotNull);
        expect(voice, 'allahu_akbar');
      }
      expect(PrayerAlarms.encode(const []), '');
    });
  });

  test('saving without the app screen does not stop the sync', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // No handler here, as when Bluetooth starts the app in the background. An
    // error would leave the Quran and Islamic day alerts cancelled.
    await PrayerAlarms.save(const []);
  });

  test('status reads what Android reports', () {
    final s = AlertStatus.fromMap(const {
      'notifications': true,
      'channel': true,
      'volume': false,
      'exact': false,
      'battery': false,
      'manufacturer': 'samsung',
      'nextAt': 1,
    });
    expect([s.blocked, s.needsAttention, s.queued], [false, true, true]);
    // Battery saving and a muted phone alone do not put a notice on Home.
    expect(
      const AlertStatus(battery: false, volume: false).needsAttention,
      false,
    );
  });

  test('every battery step has an Urdu text', () {
    L10n.lang = AppLang.ur;
    for (final brand in [
      'samsung', 'Xiaomi', 'OPPO', 'realme', 'OnePlus', 'vivo', 'HUAWEI',
      'INFINIX', 'TECNO', 'Google', //
    ]) {
      expect(batterySteps(brand), isNotEmpty);
      for (final step in batterySteps(brand)) {
        expect(tr(step) != step, true, reason: step);
      }
    }
  });

  testWidgets('Home tells the user when exact alarms are refused', (
    tester,
  ) async {
    mockPlugins();
    final repo = loadRepo();
    Future<void> show(bool alerts) async {
      await tester.pumpWidget(
        app(
          Scaffold(body: HomeScreen(key: UniqueKey(), onNavigate: (_) {})),
          settings: await makeSettings({'prayerAlerts': alerts}),
          repo: repo,
        ),
      );
      await tester.pump();
    }

    const late = 'Prayer alerts may come late';
    status.value = const AlertStatus();
    await show(true);
    expect(find.text(late), findsNothing);
    status.value = const AlertStatus(exact: false);
    await tester.pump();
    expect(find.text(late), findsOneWidget);
    await show(false);
    expect(find.text(late), findsNothing);
    status.value = const AlertStatus(notifications: false);
    await show(true);
    expect(find.text('Prayer alerts are blocked'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the check offers a fix only for what is wrong', (tester) async {
    status.value = const AlertStatus(exact: false, manufacturer: 'samsung');
    await tester.pumpWidget(
      app(
        const AlertCheckScreen(),
        settings: await makeSettings({'prayerAlerts': true}),
        repo: loadRepo(),
      ),
    );
    await tester.pump();
    expect(find.text('Test azan'), findsOneWidget);
    expect(find.textContaining('Next alert: '), findsOneWidget);
    expect(find.text('Not allowed, so alerts may come late'), findsOneWidget);
    expect(find.text('Fix'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Never sleeping apps'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
  });
}
