import '../../core/l10n.dart';
import '../../core/quran_repo.dart';
import '../../core/quran_texts.dart';
import '../../data/quran_editions.dart';

/// What an ayah means in the language of the app, and the code of the language
/// it is written in. Null in Arabic, where the ayah needs no translation.
///
/// Urdu and English are part of the app. Other languages come from QuranEnc.com;
/// until the surah is loaded, and for a language without an edition, the
/// English one is used. Safe in build().
({String text, String code})? ayahMeaning(
  QuranTexts texts,
  int surah,
  Ayah ayah,
) {
  final lang = L10n.lang;
  if (lang == AppLang.ar) return null;
  if (lang == AppLang.ur) return (text: ayah.urdu, code: lang.code);
  final edition = editionForLanguage(lang.code);
  if (edition != null) {
    texts.ensure(edition, surah);
    final loaded = texts.text(edition, surah);
    if (loaded != null) {
      return (text: loaded.of(edition, ayah.number), code: lang.code);
    }
  }
  return (text: ayah.english, code: AppLang.en.code);
}
