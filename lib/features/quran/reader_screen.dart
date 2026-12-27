import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../core/audio_controller.dart';
import '../../core/quran_repo.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/reciters.dart';
import 'audio_bar.dart';
import 'now_playing_screen.dart';
import 'reciter_avatar.dart';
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
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '${s.englishName} • Ayah ${a.number}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
            ListTile(
              leading: const AppIcon(AppIcons.playArrowRounded),
              title: const Text('Play from this ayah'),
              onTap: () {
                Navigator.pop(ctx);
                _audio.play(s, a.number - 1, reciterById(settings.reciterId));
              },
            ),
            ListTile(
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
    final p = context.pal;
    final playingHere = audio.surah?.number == s.number;
    final translation = settings.translationView;
    final initial = (widget.startAyah ?? 0).clamp(0, s.ayahs.length);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(s.englishName),
        actions: [
          IconButton(
            icon: AppIcon(AppIcons.textFields, color: p.ink),
            tooltip: context.tr('Display settings'),
            onPressed: _showTextSettings,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(46),
          child: Align(
            alignment: Alignment.centerLeft,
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
        padding: const EdgeInsets.only(bottom: 32),
        itemBuilder: (context, i) {
          if (i == 0) return _SurahHeader(surah: s);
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
          ? const AudioBar(openOnTap: false)
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: FilledButton.icon(
                  onPressed: () => _audio.play(
                    s,
                    ((widget.startAyah ?? 1) - 1).clamp(0, s.ayahs.length - 1),
                    reciterById(settings.reciterId),
                  ),
                  icon: ReciterAvatar(reciterById(settings.reciterId), size: 34),
                  label: Text(
                    'Listen • ${reciterById(settings.reciterId).name}',
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ),
            ),
    );
  }
}

class _SurahHeader extends StatelessWidget {
  const _SurahHeader({required this.surah});
  final Surah surah;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 8),
      child: Column(
        children: [
          Text(
            surah.arabicName,
            style: TextStyle(
              fontFamily: kArabicFont,
              fontSize: 44,
              height: 1.5,
              color: p.accent,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${surah.meaning}  ·  ${surah.meccan ? 'Meccan' : 'Medinan'}  ·  ${surah.ayahs.length} ayahs'
                .toUpperCase(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w700,
              color: p.muted,
            ),
          ),
          const Ornament(padding: EdgeInsets.symmetric(vertical: 16)),
          if (surah.hasBismillah)
            Text(
              'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
              style: TextStyle(
                fontFamily: kArabicFont,
                fontSize: 30,
                height: 1.9,
                color: p.ink,
              ),
            ),
        ],
      ),
    );
  }
}

String _marker(int n) => ' \uFD3F${arabicDigits(n)}\uFD3E ';

class _ArabicAyah extends StatefulWidget {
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
  State<_ArabicAyah> createState() => _ArabicAyahState();
}

class _ArabicAyahState extends State<_ArabicAyah> {
  late final TapGestureRecognizer _rec = TapGestureRecognizer()
    ..onTap = () => widget.onTap();

  @override
  void dispose() {
    _rec.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: widget.highlighted
            ? cs.primary.withValues(alpha: 0.14)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text.rich(
        TextSpan(
          recognizer: _rec,
          children: [
            TextSpan(text: widget.ayah.arabic),
            TextSpan(
              text: _marker(widget.ayah.number),
              style: TextStyle(
                color: context.pal.gold,
                fontSize: widget.size * 0.8,
              ),
            ),
            if (widget.bookmarked)
              const WidgetSpan(
                child: AppIcon(AppIcons.bookmark, size: 16, color: Brand.gold),
              ),
          ],
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontFamily: kArabicFont,
          fontSize: widget.size,
          height: 2.15,
          color: cs.onSurface,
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
    final p = context.pal;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 24, 18),
        decoration: BoxDecoration(
          color: highlighted
              ? p.accent.withValues(alpha: p.dark ? 0.14 : 0.08)
              : null,
          border: Border(
            bottom: BorderSide(color: p.line),
            left: BorderSide(
              color: highlighted ? p.accent : Colors.transparent,
              width: 4,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                NumberMark(ayah.number, size: 32),
                const Spacer(),
                if (bookmarked)
                  AppIcon(AppIcons.bookmark, size: 18, color: p.gold),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              ayah.arabic,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: kArabicFont,
                fontSize: settings.arabicSize,
                height: 2.1,
                color: p.ink,
              ),
            ),
            if (settings.showUrdu) ...[
              const SizedBox(height: 10),
              Text(
                ayah.urdu,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: kUrduFont,
                  fontSize: settings.transSize,
                  height: 2.3,
                  color: p.ink.withValues(alpha: 0.88),
                ),
              ),
            ],
            if (settings.showEnglish) ...[
              const SizedBox(height: 10),
              Text(
                ayah.english,
                style: TextStyle(
                  fontFamily: kSerif,
                  fontSize: settings.transSize + 1,
                  height: 1.45,
                  color: p.muted,
                ),
              ),
            ],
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
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Display & recitation',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            const Text('Arabic text size'),
            Slider(
              value: s.arabicSize,
              min: 22,
              max: 48,
              divisions: 13,
              label: s.arabicSize.round().toString(),
              onChanged: s.setArabicSize,
            ),
            const Text('Translation text size'),
            Slider(
              value: s.transSize,
              min: 13,
              max: 26,
              divisions: 13,
              label: s.transSize.round().toString(),
              onChanged: s.setTransSize,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Urdu translation (Fateh Muhammad Jalandhry)'),
              value: s.showUrdu,
              onChanged: s.setShowUrdu,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('English translation (Sahih International)'),
              value: s.showEnglish,
              onChanged: s.setShowEnglish,
            ),
            const SizedBox(height: 8),
            const Text('Reciter'),
            const SizedBox(height: 6),
            Row1(
              onTap: () => showReciterPicker(context),
              leading: ReciterAvatar(reciterById(s.reciterId), size: 44),
              title: Text(
                reciterById(s.reciterId).name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(reciterById(s.reciterId).arabic),
              trailing: const Chev(),
            ),
          ],
        ),
      ),
    );
  }
}
