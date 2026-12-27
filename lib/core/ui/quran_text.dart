/// Prepares Tanzil Uthmani text (alquran.cloud, edition `quran-uthmani`)
/// for fonts that follow standard Unicode, such as Amiri.
///
/// Only the display string changes. Keep the original text in your database.
abstract final class QuranText {
  // Tanzil writes open tanween as a tanween followed by a small meem.
  // Standard Unicode has one dedicated character for each of them.
  static const Map<String, String> _openTanween = {
    '\u064B\u06ED': '\u08F0', // open fathatan
    '\u064C\u06ED': '\u08F1', // open dammatan
    '\u064D\u06E2': '\u08F2', // open kasratan
  };

  // Do NOT touch these pairs. They are real iqlab marks:
  // 064B+06E2, 064C+06E2, 064D+06ED.

  // Tanzil puts a space before waqf signs, which pushes them off the word.
  static final RegExp _spaceBeforeWaqf = RegExp(' (?=[\u06D6-\u06DC])');

  static String forDisplay(String source) {
    var text = source;
    _openTanween.forEach((from, to) => text = text.replaceAll(from, to));
    return text.replaceAll(_spaceBeforeWaqf, '');
  }

  /// Counts the open tanween in the whole Quran after conversion.
  /// Expected for all 6236 ayahs: fathatan 2901, dammatan 1807, kasratan 1935.
  /// A small difference can come from the text edition; check those ayahs
  /// against a printed mushaf.
  static ({int fathatan, int dammatan, int kasratan}) countOpenTanween(
    Iterable<String> ayahs,
  ) {
    var f = 0, d = 0, k = 0;
    for (final ayah in ayahs) {
      final text = forDisplay(ayah);
      f += '\u08F0'.allMatches(text).length;
      d += '\u08F1'.allMatches(text).length;
      k += '\u08F2'.allMatches(text).length;
    }
    return (fathatan: f, dammatan: d, kasratan: k);
  }
}
