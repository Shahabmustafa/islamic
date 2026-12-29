import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../core/audio_controller.dart';
import '../../core/quran_repo.dart';
import '../../core/quran_texts.dart';
import '../../core/settings.dart';
import '../../core/format.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../core/ui/quran_text.dart';
import '../../data/reciters.dart';
import '../../data/quran_editions.dart';
import 'audio_bar.dart';
import 'ayah_actions.dart';
import 'ayah_meaning.dart';
import 'edition_text.dart';
import 'editions_screen.dart';
import 'mushaf_screen.dart';
import 'now_playing_screen.dart';
import '../../core/app_icon.dart';
import '../../core/app_icons.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, required this.surah, this.startAyah});
  final Surah surah;
  final int? startAyah;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final _scroll = ItemScrollController();
  final _positions = ItemPositionsListener.create();
  int? _lastSaved;
  int? _lastAudioIndex;
  late final QuranAudio _audio;

  Surah get s => widget.surah;

  @override
  void initState() {
    super.initState();
    _audio = context.read<QuranAudio>();
    if (_audio.surah?.number == s.number) _lastAudioIndex = _audio.ayahIndex;
    _audio.addListener(_followAudio);
    _positions.itemPositions.addListener(_saveProgress);
  }

  @override
  void dispose() {
    _audio.removeListener(_followAudio);
    _positions.itemPositions.removeListener(_saveProgress);
    super.dispose();
  }

  void _followAudio() {
    if (_audio.surah?.number != s.number) return;
    final i = _audio.ayahIndex;
    if (i == null || i == _lastAudioIndex) return;
    final before = _lastAudioIndex;
    _lastAudioIndex = i;
    // Someone who has scrolled away from the recitation stays where they are.
    final following =
        before == null ||
        _positions.itemPositions.value.any(
          (p) => p.index == before + 1 || p.index == i + 1,
        );
    if (following && _scroll.isAttached) {
      _scroll.scrollTo(
        index: i + 1,
        alignment: 0.12,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    }
  }

  void _saveProgress() {
    final pos = _positions.itemPositions.value
        .where((p) => p.itemTrailingEdge > 0.05)
        .toList();
    if (pos.isEmpty) return;
    pos.sort((a, b) => a.index.compareTo(b.index));
    final ayah = pos.first.index.clamp(1, s.ayahs.length);
    if (ayah == _lastSaved) return;
    _lastSaved = ayah;
    context.read<AppSettings>().setLastRead(s.number, ayah);
  }

  void _showTextSettings() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _ReaderSettingsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final audio = context.watch<QuranAudio>();
    final playingHere = audio.surah?.number == s.number;
    // Arabic readers need no translation, so there is nothing to switch to.
    final hasTranslation = settings.lang != AppLang.ar;
    final translation = hasTranslation && settings.translationView;
    // Null where the translation is part of the app.
    final edition = translation ? editionForLanguage(settings.lang.code) : null;
    if (edition != null) context.read<QuranTexts>().ensure(edition, s.number);
    final initial = (widget.startAyah ?? 0).clamp(0, s.ayahs.length);

    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(s.englishName),
        actions: [
          AppIconButton(
            icon: AppIcons.menuBookOutlined,
            tooltip: 'Mushaf page',
            onPressed: () => openMushaf(
              context,
              at: (s.number, _lastSaved ?? widget.startAyah ?? 1),
            ),
          ),
          AppIconButton(
            icon: AppIcons.textFields,
            tooltip: 'Display settings',
            onPressed: _showTextSettings,
          ),
          const SizedBox(width: Gap.lg),
        ],
        bottom: hasTranslation
            ? PreferredSize(
                preferredSize: const Size.fromHeight(kTouchTarget + 1),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextTabs(
                    labels: const ['Arabic', 'Translation'],
                    index: translation ? 1 : 0,
                    onChanged: (i) => settings.setTranslationView(i == 1),
                  ),
                ),
              )
            : null,
      ),
      body: Column(
        children: [
          if (edition != null)
            _EditionStatus(edition: edition, surah: s.number),
          Expanded(
            child: _ayahs(settings, audio, translation, edition, initial),
          ),
        ],
      ),
      bottomNavigationBar: playingHere
          ? const AudioBar(addBottomInset: true)
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Gap.page,
                  vertical: Gap.sm,
                ),
                child: FilledButton.icon(
                  onPressed: () => _audio.play(
                    s,
                    ((widget.startAyah ?? 1) - 1).clamp(0, s.ayahs.length - 1),
                    reciterById(settings.reciterId),
                  ),
                  icon: const AppIcon(AppIcons.playArrowRounded, size: 22),
                  label: Text(
                    'Listen, ${reciterById(settings.reciterId).label(L10n.lang)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
    );
  }

  Widget _ayahs(
    AppSettings settings,
    QuranAudio audio,
    bool translation,
    QuranEdition? edition,
    int initial,
  ) => ScrollablePositionedList.builder(
    itemScrollController: _scroll,
    itemPositionsListener: _positions,
    initialScrollIndex: initial,
    itemCount: s.ayahs.length + 1,
    padding: const EdgeInsets.only(bottom: Gap.xl),
    itemBuilder: (context, i) {
      if (i == 0) {
        return _SurahHeader(
          surah: s,
          bismillah: context.read<QuranRepo>().bismillah,
          size: settings.arabicSize,
          edition: edition,
        );
      }
      final a = s.ayahs[i - 1];
      final isPlaying =
          audio.surah?.number == s.number && audio.ayahIndex == i - 1;
      if (translation) {
        return _TranslationAyah(
          surah: s.number,
          ayah: a,
          edition: edition,
          settings: settings,
          highlighted: isPlaying,
          bookmarked: settings.isBookmarked(s.number, a.number),
          onTap: () => showAyahActions(context, s, a),
        );
      }
      return _ArabicAyah(
        ayah: a,
        size: settings.arabicSize,
        highlighted: isPlaying,
        bookmarked: settings.isBookmarked(s.number, a.number),
        onTap: () => showAyahActions(context, s, a),
      );
    },
  );
}

