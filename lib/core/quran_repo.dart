import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class Ayah {
  const Ayah({
    required this.global,
    required this.number,
    required this.juz,
    required this.arabic,
    required this.urdu,
    required this.english,
  });

  final int global; // 1..6236
  final int number; // number within surah
  final int juz;
  final String arabic;
  final String urdu;
  final String english;
}

class Surah {
  const Surah({
    required this.number,
    required this.arabicName,
    required this.englishName,
    required this.meaning,
    required this.meccan,
    required this.ayahs,
  });

  final int number;
  final String arabicName;
  final String englishName;
  final String meaning;
  final bool meccan;
  final List<Ayah> ayahs;

  /// The name without the leading word "Surah", for lists.
  String get shortArabicName => arabicName.replaceFirst(RegExp(r'^\S+ '), '');

  /// Every surah except Al-Fatihah (where it is ayah 1) and At-Tawbah starts with Bismillah.
  bool get hasBismillah => number != 1 && number != 9;
}

class JuzStart {
  const JuzStart(this.juz, this.surah, this.ayah);
  final int juz;
  final Surah surah;
  final int ayah;
}

class QuranRepo {
  QuranRepo(this.surahs) {
    final seen = <int>{};
    for (final s in surahs) {
      for (final a in s.ayahs) {
        if (seen.add(a.juz)) juzStarts.add(JuzStart(a.juz, s, a.number));
      }
    }
  }

  final List<Surah> surahs;
  final List<JuzStart> juzStarts = [];

  static Future<QuranRepo> load() async {
    final raw = await rootBundle.loadString('assets/data/quran.json');
    return QuranRepo(await compute(parseQuran, raw));
  }

  Surah surah(int n) => surahs[n - 1];

  Surah surahOf(Ayah a) =>
      surahs.lastWhere((s) => s.ayahs.first.global <= a.global);

  /// The Bismillah exactly as the source text has it (Al-Fatihah, ayah 1).
  String get bismillah => surahs.first.ayahs.first.arabic;

  int get totalAyahs => surahs.fold(0, (a, s) => a + s.ayahs.length);

  /// A short ayah chosen deterministically for the given day.
  (Surah, Ayah) ayahOfTheDay(DateTime day) {
    final all = <(Surah, Ayah)>[
      for (final s in surahs)
        for (final a in s.ayahs)
          if (a.arabic.length < 160 && a.urdu.length < 220) (s, a),
    ];
    final dayIndex =
        DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
        86400000;
    return all[(dayIndex * 2654435761) % all.length];
  }

  List<Surah> search(String q) {
    final t = q.trim().toLowerCase();
    if (t.isEmpty) return surahs;
    final n = int.tryParse(t);
    return surahs.where((s) {
      return s.number == n ||
          s.englishName.toLowerCase().contains(t) ||
          s.meaning.toLowerCase().contains(t) ||
          s.arabicName.contains(t);
    }).toList();
  }
}

List<Surah> parseQuran(String raw) {
  final list = jsonDecode(raw) as List;
  final bismillah = list.first['ay'][0]['a'] as String;
  return [
    for (final s in list)
      Surah(
        number: s['n'] as int,
        arabicName: s['ar'] as String,
        englishName: s['en'] as String,
        meaning: s['tr'] as String,
        meccan: s['t'] == 'Meccan',
        ayahs: [
          for (var i = 0; i < (s['ay'] as List).length; i++)
            Ayah(
              global: s['ay'][i]['g'] as int,
              number: i + 1,
              juz: s['ay'][i]['p'] as int,
              arabic: i == 0 && s['n'] != 1
                  ? _withoutBismillah(s['ay'][i]['a'] as String, bismillah)
                  : s['ay'][i]['a'] as String,
              urdu: s['ay'][i]['u'] as String,
              english: s['ay'][i]['e'] as String,
            ),
        ],
      ),
  ];
}

/// Tanzil writes the Bismillah in front of the first ayah of a surah. The data
/// file still has it in surahs 95 and 97, spelled with a shaddah, so the app
/// showed it twice there. The ayah itself is not changed.
String _withoutBismillah(String ayah, String bismillah) {
  final marks = RegExp('[\u064B-\u065F\u0670]');
  final words = ayah.split(' ');
  final opening = bismillah.split(' ');
  if (words.length <= opening.length) return ayah;
  for (var i = 0; i < opening.length; i++) {
    if (words[i].replaceAll(marks, '') != opening[i].replaceAll(marks, '')) {
      return ayah;
    }
  }
  return words.sublist(opening.length).join(' ');
}
