import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart';

import 'quran_repo.dart';

enum MatchedText { arabic, urdu, english }

class AyahMatch {
  const AyahMatch(this.surah, this.ayah, this.text, this.words);
  final Surah surah;
  final Ayah ayah;

  /// Which text the words were found in.
  final MatchedText text;

  /// Positions of the found words when that text is split at its spaces.
  final Set<int> words;
}

/// Finds ayahs by words in Arabic, Urdu or English, without internet.
///
/// Arabic can be typed with or without vowel signs, in everyday spelling
/// (assets/data/quran_search.json) or in the Uthmani spelling of the mushaf.
class QuranSearch {
  QuranSearch._();

  static Future<QuranSearch> load(QuranRepo repo) async {
    final data = await rootBundle.load('assets/data/quran_search.json');
    final plain = (jsonDecode(utf8.decode(Uint8List.sublistView(data))) as List)
        .cast<String>();
    final search = QuranSearch._();
    for (final s in repo.surahs) {
      for (final a in s.ayahs) {
        search._entries.add(
          _Entry(s, a, [
            (MatchedText.arabic, _Words(plain[a.global - 1])),
            (MatchedText.arabic, _Words(_attachSigns(a.arabic))),
            (MatchedText.urdu, _Words(a.urdu)),
            (MatchedText.english, _Words(a.english)),
          ]),
        );
      }
      // Lets the screen draw a frame between surahs.
      await Future<void>.delayed(Duration.zero);
    }
    return search;
  }

  final List<_Entry> _entries = [];

  /// Shorter input would match most of the Quran.
  static const int minLength = 2;

  static bool canSearch(String query) =>
      normalize(query).replaceAll(' ', '').length >= minLength;

  /// Ayahs with the whole phrase come first, then ayahs that have every word.
  List<AyahMatch> find(String query) {
    if (!canSearch(query)) return const [];
    final words = normalize(query).split(' ');
    final phrase = <AyahMatch>[], inside = <AyahMatch>[], all = <AyahMatch>[];
    for (final e in _entries) {
      AyahMatch? partial, scattered;
      var exact = false;
      for (final (kind, text) in e.texts) {
        final at = text.phrase(words);
        if (at != null) {
          final match = AyahMatch(e.surah, e.ayah, kind, at.words);
          if (at.whole) {
            phrase.add(match);
            exact = true;
            break;
          }
          partial ??= match;
        } else if (words.length > 1 && partial == null && scattered == null) {
          final found = text.every(words);
          if (found != null) {
            scattered = AyahMatch(e.surah, e.ayah, kind, found);
          }
        }
      }
      if (exact) continue;
      if (partial != null) {
        inside.add(partial);
      } else if (scattered != null) {
        all.add(scattered);
      }
    }
    return [...phrase, ...inside, ...all];
  }

  /// "2:255" or "2 255", or null when that is not an ayah of the Quran.
  static (Surah, Ayah)? reference(QuranRepo repo, String query) {
    final m = RegExp(
      r'^(\d{1,3})\s*[:\s]\s*(\d{1,3})$',
    ).firstMatch(_westernDigits(query.trim()));
    if (m == null) return null;
    final s = int.parse(m[1]!), a = int.parse(m[2]!);
    if (s < 1 || s > repo.surahs.length) return null;
    final surah = repo.surah(s);
    if (a < 1 || a > surah.ayahs.length) return null;
    return (surah, surah.ayahs[a - 1]);
  }

  static String _westernDigits(String s) => s.replaceAllMapped(
    RegExp('[\u0660-\u0669\u06F0-\u06F9]'),
    (m) => '${m[0]!.codeUnitAt(0) & 0xF}',
  );

  /// Tanzil puts waqf signs between spaces; they are not words of their own.
  static String _attachSigns(String ayah) => ayah
      .replaceAll(RegExp(' (?=[\u06D6-\u06DC\u06E9])'), '')
      .replaceAll('\u06DE ', '');

  // Vowel signs, Quran marks, tatweel and characters without width.
  static final RegExp _marks = RegExp(
    '[\u0610-\u061A\u0621\u0640\u064B-\u065F\u0670\u06D6-\u06ED'
    '\u08D3-\u08FF\u200B-\u200F\u2060\uFEFF]',
  );
  static final RegExp _letters = RegExp('[^a-z0-9\u0620-\u06D3]+');

  /// Letters that are typed differently on Arabic, Urdu and Pashto keyboards.
  static const Map<int, int> _same = {
    0x0622: 0x0627, 0x0623: 0x0627, 0x0625: 0x0627, 0x0671: 0x0627, // alif
    0x0624: 0x0648, // waw with hamza
    0x0626: 0x064A, 0x0649: 0x064A, 0x06CC: 0x064A, 0x06D2: 0x064A, // ya
    0x06D3: 0x064A,
    0x06A9: 0x0643, // kaf
    0x0629: 0x0647, 0x06C1: 0x0647, 0x06BE: 0x0647, 0x06C2: 0x0647, // ha
    0x06C3: 0x0647, 0x06D5: 0x0647, 0x06C0: 0x0647,
    0x06BA: 0x0646, // noon ghunna
  };

  /// Only used to compare; never shown.
  static String normalize(String s) =>
      fold(s).replaceAll(_letters, ' ').trim();

  /// Without capitals and vowel signs, and with one form for letters that
  /// differ between keyboards.
  static String fold(String s) => String.fromCharCodes([
    for (final c in s.toLowerCase().replaceAll(_marks, '').codeUnits)
      _same[c] ?? c,
  ]);
}

class _Entry {
  const _Entry(this.surah, this.ayah, this.texts);
  final Surah surah;
  final Ayah ayah;
  final List<(MatchedText, _Words)> texts;
}

/// A text as one searchable string that still knows its original words.
class _Words {
  factory _Words(String source) {
    final buffer = StringBuffer();
    final starts = <int>[];
    final index = <int>[];
    final words = source.split(' ');
    for (var i = 0; i < words.length; i++) {
      final n = QuranSearch.normalize(words[i]);
      if (n.isEmpty) continue;
      if (buffer.isNotEmpty) buffer.write(' ');
      starts.add(buffer.length);
      index.add(i);
      buffer.write(n);
    }
    return _Words._(
      buffer.toString(),
      Uint16List.fromList(starts),
      Uint16List.fromList(index),
    );
  }
  const _Words._(this.text, this._starts, this._index);

  final String text;
  final Uint16List _starts;
  final Uint16List _index;

  ({Set<int> words, bool whole})? phrase(List<String> query) {
    final q = query.join(' ');
    var at = text.indexOf(q);
    if (at < 0) return null;
    final first = at;
    // A later place may have it as whole words.
    while (at >= 0) {
      final end = at + q.length;
      if ((at == 0 || text[at - 1] == ' ') &&
          (end == text.length || text[end] == ' ')) {
        return (words: _between(at, end), whole: true);
      }
      at = text.indexOf(q, at + 1);
    }
    return (words: _between(first, first + q.length), whole: false);
  }

  Set<int>? every(List<String> query) {
    final found = <int>{};
    for (final w in query) {
      final at = text.indexOf(w);
      if (at < 0) return null;
      found.addAll(_between(at, at + w.length));
    }
    return found;
  }

  Set<int> _between(int from, int to) => {
    for (var i = 0; i < _starts.length; i++)
      if (_starts[i] < to &&
          (i + 1 == _starts.length || _starts[i + 1] > from + 1))
        _index[i],
  };
}