class _SurahHeader extends StatelessWidget {
  const _SurahHeader({
    required this.surah,
    required this.bismillah,
    required this.size,
    required this.edition,
  });
  final Surah surah;
  final String bismillah;
  final double size;
  final QuranEdition? edition;

  @override
  Widget build(BuildContext context) {
    final loaded = edition == null
        ? null
        : context.watch<QuranTexts>().text(edition!, surah.number);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.lg, Gap.page, 0),
      child: Column(
        children: [
          Text(
            '${surah.meaning}. ${surah.meccan ? 'Meccan' : 'Medinan'}, ${surah.ayahs.length} ayahs',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (surah.hasBismillah)
            // Stays on one line, however large the text is.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: ArabicText(
                bismillah,
                size: size,
                isQuran: true,
                textAlign: TextAlign.center,
              ),
            ),
          if (loaded != null)
            Padding(
              padding: const EdgeInsets.only(top: Gap.xs),
              child: EditionSource(edition!, version: loaded.version),
            ),
          const SizedBox(height: Gap.sm),
          const Divider(),
        ],
      ),
    );
  }
}

/// The no-break space keeps the number on the line of the last word.
String _marker(int n) => '\u00A0\uFD3F${arabicDigits(n)}\uFD3E ';

class _ArabicAyah extends StatelessWidget {
  const _ArabicAyah({
    required this.ayah,
    required this.size,
    required this.highlighted,
    required this.bookmarked,
    required this.onTap,
  });
  final Ayah ayah;
  final double size;
  final bool highlighted;
  final bool bookmarked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Material(
      color: highlighted ? colors.selectedRow : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Gap.page,
            vertical: Gap.xs,
          ),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: QuranText.forDisplay(ayah.arabic)),
                TextSpan(
                  text: _marker(ayah.number),
                  style: TextStyle(color: colors.gold, fontSize: size * 0.8),
                ),
                if (bookmarked)
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: AppIcon(
                      AppIcons.bookmark,
                      size: 18,
                      color: colors.gold,
                    ),
                  ),
              ],
            ),
            textAlign: TextAlign.start,
            textDirection: TextDirection.rtl,
            style: ArabicText.style(context, size: size),
          ),
        ),
      ),
    );
  }
}

