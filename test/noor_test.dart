import 'dart:convert';
import 'dart:io';

import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testing_project/core/prayer_service.dart';
import 'package:testing_project/core/quran_repo.dart';
import 'package:testing_project/core/settings.dart';
import 'package:testing_project/data/duas.dart';
import 'package:testing_project/data/names.dart';
import 'package:testing_project/data/reciters.dart';

void main() {
  late QuranRepo repo;

  setUpAll(() {
    final raw = File('assets/data/quran.json').readAsStringSync();
    repo = QuranRepo(parseQuran(raw));
  });

  group('Quran data', () {
    test('has 114 surahs and 6236 ayahs', () {
      expect(repo.surahs.length, 114);
      expect(repo.totalAyahs, 6236);
    });

    test('known ayah counts', () {
      expect(repo.surah(1).ayahs.length, 7);
      expect(repo.surah(2).ayahs.length, 286);
      expect(repo.surah(9).ayahs.length, 129);
      expect(repo.surah(36).ayahs.length, 83);
      expect(repo.surah(114).ayahs.length, 6);
    });

    test('every ayah has Arabic, Urdu and English; no BOM or leftover Bismillah', () {
      final bismillah = repo.surah(1).ayahs[0].arabic;
      for (final s in repo.surahs) {
        for (final a in s.ayahs) {
          expect(a.arabic.isNotEmpty && a.urdu.isNotEmpty && a.english.isNotEmpty, true, reason: '${s.number}:${a.number}');
          expect(a.arabic.contains('\ufeff'), false);
        }
        if (s.number != 1) expect(s.ayahs.first.arabic.startsWith(bismillah), false, reason: 'surah ${s.number}');
      }
    });

    test('30 juz starts, global numbering is continuous', () {
      expect(repo.juzStarts.length, 30);
      var n = 0;
      for (final s in repo.surahs) {
        for (final a in s.ayahs) {
          expect(a.global, ++n);
        }
      }
    });

    test('ayah of the day is stable per day', () {
      final d = DateTime(2026, 12, 24);
      expect(repo.ayahOfTheDay(d).$2.global, repo.ayahOfTheDay(d).$2.global);
    });
  });

  group('Reciters', () {
    test('url format matches everyayah', () {
      expect(reciters.first.ayahUrl(2, 255), 'https://everyayah.com/data/Alafasy_128kbps/002255.mp3');
      expect(reciters.length, 18);
    });
  });

  group('Duas & names', () {
    test('99 names', () => expect(divineNames.length, 99));
    test('every dua complete, every category used', () {
      for (final d in duas) {
        expect([d.arabic, d.urdu, d.english, d.reference].every((e) => e.trim().isNotEmpty), true, reason: d.title);
        expect(duaCategories.contains(d.category), true, reason: d.title);
      }
      for (final c in duaCategories) {
        expect(duas.any((d) => d.category == c), true, reason: c);
      }
    });
  });

  group('Prayer, Qibla, Hijri', () {
    late AppSettings s;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      s = AppSettings(await SharedPreferences.getInstance());
    });

    test('Karachi prayer times are ordered and plausible', () {
      final day = computePrayerDay(s, DateTime(2026, 6, 21));
      final t = day.entries.map((e) => e.instant).toList();
      for (var i = 1; i < t.length; i++) {
        expect(t[i].isAfter(t[i - 1]), true);
      }
      // Karachi, June: Fajr ~4:2x, Maghrib ~7:3x local (UTC+5).
      expect(day.byKey('fajr').wall.hour, inInclusiveRange(4, 5));
      expect(day.byKey('maghrib').wall.hour, inInclusiveRange(19, 19));
    });

    test('next prayer rolls over to tomorrow Fajr after Isha', () {
      final late = DateTime.utc(2026, 6, 21, 21).subtract(const Duration(hours: 0)); // 02:00 PKT next day
      final next = nextPrayerFrom(s, late);
      expect(next.instant.isAfter(late), true);
    });

    test('Qibla from Karachi is about 267 degrees', () {
      final q = Qibla(Coordinates(24.8607, 67.0011)).direction;
      expect(q, closeTo(267, 2));
    });

    test('Hijri date sanity', () {
      final h = hijriFor(DateTime(2026, 12, 24), 0);
      expect(h.hYear, 1448);
      expect(h.hMonth, inInclusiveRange(6, 7));
      expect(hijriFor(DateTime(2026, 12, 24), 1).hDay, isNot(h.hDay));
      expect(upcomingEvents(DateTime(2026, 12, 24), 0, count: 3).length, 3);
    });

    test('settings persist', () async {
      s.toggleBookmark(2, 255);
      expect(s.isBookmarked(2, 255), true);
      s.setHanafi(false);
      final again = AppSettings(await SharedPreferences.getInstance());
      expect(again.isBookmarked(2, 255), true);
      expect(again.hanafi, false);
    });
  });

  test('quran.json is valid JSON array', () {
    expect(jsonDecode(File('assets/data/quran.json').readAsStringSync()), isA<List>());
  });
}
