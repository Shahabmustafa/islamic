import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:testing_project/core/format.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/core/prayer_service.dart';
import 'package:testing_project/core/settings.dart';
import 'package:testing_project/core/ui/app_theme.dart';
import 'package:testing_project/core/ui/app_widgets.dart';
import 'package:testing_project/core/ui/quran_text.dart';
import 'package:testing_project/features/home/home_screen.dart';
import 'package:testing_project/features/masjid/masjid_screen.dart';
import 'package:testing_project/features/masjid/masjid_service.dart';
import 'package:testing_project/features/quran/reader_screen.dart';
import 'package:testing_project/features/tools/zakat_screen.dart';

import 'support/harness.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  final repo = loadRepo();
  final ayahs = [
    for (final s in repo.surahs)
      for (final a in s.ayahs) a.arabic,
  ];
  setUpAll(loadFonts);
  tearDown(() => L10n.lang = AppLang.en);

  group('Quran display', () {
    test('open tanween counts match the expected totals', () {
      expect(QuranText.countOpenTanween(ayahs), (
        fathatan: 2901,
        dammatan: 1807,
        kasratan: 1935,
      ));
    });

    test('only open tanween and the space before waqf signs change', () {
      for (final source in ayahs) {
        final back = QuranText.forDisplay(source)
            .replaceAll('\u08F0', '\u064B\u06ED')
            .replaceAll('\u08F1', '\u064C\u06ED')
            .replaceAll('\u08F2', '\u064D\u06E2');
        final expected = source.replaceAll(RegExp(' (?=[\u06D6-\u06DC])'), '');
        expect(back, expected);
      }
    });

    test('real iqlab marks are left alone', () {
      for (final pair in ['\u064B\u06E2', '\u064C\u06E2', '\u064D\u06ED']) {
        int count(Iterable<String> t) =>
            t.fold(0, (n, s) => n + pair.allMatches(s).length);
        expect(count(ayahs), greaterThan(0));
        expect(count(ayahs.map(QuranText.forDisplay)), count(ayahs));
      }
    });
  });

  test('UI text is drawn in bundled Roboto, not in the Amiri fallback', () {
    double width(TextStyle style) => (TextPainter(
      text: TextSpan(text: 'Settings and prayer times', style: style),
      textDirection: TextDirection.ltr,
    )..layout()).width;

    final body = AppTheme.light.textTheme.bodyLarge!;
    const size = 16.0;
    expect(body.fontFamily, AppTheme.uiFont);
    expect(
      width(body),
      isNot(
        width(
          const TextStyle(
            fontFamily: AppTheme.displayFont,
            fontSize: size,
            letterSpacing: 0,
          ),
        ),
      ),
    );
    // Without the bundled file both styles end in the same default font.
    expect(
      width(const TextStyle(fontFamily: AppTheme.uiFont, fontSize: size)),
      isNot(width(const TextStyle(fontFamily: 'not bundled', fontSize: size))),
    );
  });

  testWidgets('reader player is a bar, not the whole screen', (tester) async {
    setScreen(tester, const Size(360, 780));
    await tester.pumpWidget(
      app(
        ReaderScreen(surah: repo.surah(2)),
        settings: await makeSettings(),
        repo: repo,
        audio: FakeAudio(repo.surah(2)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.getSize(find.byType(MiniPlayer)).height, lessThan(100));
    await tester.pumpWidget(const SizedBox());
  });

  test('no current prayer between sunrise and Dhuhr', () async {
    final day = computePrayerDay(await makeSettings(), DateTime(2026, 3, 10));
    final sunrise = day.byKey('sunrise').instant;
    final dhuhr = day.byKey('dhuhr').instant;
    expect(
      day.current(sunrise.subtract(const Duration(minutes: 1)))?.key,
      'fajr',
    );
    expect(day.current(sunrise.add(const Duration(minutes: 1))), isNull);
    expect(day.current(dhuhr)?.key, 'dhuhr');
  });

  test('dates and waiting time are unambiguous', () {
    expect(fmtDate(DateTime(2027, 2, 8)), '8 Feb 2027');
    expect(fmtNight(DateTime(2027, 3, 6)), 'Night of 5 to 6 Mar 2027');
    expect(fmtNight(DateTime(2027, 3)), 'Night of 28 Feb to 1 Mar 2027');
    expect(
      fmtUntil(const Duration(hours: 1, minutes: 58)),
      'in 1 hour 58 minutes',
    );
    expect(fmtUntil(const Duration(seconds: 20)), 'in less than a minute');
  });

  test('an old "My location (34.1, 71.7)" name is cleaned up', () async {
    final s = await makeSettings({
      'locName': 'My location (34.17, 71.87)',
      'locLat': 34.17,
      'locLon': 71.87,
    });
    expect(s.location.name, AppLocation.unnamed);
    s.namePlace(s.location, city: 'Charsadda', country: 'PK');
    expect(s.location.name, startsWith('Charsadda'));
  });

  testWidgets('the Home bell follows the alert switch', (tester) async {
    setScreen(tester, const Size(360, 780));
    final s = await makeSettings({'prayerAlerts': true});
    await tester.pumpWidget(
      app(
        Scaffold(body: HomeScreen(onNavigate: (_) {})),
        settings: s,
        repo: repo,
      ),
    );
    expect(find.byIcon(Icons.notifications_active_outlined), findsOneWidget);
    s.setPrayerAlerts(false);
    await tester.pump();
    expect(find.byIcon(Icons.notifications_off_outlined), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  group('Masjid finder', () {
    final body = File(
      'test/fixtures/overpass_karachi.json',
    ).readAsStringSync();

    testWidgets('a new radius loads new results', (tester) async {
      mockPlugins();
      setScreen(tester, const Size(360, 780));
      final server = FakeOverpass(body);
      await tester.pumpWidget(
        app(
          Scaffold(
            body: MasjidScreen(service: MasjidService(client: server.client)),
          ),
          settings: await makeSettings(),
          repo: repo,
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(server.requests.single, contains('around:2000'));
      await tester.tap(find.byKey(const ValueKey('distance-5')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(server.requests.last, contains('around:5000'));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a slow answer does not replace a newer one', (tester) async {
      mockPlugins();
      setScreen(tester, const Size(360, 780));
      final slow = Completer<http.Response>();
      final client = MockClient((r) {
        if (r.bodyFields['data']!.contains('around:2000')) return slow.future;
        return Future.value(http.Response('{"elements":[]}', 200));
      });
      await tester.pumpWidget(
        app(
          Scaffold(body: MasjidScreen(service: MasjidService(client: client))),
          settings: await makeSettings(),
          repo: repo,
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byKey(const ValueKey('distance-1')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('No masjid found within 1 km'), findsOneWidget);
      slow.complete(
        http.Response(
          body,
          200,
          headers: {'content-type': 'text/plain; charset=utf-8'},
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('No masjid found within 1 km'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('zakat rejects a value that is not a number', (tester) async {
    setScreen(tester, const Size(360, 780));
    await tester.pumpWidget(
      app(const ZakatScreen(), settings: await makeSettings(), repo: repo),
    );
    await tester.enterText(find.byType(TextField).first, '1.2.3');
    await tester.pump();
    expect(
      find.text('Enter a number, for example 1500.50'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField).first, '1,500.50');
    await tester.pump();
    expect(find.text('Enter a number, for example 1500.50'), findsNothing);
  });

  test('text is at least 4.5:1 and control borders 3:1', () {
    for (final t in [AppTheme.light, AppTheme.dark]) {
      final c = t.extension<AppColors>()!;
      final s = t.colorScheme;
      for (final bg in [t.scaffoldBackgroundColor, s.surface, c.selectedRow]) {
        for (final fg in [s.onSurface, s.primary, c.muted, c.gold]) {
          expect(_contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: '$fg $bg');
        }
      }
      for (final bg in [t.scaffoldBackgroundColor, s.surface]) {
        expect(_contrast(c.controlBorder, bg), greaterThanOrEqualTo(3));
        expect(_contrast(s.error, bg), greaterThanOrEqualTo(4.5));
      }
      for (final fg in [Colors.white, c.onBrandCardMuted, c.goldOnBrandCard]) {
        expect(_contrast(fg, c.brandCard), greaterThanOrEqualTo(4.5));
      }
      expect(_contrast(s.onPrimary, s.primary), greaterThanOrEqualTo(4.5));
    }
  });
}
