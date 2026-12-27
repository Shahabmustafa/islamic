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

  /// Version on 27 December 2026, used until the server names a newer one.
  final String version;
  final EditionField field;

  bool get isRtl => languageCode != 'en';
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

QuranEdition tafseerByKey(String? key) => tafseerEditions.firstWhere(
  (e) => e.key == key,
  orElse: () => tafseerEditions.first,
);
