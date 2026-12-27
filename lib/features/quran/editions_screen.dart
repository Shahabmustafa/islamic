import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/l10n.dart';
import '../../core/quran_texts.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/quran_editions.dart';

/// Turns extra translations on, and saves translations and tafseer for reading
/// without internet.
class EditionsScreen extends StatelessWidget {
  const EditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: const Text('Translations and tafseer'),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.xl),
          children: [
            const SectionTitle('Translations'),
            RowGroup(
              children: [
                _ToggleRow(
                  title: 'Urdu',
                  subtitle: 'Fateh Muhammad Jalandhry',
                  value: s.showUrdu,
                  onChanged: s.setShowUrdu,
                ),
                _ToggleRow(
                  title: 'English',
                  subtitle: 'Sahih International',
                  value: s.showEnglish,
                  onChanged: s.setShowEnglish,
                ),
                for (final e in translationEditions)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ToggleRow(
                        title: e.language,
                        subtitle: e.author,
                        value: s.extraTranslations.contains(e.key),
                        onChanged: (_) => s.toggleTranslation(e.key),
                      ),
                      if (s.extraTranslations.contains(e.key)) _Offline(e),
                    ],
                  ),
              ],
            ),
            const SectionTitle('Tafseer'),
            Text(
              'Tap an ayah while reading and choose Tafseer.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: Gap.sm),
            RowGroup(
              children: [
                for (final e in tafseerEditions)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppRow(title: e.language, subtitle: e.author),
                      _Offline(e),
                    ],
                  ),
              ],
            ),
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

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: AppRow(
      title: title,
      subtitle: subtitle,
      trailing: Switch(value: value, onChanged: onChanged),
      onTap: () => onChanged(!value),
    ),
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
      padding: const EdgeInsetsDirectional.fromSTEB(Gap.lg, 0, Gap.sm, Gap.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: Gap.sm),
          TextButton(onPressed: run, child: Text(button)),
        ],
      ),
    );
  }
}
