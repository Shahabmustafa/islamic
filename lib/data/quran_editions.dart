enum EditionKind { translation, tafseer }

/// Which part of a QuranEnc.com answer an edition shows.
enum EditionField { translation, footnotes }

/// A translation or tafseer from QuranEnc.com. Its terms allow republishing when
/// the text is unchanged, the source and version are shown, and the latest
/// version is used.
class QuranEdition {
  const QuranEdition(
    this.key, {
    required this.kind,
    required this.language,
    required this.languageCode,
    required this.author,
    required this.version,
    this.field = EditionField.translation,
  });

  /// Name of the edition in the QuranEnc.com API.
  final String key;
  final EditionKind kind;

  /// English name; translated through tr().
  final String language;
  final String languageCode;
  final String author;

  /// Version when this was written, used until the server names a newer one.
  final String version;
  final EditionField field;
}

/// The Quran translation of each language of the app. Urdu and English are part
/// of the app, Arabic needs none, and QuranEnc.com has no Malay one.
const translationEditions = <QuranEdition>[
  QuranEdition(
    'pashto_rwwad',
    kind: EditionKind.translation,
    language: 'Pashto',
    languageCode: 'ps',
    author: 'Rowwad Translation Center',
    version: '1.0.1',
  ),
  QuranEdition(
    'persian_ih',
    kind: EditionKind.translation,
    language: 'Persian',
    languageCode: 'fa',
    author: 'Rowwad Translation Center',
    version: '1.1.3',
  ),
  QuranEdition(
    'hindi_omari',
    kind: EditionKind.translation,
    language: 'Hindi',
    languageCode: 'hi',
    author: 'Azizul Haq Al-Omari',
    version: '1.1.5',
  ),
  QuranEdition(
    'bengali_rwwad',
    kind: EditionKind.translation,
    language: 'Bengali',
    languageCode: 'bn',
    author: 'Rowwad Translation Center',
    version: '1.1.4',
  ),
  QuranEdition(
    'turkish_rwwad',
    kind: EditionKind.translation,
    language: 'Turkish',
    languageCode: 'tr',
    author: 'Rowwad Translation Center',
    version: '1.0.4',
  ),
  QuranEdition(
    'indonesian_affairs',
    kind: EditionKind.translation,
    language: 'Indonesian',
    languageCode: 'id',
    author: 'Kementerian Agama Republik Indonesia',
    version: '1.0.1',
  ),
  QuranEdition(
    'tamil_omar',
    kind: EditionKind.translation,
    language: 'Tamil',
    languageCode: 'ta',
    author: 'Omar Sharif',
    version: '1.0.4',
  ),
  QuranEdition(
    'sinhalese_mahir',
    kind: EditionKind.translation,
    language: 'Sinhala',
    languageCode: 'si',
    author: 'Rowwad Translation Center',
    version: '1.0.6',
  ),
  QuranEdition(
    'hausa_gummi',
    kind: EditionKind.translation,
    language: 'Hausa',
    languageCode: 'ha',
    author: 'Abu Bakr Mahmoud Gumi',
    version: '1.2.3',
  ),
  QuranEdition(
    'french_rashid',
    kind: EditionKind.translation,
    language: 'French',
    languageCode: 'fr',
    author: 'Rashid Maach',
    version: '1.0.6',
  ),
  QuranEdition(
    'german_bubenheim',
    kind: EditionKind.translation,
    language: 'German',
    languageCode: 'de',
    author: 'Frank Bubenheim, Nadeem Elyas',
    version: '1.1.6',
  ),
];

const tafseerEditions = <QuranEdition>[
  QuranEdition(
    'urdu_junagarhi',
    kind: EditionKind.tafseer,
    language: 'Urdu',
    languageCode: 'ur',
    author: 'Notes in the Muhammad Junagarhi edition',
    version: '1.1.3',
    field: EditionField.footnotes,
  ),
  QuranEdition(
    'pashto_mokhtasar',
    kind: EditionKind.tafseer,
    language: 'Pashto',
    languageCode: 'ps',
    author: 'Al-Mukhtasar, Tafsir Center for Quranic Studies',
    version: '1.0.0',
  ),
  QuranEdition(
    'arabic_mokhtasar',
    kind: EditionKind.tafseer,
    language: 'Arabic',
    languageCode: 'ar',
    author: 'Al-Mukhtasar, Tafsir Center for Quranic Studies',
    version: '1.0.0',
  ),
  QuranEdition(
    'persian_mokhtasar',
    kind: EditionKind.tafseer,
    language: 'Persian',
    languageCode: 'fa',
    author: 'Al-Mukhtasar, Tafsir Center for Quranic Studies',
    version: '1.0.0',
  ),
  QuranEdition(
    'hindi_mokhtasar',
    kind: EditionKind.tafseer,
    language: 'Hindi',
    languageCode: 'hi',
    author: 'Al-Mukhtasar, Tafsir Center for Quranic Studies',
    version: '1.0.0',
  ),
  QuranEdition(
    'bengali_mokhtasar',
    kind: EditionKind.tafseer,
    language: 'Bengali',
    languageCode: 'bn',
    author: 'Al-Mukhtasar, Tafsir Center for Quranic Studies',
    version: '1.0.0',
  ),
  QuranEdition(
    'turkish_mokhtasar',
    kind: EditionKind.tafseer,
    language: 'Turkish',
    languageCode: 'tr',
    author: 'Al-Mukhtasar, Tafsir Center for Quranic Studies',
    version: '1.1.0',
  ),
  QuranEdition(
    'indonesian_mokhtasar',
    kind: EditionKind.tafseer,
    language: 'Indonesian',
    languageCode: 'id',
    author: 'Al-Mukhtasar, Tafsir Center for Quranic Studies',
    version: '1.0.0',
  ),
  QuranEdition(
    'tamil_mokhtasar',
    kind: EditionKind.tafseer,
    language: 'Tamil',
    languageCode: 'ta',
    author: 'Al-Mukhtasar, Tafsir Center for Quranic Studies',
    version: '1.0.0',
  ),
  QuranEdition(
    'sinhalese_mokhtasar',
    kind: EditionKind.tafseer,
    language: 'Sinhala',
    languageCode: 'si',
    author: 'Al-Mukhtasar, Tafsir Center for Quranic Studies',
    version: '1.0.0',
  ),
  QuranEdition(
    'french_mokhtasar',
    kind: EditionKind.tafseer,
    language: 'French',
    languageCode: 'fr',
    author: 'Al-Mukhtasar, Tafsir Center for Quranic Studies',
    version: '1.0.0',
  ),
];

QuranEdition? _find(List<QuranEdition> editions, String code) {
  for (final e in editions) {
    if (e.languageCode == code) return e;
  }
  return null;
}

QuranEdition? editionForLanguage(String code) =>
    _find(translationEditions, code);

/// The tafseer of a language. QuranEnc.com has none in English, German, Hausa
/// and Malay; the Arabic one is used there.
QuranEdition tafseerForLanguage(String code) =>
    _find(tafseerEditions, code) ?? _find(tafseerEditions, 'ar')!;