class _TranslationAyah extends StatelessWidget {
  const _TranslationAyah({
    required this.surah,
    required this.ayah,
    required this.edition,
    required this.settings,
    required this.highlighted,
    required this.bookmarked,
    required this.onTap,
  });
  final int surah;
  final Ayah ayah;
  final QuranEdition? edition;
  final AppSettings settings;
  final bool highlighted;
  final bool bookmarked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final texts = context.watch<QuranTexts>();
    final loaded = edition == null ? null : texts.text(edition!, surah);
    // Only the Arabic while the translation loads, so that no other language
    // flashes up. When it cannot be loaded the English one is shown.
    final waiting =
        edition != null && loaded == null && !texts.failed(edition!, surah);
    final meaning = waiting ? null : ayahMeaning(texts, surah, ayah);
    final notes = loaded?.footnotes[ayah.number - 1] ?? '';
    return Material(
      color: highlighted ? colors.selectedRow : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Gap.page,
                vertical: Gap.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      NumberMark(ayah.number, size: 32),
                      const Spacer(),
                      if (bookmarked)
                        AppIcon(
                          AppIcons.bookmark,
                          size: 18,
                          color: colors.gold,
                        ),
                    ],
                  ),
                  ArabicText(
                    ayah.arabic,
                    size: settings.arabicSize,
                    isQuran: true,
                  ),
                  if (meaning != null) ...[
                    const SizedBox(height: Gap.md),
                    EditionText(
                      meaning.text,
                      code: meaning.code,
                      size: settings.transSize,
                    ),
                  ],
                  if (notes.isNotEmpty) ...[
                    const SizedBox(height: Gap.xs),
                    EditionText(
                      notes,
                      code: edition!.languageCode,
                      size: settings.transSize - 3,
                    ),
                  ],
                ],
              ),
            ),
            const Divider(),
          ],
        ),
      ),
    );
  }
}

/// Loading or failed state of the translation. Takes no space once the
/// text is there; its source is then named at the top of the surah.
class _EditionStatus extends StatelessWidget {
  const _EditionStatus({required this.edition, required this.surah});
  final QuranEdition edition;
  final int surah;

  @override
  Widget build(BuildContext context) {
    final texts = context.watch<QuranTexts>();
    if (texts.text(edition, surah) != null) return const SizedBox.shrink();
    final failed = texts.failed(edition, surah);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.page),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${edition.language}: ${failed ? 'needs internet to load' : 'loading'}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          SizedBox(
            height: kTouchTarget,
            child: failed
                ? SmallButton(
                    label: 'Try again',
                    onPressed: () => texts.retry(edition, surah),
                  )
                : const Center(
                    child: SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ReaderSettingsSheet extends StatelessWidget {
  const _ReaderSettingsSheet();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final reciter = reciterById(s.reciterId);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: Gap.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHeader('Display & recitation'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.page),
              child: Column(
                children: [
                  FontSizeSlider(
                    label: 'Arabic text size',
                    value: s.arabicSize,
                    min: 22,
                    max: 48,
                    onChanged: s.setArabicSize,
                  ),
                  FontSizeSlider(
                    label: 'Translation text size',
                    value: s.transSize,
                    min: 13,
                    max: 26,
                    onChanged: s.setTransSize,
                  ),
                ],
              ),
            ),
            AppRow(
              horizontalPadding: Gap.page,
              title: 'Translations and tafseer',
              subtitle: 'Read without internet',
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const EditionsScreen())),
            ),
            AppRow(
              horizontalPadding: Gap.page,
              title: 'Reciter',
              subtitle: reciter.label(L10n.lang),
              onTap: () => showReciterPicker(context),
            ),
          ],
        ),
      ),
    );
  }
}
