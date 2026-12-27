import 'dart:convert';

import 'package:flutter/services.dart';

import 'quran_repo.dart';
import 'ui/quran_text.dart';

/// One word of the mushaf, with its waqf signs attached.
class MushafWord {
  const MushafWord(this.text, this.ayah, {required this.endsAyah});

  /// Ready to draw: already through [QuranText.forDisplay].
  final String text;
  final Ayah ayah;
  final bool endsAyah;
}

sealed class MushafLine {
  const MushafLine();
}

class SurahTitleLine extends MushafLine {
  const SurahTitleLine(this.surah);
  final Surah surah;
}

class BismillahLine extends MushafLine {
  const BismillahLine(this.text);
  final String text;
}

class TextLine extends MushafLine {
  const TextLine(this.words);
  final List<MushafWord> words;
}

/// Line and page breaks of the 15-line Madinah mushaf (King Fahd Complex,
/// 1441H, 604 pages). The words themselves come from [QuranRepo]; the data file
/// only says which word starts each line. See tool/build_quran_assets.py.
class MushafLayout {
  MushafLayout._(this._repo, this._pages, int words) {
    for (final s in _repo.surahs) {
      for (final a in s.ayahs) {
        _ayahs.add((s, a));
        _ayahStart.add(_wordCount);
        _wordCount += wordsOf(a.arabic).length;
      }
    }
    // Every line would be shifted if the text and the line data did not match.
    if (_wordCount != words) {
      throw StateError('The mushaf lines do not fit the Quran text');
    }
  }

  static const int linesPerPage = 15;

  static Future<MushafLayout> load(QuranRepo repo) async {
    final data = await rootBundle.load('assets/data/mushaf_lines.json');
    return MushafLayout.parse(repo, utf8.decode(Uint8List.sublistView(data)));
  }

  factory MushafLayout.parse(QuranRepo repo, String json) {
    final map = jsonDecode(json) as Map<String, dynamic>;
    return MushafLayout._(repo, [
      for (final p in map['pages'] as List) (p as List).cast<int>(),
    ], map['words'] as int);
  }

  final QuranRepo _repo;

  /// For each page, the position in the Quran of the first word of each line.
  final List<List<int>> _pages;
  final List<(Surah, Ayah)> _ayahs = [];
  final List<int> _ayahStart = [];
  int _wordCount = 0;

  int get pageCount => _pages.length;

  /// Splits an ayah for display. The rub al-hizb and sajdah signs stay with the
  /// word next to them.
  static List<String> wordsOf(String ayah) => QuranText.forDisplay(ayah)
      .replaceAll('\u06DE ', '\u06DE\u00A0')
      .replaceAll(' \u06E9', '\u00A0\u06E9')
      .split(' ');

  /// Page (from 1) on which the ayah begins.
  int pageOf(int surah, int ayah) {
    final word = _ayahStart[_repo.surah(surah).ayahs[ayah - 1].global - 1];
    return _lastWhere(_pages.length, (i) => _pages[i].first <= word) + 1;
  }

  /// The first ayah that begins on the page, or the running one if none does.
  (Surah, Ayah) firstAyah(int page) {
    final start = _pages[page - 1].first;
    final i = _ayahAt(start);
    final next = i + 1;
    if (_ayahStart[i] < start &&
        next < _ayahs.length &&
        _ayahStart[next] < _pageEnd(page)) {
      return _ayahs[next];
    }
    return _ayahs[i];
  }

  /// The surah and ayah that the first word of the page belongs to.
  (Surah, Ayah) top(int page) => _ayahs[_ayahAt(_pages[page - 1].first)];

  List<MushafLine> page(int page) {
    final starts = _pages[page - 1];
    final lines = <MushafLine>[];
    for (var l = 0; l < starts.length; l++) {
      final from = starts[l];
      final to = l + 1 < starts.length ? starts[l + 1] : _pageEnd(page);
      final (surah, ayah) = _ayahs[_ayahAt(from)];
      if (ayah.number == 1 && _ayahStart[ayah.global - 1] == from) {
        lines.add(SurahTitleLine(surah));
        if (surah.hasBismillah) {
          lines.add(BismillahLine(QuranText.forDisplay(_repo.bismillah)));
        }
      }
      lines.add(TextLine(_words(from, to)));
    }
    return lines;
  }

  List<MushafWord> _words(int from, int to) {
    final out = <MushafWord>[];
    for (var i = _ayahAt(from); i < _ayahs.length; i++) {
      final start = _ayahStart[i];
      if (start >= to) break;
      final ayah = _ayahs[i].$2;
      final words = wordsOf(ayah.arabic);
      for (var w = 0; w < words.length; w++) {
        if (start + w < from || start + w >= to) continue;
        out.add(MushafWord(words[w], ayah, endsAyah: w == words.length - 1));
      }
    }
    return out;
  }

  int _pageEnd(int page) =>
      page < _pages.length ? _pages[page].first : _wordCount;

  int _ayahAt(int word) =>
      _lastWhere(_ayahStart.length, (i) => _ayahStart[i] <= word);

  /// Largest index for which [test] holds; it holds for 0 and then stops once.
  static int _lastWhere(int length, bool Function(int) test) {
    var low = 0, high = length - 1;
    while (low < high) {
      final mid = (low + high + 1) >> 1;
      test(mid) ? low = mid : high = mid - 1;
    }
    return low;
  }
}
