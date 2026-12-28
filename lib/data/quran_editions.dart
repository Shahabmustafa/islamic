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

  /// Version on 28 December 2026, used until the server names a newer one.
  final String version;
  final EditionField field;
}

const translationEditions = <QuranEdition>[
  QuranEdition(
    'pashto_zakaria',
    kind: EditionKind.translation,
    language: 'Pashto',
    languageCode: 'ps',
    author: 'Abu Zakaria Abdussalam',
    version: '1.0.1',
  ),
  QuranEdition(
    'pashto_rwwad',
    kind: EditionKind.translation,
    language: 'Pashto',
    languageCode: 'ps',
    author: 'Rowwad Translation Center',
    version: '1.0.1',
  ),
  QuranEdition(
    'urdu_junagarhi',
    kind: EditionKind.translation,
    language: 'Urdu',
    languageCode: 'ur',
    author: 'Muhammad Junagarhi',
    version: '1.1.3',
  ),
  QuranEdition(
    'english_hilali_khan',
    kind: EditionKind.translation,
    language: 'English',
    languageCode: 'en',
    author: 'Hilali and Khan',
    version: '1.1.3',
  ),
  QuranEdition(
    'english_rwwad',
    kind: EditionKind.translation,
    language: 'English',
    languageCode: 'en',
    author: 'Rowwad Translation Center',
    version: '1.0.22',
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
];

/// The translation that is turned on together with an app language. Urdu and
/// English are part of the app, Arabic needs none, and QuranEnc.com has no Malay
/// one.
const _editionByLanguage = {
  'ps': 'pashto_rwwad',
  'fa': 'persian_ih',
  'hi': 'hindi_omari',
  'bn': 'bengali_rwwad',
  'tr': 'turkish_rwwad',
  'id': 'indonesian_affairs',
  'ta': 'tamil_omar',
  'si': 'sinhalese_mahir',
  'ha': 'hausa_gummi',
  'fr': 'french_rashid',
  'de': 'german_bubenheim',
};

QuranEdition? editionForLanguage(String code) {
  final key = _editionByLanguage[code];
  if (key == null) return null;
  return translationEditions.firstWhere((e) => e.key == key);
}

QuranEdition tafseerByKey(String? key) => tafseerEditions.firstWhere(
  (e) => e.key == key,
  orElse: () => tafseerEditions.first,
);
