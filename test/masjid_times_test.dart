import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testing_project/core/format.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/core/location_service.dart';
import 'package:testing_project/core/prayer_service.dart';
import 'package:testing_project/core/settings.dart';
import 'package:testing_project/core/ui/app_widgets.dart';
import 'package:testing_project/core/widget_service.dart';
import 'package:testing_project/data/cities.dart';
import 'package:testing_project/data/countries.dart';
import 'package:testing_project/features/onboarding/onboarding_screen.dart';
import 'package:testing_project/features/prayer/masjid_times_screen.dart';
import 'package:testing_project/features/prayer/prayer_screen.dart';

import 'support/harness.dart';

AppLocation cityNamed(String name) =>
    searchCities(name.split(',').first).firstWhere((c) => c.name == name);

void main() {
  tearDown(() => L10n.lang = AppLang.en);

  final day = DateTime(2026, 12, 28); // a Monday
  final friday = DateTime(2027, 1, 1);

  Future<AppSettings> peshawar() async {
    final s = await makeSettings();
    s.setCountry(countryByCode('PK')!, city: cityNamed('Peshawar, Pakistan'));
    return s;
  }

  group('cities', () {
    test('every country has cities with sane positions and time zones', () {
      for (final c in countries) {
        final list = citiesOf(c.code);
        expect(list, isNotEmpty, reason: c.name);
        final names = {for (final x in list) x.location.name};
        expect(names.length, list.length, reason: 'duplicates in ${c.name}');
        for (final x in list) {
          expect(x.location.lat.abs() <= 90, true, reason: x.location.name);
          expect(x.location.lon.abs() <= 180, true, reason: x.location.name);
        }
        // Countries we give a fixed offset must not disagree with their cities.
        if (c.utcOffsetHours != null && c.code != 'ID') {
          expect(
            {for (final x in list) x.location.utcOffsetHours},
            {c.utcOffsetHours},
            reason: c.name,
          );
        }
      }
    });

    test('search finds English and Urdu names, home country first', () {
      expect(searchCities('pesh').first.name, 'Peshawar, Pakistan');
      expect(searchCities('پشاور').first.name, 'Peshawar, Pakistan');
      expect(searchCities('swat').first.name, 'Mingora, Pakistan');
      expect(
        searchCities('hyderabad', homeCountry: 'PK').first.name,
        'Hyderabad, Pakistan',
      );
      expect(
        searchCities('hyderabad', homeCountry: 'IN').first.name,
        'Hyderabad, India',
      );
      expect(searchCities('makkah').first.name, 'Makkah, Saudi Arabia');
      expect(searchCities('zzzz'), isEmpty);
    });

    test('Peshawar does not get Islamabad times', () async {
      final s = await peshawar();
      expect(s.method, CalculationMethod.karachi);
      expect(s.hanafi, true);
      final here = computePrayerDay(s, day).byKey('maghrib').wall;
      s.setCountry(countryByCode('PK')!);
      final capital = computePrayerDay(s, day).byKey('maghrib').wall;
      expect(here.difference(capital).inMinutes, inInclusiveRange(4, 8));
    });
  });

  group('moving a prayer', () {
    test('moves wall and instant, for one prayer, and is remembered', () async {
      final s = await peshawar();
      var rescheduled = 0;
      s.onScheduleChanged = () => rescheduled++;
      final before = computePrayerDay(s, day);
      s.setPrayerShift('isha', 7);
      final after = computePrayerDay(s, day);
      final a = after.byKey('isha'), b = before.byKey('isha');
      expect(a.wall.difference(b.wall).inMinutes, 7);
      expect(a.instant.difference(b.instant).inMinutes, 7);
      expect(a.calculated, b.wall);
      expect(after.byKey('asr').wall, before.byKey('asr').wall);
      expect(rescheduled, 1);
      final again = AppSettings(await SharedPreferences.getInstance());
      expect(again.prayerShift, {'isha': 7});
      s.setPrayerShift('isha', 99);
      expect(s.prayerShift['isha'], AppSettings.maxPrayerShift);
      s.resetPrayerShifts();
      expect(AppSettings(await SharedPreferences.getInstance()).prayerShift, {});
    });

    test('the home screen widget gets the moved time', () async {
      final s = await peshawar();
      s.setPrayerShift('dhuhr', 5);
      final e = computePrayerDay(s, day).byKey('dhuhr');
      final line = WidgetService.encode(s, day).split('\n')[1];
      expect(line, endsWith('|${e.instant.millisecondsSinceEpoch}'));
      expect(line, contains(fmtTime(e.wall).replaceAll('\u200E', '')));
    });

    test('order survives the largest moves, all year', () async {
      final s = await peshawar();
      s.setMethod(CalculationMethod.north_america);
      for (final (i, k) in fardKeys.indexed) {
        s.setPrayerShift(k, i.isEven ? 30 : -30);
      }
      for (var d = 0; d < 365; d += 5) {
        final t = computePrayerDay(s, DateTime(2027, 1, 1 + d)).entries;
        for (var i = 1; i < t.length; i++) {
          expect(t[i].instant.isAfter(t[i - 1].instant), true);
        }
      }
    });
  });

  group('limits', () {
    test('each prayer ends when the next begins', () async {
      final s = await peshawar();
      final p = computePrayerDay(s, day);
      final l = computePrayerLimits(s, day);
      final next = computePrayerDay(s, DateTime(2026, 12, 29));
      expect(l.ends['fajr'], p.byKey('sunrise').wall);
      expect(l.ends['dhuhr'], p.byKey('asr').wall);
      expect(l.ends['asr'], p.byKey('maghrib').wall);
      expect(l.ends['maghrib'], p.byKey('isha').wall);
      expect(l.ends['isha'], next.byKey('fajr').wall);
      expect(l.sehriEnds, p.byKey('fajr').wall);
      expect(l.iftar, p.byKey('maghrib').wall);
      expect(l.midnight.isAfter(p.byKey('isha').wall), true);
    });

    test('moving prayers never makes sehri later or iftar earlier', () async {
      final s = await peshawar();
      final sun = computePrayerLimits(s, day);
      for (final m in [30, -10]) {
        for (final k in fardKeys) {
          s.setPrayerShift(k, m);
        }
        final l = computePrayerLimits(s, day);
        expect(l.sehriEnds.isAfter(sun.sehriEnds), false);
        expect(l.iftar.isBefore(sun.iftar), false);
        for (final k in fardKeys) {
          expect(l.ends[k]!.isAfter(sun.ends[k]!), false, reason: '$k $m');
        }
      }
    });

    test('safety minutes of a method do not extend a prayer or fast', () async {
      for (final m in methodLabels.keys) {
        final s = await peshawar();
        final sunset = computePrayerDay(s, day).byKey('maghrib').wall;
        s.setMethod(m);
        final l = computePrayerLimits(s, day);
        expect(l.ends['asr']!.isAfter(sunset), false, reason: m.name);
        expect(l.iftar.isBefore(sunset), false, reason: m.name);
      }
      // Umm al-Qura shows Isha 90 minutes after Maghrib; twilight is shorter.
      final s = await peshawar();
      s.setCountry(
        countryByCode('SA')!,
        city: cityNamed('Makkah, Saudi Arabia'),
      );
      final isha = computePrayerDay(s, day).byKey('isha').wall;
      expect(computePrayerLimits(s, day).ends['maghrib']!.isBefore(isha), true);
    });
  });

  group('jamaat', () {
    test('Friday shows Jumu’ah instead of Dhuhr', () async {
      final s = await peshawar();
      s.setJamaat('dhuhr', 13 * 60 + 30);
      expect(jamaatFor(s, friday, 'dhuhr'), isNull);
      s.setJamaat(jumuahKey, 13 * 60 + 45);
      expect(fmtTime(jamaatFor(s, friday, 'dhuhr')!.wall), '\u200E1:45 PM');
      final monday = jamaatFor(s, day, 'dhuhr')!;
      expect(fmtTime(monday.wall), '\u200E1:30 PM');
      expect([monday.isJumuah, monday.fits], [false, true]);
      final again = AppSettings(await SharedPreferences.getInstance());
      expect(again.jamaat, {'dhuhr': 810, jumuahKey: 825});
    });

    test('Maghrib follows the azan, others are flagged when out of date', () async {
      final s = await peshawar();
      s.setJamaat('maghrib', 5);
      for (final d in [day, DateTime(2027, 6, 21)]) {
        final azan = computePrayerDay(s, d).byKey('maghrib').wall;
        final j = jamaatFor(s, d, 'maghrib')!;
        expect(j.wall.difference(azan).inMinutes, 5);
        expect(j.fits, true);
      }
      // A December Fajr jamaat is after sunrise in June.
      s.setJamaat('fajr', 6 * 60 + 15);
      expect(jamaatFor(s, day, 'fajr')!.fits, true);
      expect(jamaatFor(s, DateTime(2027, 6, 21), 'fajr')!.fits, false);
    });
  });

  group('screens', () {
    setUpAll(loadFonts);
    final repo = loadRepo();

    Future<AppSettings> openCityStep(
      WidgetTester tester, {
      LocationResult gps = const LocationResult.fail('Denied'),
    }) async {
      setScreen(tester, const Size(360, 780));
      final s = await makeSettings();
      await tester.pumpWidget(
        app(
          OnboardingScreen(locate: () async => gps),
          settings: s,
          repo: repo,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pakistan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Choose your city'), findsOneWidget);
      return s;
    }

    testWidgets('first launch asks for the city and keeps it', (tester) async {
      final s = await openCityStep(tester);
      final start = find.widgetWithText(FilledButton, 'Get started');
      expect(tester.widget<FilledButton>(start).onPressed, isNull);
      await tester.enterText(find.byType(TextField), 'mard');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mardan, Pakistan'));
      await tester.pumpAndSettle();
      await tester.tap(start);
      await tester.pumpAndSettle();
      expect([s.onboarded, s.countryCode], [true, 'PK']);
      expect(s.location.name, 'Mardan, Pakistan');
    });

    testWidgets('a refused GPS explains itself and does not finish', (
      tester,
    ) async {
      final s = await openCityStep(tester);
      await tester.tap(find.text('Use my current location'));
      await tester.pumpAndSettle();
      expect(find.text('Denied'), findsOneWidget);
      expect(s.onboarded, false);
      await tester.tap(find.text('Use Islamabad for now'));
      await tester.pumpAndSettle();
      expect(s.location.name, 'Islamabad, Pakistan');
      expect(s.onboarded, true);
    });

    testWidgets('GPS at first launch sets the found place', (tester) async {
      final s = await openCityStep(
        tester,
        gps: const LocationResult.ok(
          AppLocation(name: AppLocation.unnamed, lat: 34.2, lon: 72.05),
        ),
      );
      await tester.tap(find.text('Use my current location'));
      await tester.pumpAndSettle();
      expect([s.onboarded, s.location.lat, s.method.name], [
        true,
        34.2,
        'karachi',
      ]);
    });

    testWidgets('plus moves the time and reset brings it back', (tester) async {
      setScreen(tester, const Size(360, 1600));
      final s = await makeSettings();
      await tester.pumpWidget(
        app(const MasjidTimesScreen(), settings: s, repo: repo),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Increase').at(4));
      await tester.pumpAndSettle();
      expect(s.prayerShift, {'isha': 1});
      expect(find.textContaining('Calculated'), findsOneWidget);
      await tester.tap(find.text('Back to calculated times'));
      await tester.pumpAndSettle();
      expect(s.prayerShift, isEmpty);
      // Maghrib jamaat: not set, right after the azan, 1 minute, and back.
      await tester.tap(find.byTooltip('Increase').at(5));
      await tester.pumpAndSettle();
      expect(find.text('Right after the azan'), findsOneWidget);
      await tester.tap(find.byTooltip('Decrease').at(5));
      await tester.pumpAndSettle();
      expect(s.jamaat, isEmpty);
    });

    testWidgets('the prayer list shows ends and jamaat, sunrise shows neither', (
      tester,
    ) async {
      setScreen(tester, const Size(360, 1600));
      final s = await makeSettings({'jamaat_isha': 20 * 60});
      await tester.pumpWidget(
        app(const Scaffold(body: PrayerScreen()), settings: s, repo: repo),
      );
      await tester.pump();
      expect(find.textContaining(RegExp('^Ends ')), findsNWidgets(5));
      expect(find.textContaining('Jamaat \u200E8:00 PM'), findsOneWidget);
      expect(find.byType(PrayerTimesList), findsOneWidget);
      expect(find.text('Sehri ends'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
