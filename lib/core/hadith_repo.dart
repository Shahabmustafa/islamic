import 'dart:convert';
import 'dart:io' show gzip;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/hadith_books.dart';
import 'quran_search.dart';

/// A hadith exactly as HadeethEnc.com publishes it.
@immutable
class Hadith {
  const Hadith({
    required this.id,
    required this.title,
    required this.arabic,
    required this.text,
    required this.explanation,
    required this.lessons,
    required this.grade,
    required this.attribution,
    required this.books,
    required this.language,
    required this.version,
    required this.searchKey,
  });

  /// Its number on HadeethEnc.com; [books] has its numbers in the books.
  final int id;
  final String title;
  final String arabic;

  /// The translation; the same as [arabic] in Arabic.
  final String text;

  /// Empty when there is none.
  final String explanation;

  /// What scholars take from it, one on each line. Empty when there are none.
  final String lessons;
  final String grade;

  /// Who collected it, such as "Narrated by Muslim".
  final String attribution;

  /// The books it is in, with its number there, such as "1521" or
  /// "1258-1259". Null when the source does not clearly give one.
  final Map<HadithBook, String?> books;

  /// Code of the language of [text], [title] and the rest.
  final String language;

  /// Version of the [text] on HadeethEnc.com.
  final String version;

  /// [arabic] and [text] in the form that searches are compared with.
  final String searchKey;
}

/// The hadiths in assets/hadith, which work without internet.
class HadithRepo {
  HadithRepo({Future<ByteData> Function(String asset)? read})
    : _read = read ?? rootBundle.load;

  final Future<ByteData> Function(String asset) _read;
  final Map<String, Future<List<Hadith>>> _loaded = {};

  /// The hadiths with a translation in [language], then the others in English.
  /// A failed load is tried again the next time.
  Future<List<Hadith>> load(String language) =>
      _loaded[language] ??= _load(language).onError<Object>((e, stack) {
        _loaded.remove(language);
        debugPrint('Hadiths in $language could not be loaded: $e');
        return Future.error(e, stack);
      });

  Future<List<Hadith>> _load(String language) async {
    // Arabic is the source of all of them and needs no translation.
    final shown = language == 'ar' ? ['ar'] : {language, 'en'};
    return compute(parseHadiths, (
      arabic: await _bytes('ar'),
      shown: [for (final code in shown) (code, await _bytes(code))],
    ));
  }

  Future<Uint8List> _bytes(String language) async =>
      Uint8List.sublistView(await _read('assets/hadith/$language.bin'));
}

typedef HadithFiles = ({Uint8List arabic, List<(String, Uint8List)> shown});

/// Reads the files that tool/build_hadith_assets.py writes. A hadith comes from
/// the first of the shown languages that has it.
@visibleForTesting
List<Hadith> parseHadiths(HadithFiles files) {
  Map<String, dynamic> read(Uint8List bytes) =>
      jsonDecode(utf8.decode(gzip.decode(bytes))) as Map<String, dynamic>;
  List<List<dynamic>> rows(Map<String, dynamic> file) =>
      (file['hadiths'] as List).cast();
  final arabic = {for (final r in rows(read(files.arabic))) r[0] as int: r};
  final seen = <int>{};
  return [
    for (final (code, bytes) in files.shown)
      if (read(bytes) case final file)
        for (final r in rows(file))
          if (seen.add(r[0] as int))
            _hadith(r, arabic[r[0]]!, code, file['version'] as String),
  ];
}

Hadith _hadith(
  List<dynamic> row,
  List<dynamic> arabic,
  String language,
  String version,
) =>
    Hadith(
      id: row[0] as int,
      title: row[1] as String,
      arabic: arabic[2] as String,
      text: row[2] as String,
      explanation: row[3] as String,
      lessons: row[4] as String,
      grade: row[5] as String,
      attribution: row[6] as String,
      books: {
        for (final (i, b) in (arabic[7] as List).indexed)
          HadithBook.values[b as int]: switch ((arabic[8] as List)[i]
              as String) {
            '' => null,
            final number => number,
          },
      },
      language: language,
      version: version,
      searchKey: hadithSearchKey(
        language == 'ar' ? row[2] as String : '${arabic[2]} ${row[2]}',
      ),
    );

/// Text without vowel signs, punctuation and capitals. Only used to compare.
///
/// A plain loop, because a RegExp with Unicode classes takes about a minute for
/// all the texts of one language.
String hadithSearchKey(String s) {
  final out = StringBuffer();
  var gap = false;
  for (final c in QuranSearch.fold(s).codeUnits) {
    if (_separates(c)) {
      gap = true;
      continue;
    }
    if (gap && out.isNotEmpty) out.write(' ');
    gap = false;
    out.writeCharCode(c);
  }
  return out.toString();
}

/// Spaces and punctuation of the languages of the app.
bool _separates(int c) =>
    c < 0x30 ||
    c >= 0x3A && c <= 0x40 ||
    c >= 0x5B && c <= 0x60 ||
    c >= 0x7B && c <= 0xBF ||
    c >= 0x600 && c <= 0x61F ||
    c >= 0x66A && c <= 0x66D ||
    c == 0x6D4 || // Urdu full stop
    c == 0x964 || // danda
    c == 0x965 ||
    c >= 0x2000 && c <= 0x206F ||
    c == 0xFD3E || // ornate brackets
    c == 0xFD3F;

/// Hadiths with the whole phrase first, then those with every word. A number
/// finds the hadiths with that number in a book or on HadeethEnc.com.
List<Hadith> searchHadiths(List<Hadith> all, String query) {
  final key = hadithSearchKey(query);
  if (key.isEmpty) return all;
  final words = key.split(' ');
  final number = int.tryParse(key);
  final exact = <Hadith>[], phrase = <Hadith>[], scattered = <Hadith>[];
  for (final h in all) {
    if (number != null &&
        (h.id == number || h.books.values.contains('$number'))) {
      exact.add(h);
    } else if (h.searchKey.contains(key)) {
      phrase.add(h);
    } else if (words.every(h.searchKey.contains)) {
      scattered.add(h);
    }
  }
  return [...exact, ...phrase, ...scattered];
}
