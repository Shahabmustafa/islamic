import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/l10n.dart';
import '../../core/quran_repo.dart';
import '../../core/quran_texts.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/namaz_guide.dart';
import '../../data/namaz_recitations.dart';
import '../quran/ayah_meaning.dart';
import '../quran/edition_text.dart';
import 'posture_figure.dart';
import 'reference_rows.dart';

/// One step on each page: the posture, what to do, the words and their meaning.
class NamazStepScreen extends StatefulWidget {
  const NamazStepScreen({super.key, required this.index});

  final int index;

  @override
  State<NamazStepScreen> createState() => _NamazStepScreenState();
}

class _NamazStepScreenState extends State<NamazStepScreen> {
  late final _pages = PageController(initialPage: widget.index);
  late int _index = widget.index;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int index) => _pages.animateToPage(
    index,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final last = namazSteps.length - 1;
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(namazSteps[_index].title)),
      body: PageView.builder(
        controller: _pages,
        itemCount: namazSteps.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (_, i) => _StepPage(namazSteps[i]),
      ),
      bottomNavigationBar: StepBar(
        // Kept in this order in right-to-left languages.
        label: '\u2066${_index + 1} / ${last + 1}\u2069',
        previousLabel: 'Previous step',
        nextLabel: 'Next step',
        onPrevious: _index > 0 ? () => _go(_index - 1) : null,
        onNext: _index < last ? () => _go(_index + 1) : null,
      ),
    );
  }
}

class _StepPage extends StatelessWidget {
  const _StepPage(this.step);

  final NamazStep step;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyLarge;
    return ListView(
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, Gap.xl),
      children: [
        Center(
          child: PostureFigure(
            step.posture,
            size: 160,
            background: theme.scaffoldBackgroundColor,
          ),
        ),
        const SizedBox(height: Gap.lg),
        Text(step.instruction, style: body),
        for (final words in step.words) ...[
          const SizedBox(height: Gap.md),
          switch (words) {
            SaidWords(:final recitation) => _Recited(recitation),
            SaidAyahs() => _Ayahs(words),
          },
        ],
        if (step.after case final after?) ...[
          const SizedBox(height: Gap.lg),
          Text(after, style: body),
        ],
        if (step.behindImam case final text?) ...[
          const SectionTitle('Behind an imam'),
          Text(text, style: body),
        ],
        if (step.women case final text?) ...[
          const SectionTitle('For women'),
          Text(text, style: body),
        ],
        const SectionTitle('Sources'),
        ReferenceRows(step.references),
      ],
    );
  }
}

class _Recited extends StatelessWidget {
  const _Recited(this.recitation);

  final Recitation recitation;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final wanted = settings.lang.code;
    final code = recitation.meanings.containsKey(wanted) ? wanted : 'en';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ArabicText(recitation.arabic, size: settings.arabicSize),
        if (wanted != 'ar') ...[
          const SizedBox(height: Gap.xs),
          EditionText(
            recitation.meanings[code]!,
            code: code,
            size: settings.transSize,
          ),
          if (code != wanted) ...[
            const SizedBox(height: Gap.xs),
            Text(
              'Shown in English, because the source has no translation in your language.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ],
    );
  }
}

class _Ayahs extends StatelessWidget {
  const _Ayahs(this.words);

  final SaidAyahs words;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final texts = context.watch<QuranTexts>();
    final surah = context.read<QuranRepo>().surah(words.surah);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final ayah in surah.ayahs.sublist(words.from - 1, words.to)) ...[
          ArabicText(ayah.arabic, size: settings.arabicSize, isQuran: true),
          if (ayahMeaning(texts, surah.number, ayah) case final meaning?)
            EditionText(
              meaning.text,
              code: meaning.code,
              size: settings.transSize,
            ),
          const SizedBox(height: Gap.md),
        ],
        Text(
          ayahsName(context, words.surah, words.from, words.to),
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.of(context).gold),
        ),
      ],
    );
  }
}
