import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../core/audio_controller.dart';
import '../../core/quran_repo.dart';
import '../../core/settings.dart';
import '../../core/format.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../core/ui/quran_text.dart';
import '../../data/reciters.dart';
import 'audio_bar.dart';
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
    _lastAudioIndex = i;
    if (_scroll.isAttached) {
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

  void _showAyahActions(Ayah a) {
    final settings = context.read<AppSettings>();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeader('${s.englishName} • Ayah ${a.number}'),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: Gap.page),
              leading: const AppIcon(AppIcons.playArrowRounded),
              title: const Text('Play from this ayah'),
              onTap: () {
                Navigator.pop(ctx);
                _audio.play(s, a.number - 1, reciterById(settings.reciterId));
              },
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: Gap.page),
              leading: AppIcon(
                settings.isBookmarked(s.number, a.number)
                    ? AppIcons.bookmarkRemove
                    : AppIcons.bookmarkAddOutlined,
              ),
              title: Text(
                settings.isBookmarked(s.number, a.number)
                    ? 'Remove bookmark'
                    : 'Bookmark',
              ),
              onTap: () {
                Navigator.pop(ctx);
                settings.toggleBookmark(s.number, a.number);
              },
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: Gap.page),
              leading: const AppIcon(AppIcons.copy),
              title: const Text('Copy ayah with translation'),
              onTap: () {
                Navigator.pop(ctx);
                Clipboard.setData(
                  ClipboardData(
                    text:
                        '${a.arabic}\n\n${L10n.isUr ? a.urdu : a.english}\n\n— Quran ${s.number}:${a.number} (${s.englishName})',
                  ),
                );
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Copied')));
              },
            ),
          ],
        ),
      ),
    );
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
    final translation = settings.translationView;
    final initial = (widget.startAyah ?? 0).clamp(0, s.ayahs.length);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(s.englishName),
        actions: [
          IconButton(
            icon: const AppIcon(AppIcons.textFields),
            tooltip: context.tr('Display settings'),
            onPressed: _showTextSettings,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kTouchTarget + 1),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextTabs(
              labels: const ['Arabic', 'Translation'],
              index: translation ? 1 : 0,
              onChanged: (i) => settings.setTranslationView(i == 1),
            ),
          ),
        ),
      ),
      body: ScrollablePositionedList.builder(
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
            );
          }
          final a = s.ayahs[i - 1];
          final isPlaying = playingHere && audio.ayahIndex == i - 1;
          if (translation) {
            return _TranslationAyah(
              ayah: a,
              settings: settings,
              highlighted: isPlaying,
              bookmarked: settings.isBookmarked(s.number, a.number),
              onTap: () => _showAyahActions(a),
            );
          }
          return _ArabicAyah(
            ayah: a,
            size: settings.arabicSize,
            highlighted: isPlaying,
            bookmarked: settings.isBookmarked(s.number, a.number),
            onTap: () => _showAyahActions(a),
          );
        },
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
                    'Listen, ${reciterById(settings.reciterId).name}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
    );
  }
}

class _SurahHeader extends StatelessWidget {
  const _SurahHeader({
    required this.surah,
    required this.bismillah,
    required this.size,
  });
  final Surah surah;
  final String bismillah;
  final double size;

  @override
  Widget build(BuildContext context) {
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
            ArabicText(
              bismillah,
              size: size,
              isQuran: true,
              textAlign: TextAlign.center,
            ),
          const SizedBox(height: Gap.sm),
          const Divider(),
        ],
      ),
    );
  }
}

String _marker(int n) => ' \uFD3F${arabicDigits(n)}\uFD3E ';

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
    required this.ayah,
    required this.settings,
    required this.highlighted,
    required this.bookmarked,
    required this.onTap,
  });
  final Ayah ayah;
  final AppSettings settings;
  final bool highlighted;
  final bool bookmarked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final scheme = Theme.of(context).colorScheme;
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
                  if (settings.showUrdu) ...[
                    const SizedBox(height: Gap.md),
                    UrduText(ayah.urdu, size: settings.transSize),
                  ],
                  if (settings.showEnglish) ...[
                    const SizedBox(height: Gap.md),
                    Text(
                      ayah.english,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontSize: settings.transSize,
                        height: 1.5,
                        color: scheme.onSurface,
                      ),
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
              title: 'Urdu translation',
              subtitle: 'Fateh Muhammad Jalandhry',
              trailing: Switch(value: s.showUrdu, onChanged: s.setShowUrdu),
              onTap: () => s.setShowUrdu(!s.showUrdu),
            ),
            AppRow(
              horizontalPadding: Gap.page,
              title: 'English translation',
              subtitle: 'Sahih International',
              trailing: Switch(
                value: s.showEnglish,
                onChanged: s.setShowEnglish,
              ),
              onTap: () => s.setShowEnglish(!s.showEnglish),
            ),
            AppRow(
              horizontalPadding: Gap.page,
              title: 'Reciter',
              subtitle: reciter.name,
              onTap: () => showReciterPicker(context),
            ),
          ],
        ),
      ),
    );
  }
}
