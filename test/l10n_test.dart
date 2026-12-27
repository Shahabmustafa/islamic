import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testing_project/core/l10n.dart';
import 'package:testing_project/core/prayer_service.dart';
import 'package:testing_project/core/settings.dart';
import 'package:testing_project/data/countries.dart';
import 'package:testing_project/data/duas.dart';
import 'package:testing_project/data/names.dart';
import 'package:testing_project/features/tools/tasbih_bead_styles.dart';

void main() {
  tearDown(() => L10n.lang = AppLang.en);

  group('translation', () {
    test('English is returned unchanged', () {
      L10n.lang = AppLang.en;
      expect(tr('Home'), 'Home');
      expect(tr('Ayah 3 of 7'), 'Ayah 3 of 7');
    });

    test('exact, pattern and date strings are translated in Urdu', () {
      L10n.lang = AppLang.ur;
      expect(tr('Settings'), 'ترتیبات');
      expect(tr('Ayah 3 of 7'), 'آیت 3 از 7');
      expect(tr('in 01:02:03'), '01:02:03 میں');
      expect(tr('until Fajr'), 'فجر تک');
      expect(tr('Monday, 27 December 2026'), 'پیر, 27 دسمبر 2026');
      expect(tr('18 Rajab 1448'), '18 رجب 1448');
      expect(tr('Something unknown'), 'Something unknown');
    });

    test('long English sentences with words like "May" are not touched by date tokens', () {
      L10n.lang = AppLang.ur;
      const dua = 'May Allah accept it.';
      expect(tr(dua), dua);
    });

    test('every name meaning, dua category, country and event has an Urdu text', () {
      L10n.lang = AppLang.ur;
      for (final n in divineNames) {
        expect(tr(n.meaning) != n.meaning, true, reason: n.meaning);
      }
      for (final c in duaCategories) {
        expect(tr(c) != c, true, reason: c);
      }
      for (final c in countries) {
        expect(tr(c.name) != c.name, true, reason: c.name);
      }
      for (final e in islamicEvents) {
        expect(tr(e.name) != e.name, true, reason: e.name);
      }
      for (final m in hijriMonthsEn) {
        expect(tr('1 $m 1448') != '1 $m 1448', true, reason: m);
      }
      for (final s in beadStyles) {
        expect(tr(s.name) != s.name, true, reason: s.name);
        expect(tr(s.material.label) != s.material.label, true, reason: s.material.label);
      }
    });
  });

  group('countries', () {
    test('codes are unique and coordinates are sane', () {
      expect(countries.map((c) => c.code).toSet().length, countries.length);
      for (final c in countries) {
        expect(c.lat.abs() <= 90 && c.lon.abs() <= 180, true, reason: c.name);
      }
    });
  });

  group('settings', () {
    test('onboarding stores language, country and matching Quran translation', () async {
      SharedPreferences.setMockInitialValues({});
      final p = await SharedPreferences.getInstance();
      final s = AppSettings(p);
      expect(s.onboarded, false);
      s.setLang(AppLang.ur);
      s.setCountry(countryByCode('SA')!);
      s.completeOnboarding();
      final again = AppSettings(p);
      expect(again.onboarded, true);
      expect(again.lang, AppLang.ur);
      expect(again.countryCode, 'SA');
      expect(again.hanafi, false);
      expect(again.location.name, 'Riyadh, Saudi Arabia');
      expect([again.showUrdu, again.showEnglish], [true, false]);
    });

    test('keeping the default English still turns the Urdu translation off', () async {
      SharedPreferences.setMockInitialValues({});
      final s = AppSettings(await SharedPreferences.getInstance());
      s.completeOnboarding();
      expect([s.showUrdu, s.showEnglish], [false, true]);
    });

    test('prayer tracker counts today and the streak', () async {
      SharedPreferences.setMockInitialValues({});
      final s = AppSettings(await SharedPreferences.getInstance());
      final now = DateTime(2026, 12, 27, 14);
      const all = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
      for (final d in [DateTime(2026, 12, 25), DateTime(2026, 12, 26)]) {
        for (final k in all) {
          s.togglePrayed(d, k);
        }
      }
      expect(s.prayerStreak(now), 2); // today not complete yet
      s.togglePrayed(now, 'fajr');
      expect(s.prayedCount(now), 1);
      for (final k in all.skip(1)) {
        s.togglePrayed(now, k);
      }
      expect(s.prayerStreak(now), 3);
      s.togglePrayed(now, 'asr'); // un-tick
      expect(s.prayerStreak(now), 2);
    });
  });
}
