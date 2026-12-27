import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/l10n.dart';
import '../../core/quran_repo.dart';
import '../../core/quran_texts.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/quran_editions.dart';
import 'edition_text.dart';

/// Tafseer of one ayah, with the ayah and its translation above it.
class TafseerScreen extends StatefulWidget {
  const TafseerScreen({super.key, required this.surah, required this.ayah});

  final Surah surah;
  final int ayah;

  @override
  State<TafseerScreen> createState() => _TafseerScreenState();
}

class _TafseerScreenState extends State<TafseerScreen> {
  final _scroll = ScrollController();
  late int _ayah = widget.ayah;

  Surah get s => widget.surah;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _go(int ayah) {
    setState(() => _ayah = ayah);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final texts = context.watch<QuranTexts>();
    final edition = tafseerByKey(settings.tafseerKey);
    texts.ensure(edition, s.number);
    final a = s.ayahs[_ayah - 1];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: const Text('Tafseer'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kTouchTarget + 1),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextTabs(
              labels: [for (final e in tafseerEditions) e.language],
              index: tafseerEditions.indexOf(edition),
              onChanged: (i) => settings.setTafseer(tafseerEditions[i].key),
            ),
          ),
        ),
      ),
      body: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(Gap.page, Gap.lg, Gap.page, Gap.xl),
        children: [
          ArabicText(a.arabic, size: settings.arabicSize, isQuran: true),
          const SizedBox(height: Gap.sm),
          if (L10n.isUr)
            UrduText(
              a.urdu,
              size: settings.transSize,
              color: AppColors.of(context).muted,
            )
          else
            Text(
              a.english,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontSize: settings.transSize,
                height: 1.5,
                color: AppColors.of(context).muted,
              ),
            ),
          const SizedBox(height: Gap.lg),
          const Divider(),
          const SizedBox(height: Gap.lg),
          ..._tafseer(context, settings, texts, edition),
        ],
      ),
      bottomNavigationBar: _AyahSteps(surah: s, ayah: _ayah, onChanged: _go),
    );
  }

  List<Widget> _tafseer(
    BuildContext context,
    AppSettings settings,
    QuranTexts texts,
    QuranEdition edition,
  ) {
    final style = Theme.of(context).textTheme;
    final loaded = texts.text(edition, s.number);
    if (loaded != null) {
      final text = loaded.of(edition, _ayah);
      return [
        if (text.isEmpty)
          Text('This tafseer has no note on this ayah.', style: style.bodyLarge)
        else
          // One widget for each paragraph keeps long notes quick to lay out.
          for (final p in text.split('\n'))
            if (p.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: EditionText(
                  p,
                  code: edition.languageCode,
                  size: settings.transSize,
                ),
              ),
        const SizedBox(height: Gap.md),
        EditionSource(edition, version: loaded.version),
      ];
    }
    if (texts.failed(edition, s.number)) {
      return [
        Text(
          'Could not load the tafseer',
          style: style.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: Gap.xs),
        Text(
          'It needs internet the first time. After that it stays on your phone.',
          style: style.bodyMedium,
        ),
        const SizedBox(height: Gap.lg),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton(
            onPressed: () => texts.retry(edition, s.number),
            child: const Text('Try again'),
          ),
        ),
      ];
    }
    return [
      Center(
        child: Padding(
          padding: const EdgeInsets.all(Gap.xl),
          child: CircularProgressIndicator(
            semanticsLabel: context.tr('Loading tafseer'),
          ),
        ),
      ),
    ];
  }
}

/// Previous and next ayah, with the current one between them.
class _AyahSteps extends StatelessWidget {
  const _AyahSteps({
    required this.surah,
    required this.ayah,
    required this.onChanged,
  });

  final Surah surah;
  final int ayah;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.of(context).hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.sm, vertical: 4),
          child: Row(
            children: [
              IconButton(
                tooltip: context.tr('Previous ayah'),
                constraints: const BoxConstraints.tightFor(
                  width: kTouchTarget,
                  height: kTouchTarget,
                ),
                onPressed: ayah > 1 ? () => onChanged(ayah - 1) : null,
                icon: AppIcon(chevStart(context)),
              ),
              Expanded(
                child: Text(
                  '${surah.englishName}, ayah $ayah',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              IconButton(
                tooltip: context.tr('Next ayah'),
                constraints: const BoxConstraints.tightFor(
                  width: kTouchTarget,
                  height: kTouchTarget,
                ),
                onPressed: ayah < surah.ayahs.length
                    ? () => onChanged(ayah + 1)
                    : null,
                icon: AppIcon(chevEnd(context)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
