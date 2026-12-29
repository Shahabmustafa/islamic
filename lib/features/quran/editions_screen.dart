import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/l10n.dart';
import '../../core/quran_texts.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/quran_editions.dart';

/// The Quran translation and tafseer in the language of the app, and saving them
/// for reading without internet.
class EditionsScreen extends StatelessWidget {
  const EditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppSettings>().lang;
    final text = Theme.of(context).textTheme;
    final translation = editionForLanguage(lang.code);
    final tafseer = tafseerForLanguage(lang.code);
    final urdu = lang == AppLang.ur;
    return Scaffold(
      appBar: AppBar(title: const ScreenTitle('Translations and tafseer')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.xl),
          children: [
            if (lang != AppLang.ar) ...[
              const SectionTitle('Translation', first: true),
              if (translation != null)
                _Edition(translation)
              else
                // Part of the app, so there is nothing to download.
                RowGroup(
                  children: [
                    AppRow(
                      title: urdu ? 'Urdu' : 'English',
                      subtitle: urdu
                          ? 'Fateh Muhammad Jalandhry'
                          : 'Sahih International',
                    ),
                  ],
                ),
            ],
            SectionTitle('Tafseer', first: lang == AppLang.ar),
            Text(
              'Tap an ayah while reading and choose Tafseer.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: Gap.sm),
            _Edition(tafseer),
            const SizedBox(height: Gap.lg),
            Text(
              'From QuranEnc.com, shown unchanged. Each surah needs internet the first time and then stays on your phone.',
              style: text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _Edition extends StatelessWidget {
  const _Edition(this.edition);

  final QuranEdition edition;

  @override
  Widget build(BuildContext context) => RowGroup(
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppRow(title: edition.language, subtitle: edition.author),
          _Offline(edition),
        ],
      ),
    ],
  );
}

/// Saving all 114 surahs of an edition, and how far that is.
class _Offline extends StatelessWidget {
  const _Offline(this.edition);

  final QuranEdition edition;

  @override
  Widget build(BuildContext context) {
    if (!QuranTexts.canDownload) return const SizedBox.shrink();
    final texts = context.watch<QuranTexts>();
    final style = Theme.of(context).textTheme.bodyMedium;
    final running = texts.downloading(edition);
    final (label, button, run) = running
        ? (
            'Downloading, ${texts.savedSurahs(edition)} of ${texts.totalSurahs}',
            'Cancel',
            () => texts.cancelDownload(edition),
          )
        : texts.downloaded(edition)
        ? (
            'Downloaded, works without internet',
            'Remove',
            () => texts.remove(edition),
          )
        : texts.downloadFailed(edition)
        ? (
            'Download stopped. Check your internet and free storage.',
            'Try again',
            () => texts.download(edition),
          )
        : ('Read without internet', 'Download', () => texts.download(edition));
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(Gap.lg, 0, Gap.lg, Gap.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: Gap.sm),
          SmallButton(label: button, onPressed: run),
        ],
      ),
    );
  }
}
