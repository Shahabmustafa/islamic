import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_icons.dart';
import '../../core/audio_controller.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/mushaf_layout.dart';
import '../../core/quran_repo.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import 'audio_bar.dart';
import 'ayah_actions.dart';

/// Opens the mushaf at an ayah, or at the page that was read last.
void openMushaf(BuildContext context, {(int, int)? at}) {
  Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => MushafScreen(at: at)));
}

/// The Quran page by page, with the 15 lines of the Madinah mushaf.
///
/// The page changes only when the reader swipes, picks a page, or listens on
/// from the page that is open. Nothing else may move it.
class MushafScreen extends StatefulWidget {
  const MushafScreen({super.key, this.at});

  /// Surah and ayah to open.
  final (int, int)? at;

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  late final QuranAudio _audio;
  MushafLayout? _layout;
  PageController? _pages;
  bool _failed = false;
  int _page = 1;

  /// Page of the ayah that was playing at the last change.
  int? _playingPage;

  @override
  void initState() {
    super.initState();
    _audio = context.read<QuranAudio>()..addListener(_followAudio);
    _load();
  }

  Future<void> _load() async {
    final settings = context.read<AppSettings>();
    try {
      final layout = await MushafLayout.load(context.read<QuranRepo>());
      if (!mounted) return;
      final at = widget.at;
      final page = at != null
          ? layout.pageOf(at.$1, at.$2)
          : settings.mushafPage ??
                layout.pageOf(settings.lastSurah ?? 1, settings.lastAyah ?? 1);
      setState(() {
        _layout = layout;
        _page = page.clamp(1, layout.pageCount);
        _pages = PageController(initialPage: _page - 1);
        _playingPage = _pageOfAudio(layout);
      });
      settings.setMushafPage(_page);
    } catch (e) {
      debugPrint('The mushaf could not be opened: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _audio.removeListener(_followAudio);
    _pages?.dispose();
    super.dispose();
  }

  int? _pageOfAudio(MushafLayout layout) {
    final s = _audio.surah, i = _audio.ayahIndex;
    return s == null || i == null ? null : layout.pageOf(s.number, i + 1);
  }

  void _followAudio() {
    final layout = _layout, pages = _pages;
    if (layout == null || pages == null) return;
    final now = _pageOfAudio(layout);
    if (now == null || now == _playingPage) return;
    // Someone who has turned to another page stays there.
    final following = _playingPage == _page;
    _playingPage = now;
    if (following && now == _page + 1 && pages.hasClients) {
      pages.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  void _onPage(int index) {
    setState(() => _page = index + 1);
    final settings = context.read<AppSettings>();
    settings.setMushafPage(_page);
    final (surah, ayah) = _layout!.firstAyah(_page);
    settings.setLastRead(surah.number, ayah.number);
  }

  Future<void> _pickPage() async {
    final layout = _layout!;
    final page = await showDialog<int>(
      context: context,
      builder: (_) => _PageDialog(count: layout.pageCount),
    );
    if (page != null && mounted) _pages?.jumpToPage(page - 1);
  }

  @override
  Widget build(BuildContext context) {
    final layout = _layout;
    if (layout == null) {
      return Scaffold(
        appBar: AppBar(titleSpacing: 0, title: const Text('Mushaf')),
        body: _failed
            ? const StateMessage(
                icon: AppIcons.menuBookOutlined,
                title: 'The mushaf could not be opened',
                message: 'You can still read every surah from the Quran tab.',
              )
            : Center(
                child: CircularProgressIndicator(
                  semanticsLabel: context.tr('Loading'),
                ),
              ),
      );
    }
    final audio = context.watch<QuranAudio>();
    final playing = audio.surah == null || audio.ayahIndex == null
        ? null
        : audio.surah!.ayahs[audio.ayahIndex!].global;
    final (surah, ayah) = layout.top(_page);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(surah.englishName),
        actions: [
          TextButton(onPressed: _pickPage, child: Text('Page $_page')),
          const SizedBox(width: Gap.md),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: audio.surah == null,
        child: Column(
          children: [
            Expanded(
              // A mushaf turns from right to left in every app language.
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: PageView.builder(
                  controller: _pages,
                  itemCount: layout.pageCount,
                  onPageChanged: _onPage,
                  itemBuilder: (_, i) => MushafPageView(
                    key: ValueKey(i),
                    lines: layout.page(i + 1),
                    number: i + 1,
                    playing: playing,
                    onAyah: (a) => showAyahActions(
                      context,
                      context.read<QuranRepo>().surahOf(a),
                      a,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Gap.page,
                vertical: Gap.xs,
              ),
              child: Text(
                'Juz ${ayah.juz}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AudioBar(addBottomInset: true),
    );
  }
}

/// One page. Everything is sized from the width, so that the longest line fits
/// and each line holds the same words as the printed page.
class MushafPageView extends StatelessWidget {
  const MushafPageView({
    super.key,
    required this.lines,
    required this.number,
    required this.playing,
    required this.onAyah,
  });

  final List<MushafLine> lines;
  final int number;

  /// Global number of the ayah being recited.
  final int? playing;
  final ValueChanged<Ayah> onAyah;

  /// Width of a full line at font size 1, in Amiri. Longer lines are set a
  /// little smaller. Checked by test/mushaf_test.dart.
  static const double lineWidth = 18;

  /// Leaves room for the marks above and below the letters.
  static const double minLineHeight = 2;
  static const double maxLineHeight = 2.7;
  static const double maxPageWidth = 640;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final width = math.min(box.maxWidth - 2 * Gap.page, maxPageWidth);
        final size = width / lineWidth;
        final line = ((box.maxHeight - 2 * Gap.sm) / MushafLayout.linesPerPage)
            .clamp(size * minLineHeight, size * maxLineHeight);
        return SingleChildScrollView(
          // The marks above the first line reach over its edge.
          padding: const EdgeInsets.symmetric(vertical: Gap.sm),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0, box.maxHeight - 2 * Gap.sm),
            ),
            child: Center(
              child: SizedBox(
                width: width,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final l in lines)
                      SizedBox(
                        height: line.toDouble(),
                        width: width,
                        child: switch (l) {
                          SurahTitleLine(:final surah) => Semantics(
                            header: true,
                            child: _Centered(
                              surah.arabicName,
                              size: size * 1.15,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          BismillahLine(:final text) => _Centered(
                            text,
                            size: size,
                          ),
                          TextLine(:final words) => _WordLine(
                            words: words,
                            size: size,
                            width: width,
                            playing: playing,
                            onAyah: onAyah,
                          ),
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered(this.text, {required this.size, this.color});

  final String text;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: ArabicText(text, size: size, color: color, height: 1.7),
    ),
  );
}

/// A line of words stretched to both margins, as in print.
class _WordLine extends StatelessWidget {
  const _WordLine({
    required this.words,
    required this.size,
    required this.width,
    required this.playing,
    required this.onAyah,
  });

  final List<MushafWord> words;
  final double size;
  final double width;
  final int? playing;
  final ValueChanged<Ayah> onAyah;

  /// Wider gaps than this look like holes; such a line is centred instead.
  static const double _widestGap = 1.1;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final spans = <InlineSpan>[];
    final ends = <int>[]; // text offset after each word
    var length = 0;
    void add(String text, TextStyle? style) {
      spans.add(TextSpan(text: text, style: style));
      length += text.length;
    }

    for (final (i, w) in words.indexed) {
      final mark = w.ayah.global == playing
          ? TextStyle(backgroundColor: colors.selectedRow)
          : null;
      add(w.text, mark);
      if (w.endsAyah) {
        add(
          '\u00A0\u06DD${arabicDigits(w.ayah.number)}',
          TextStyle(color: colors.gold, backgroundColor: mark?.backgroundColor),
        );
      }
      if (i < words.length - 1) add(' ', mark);
      ends.add(length);
    }

    TextPainter layout(double fontSize, double spacing) => TextPainter(
      text: TextSpan(
        style: ArabicText.style(
          context,
          size: fontSize,
          height: 1.7,
        ).copyWith(wordSpacing: spacing),
        children: spans,
      ),
      textDirection: TextDirection.rtl,
      locale: const Locale('ar'),
      // Right-aligned text without a width limit is laid out a second time in
      // its own rounded width, and may then lose its last word to a new line.
      textAlign: TextAlign.left,
    )..layout();

    var fontSize = size;
    var painter = layout(fontSize, 0);
    if (painter.width > width) {
      fontSize = size * width / painter.width;
      painter.dispose();
      painter = layout(fontSize, 0);
    }
    final free = width - painter.width;
    if (words.length > 1 && free > 0) {
      // Measured, because spaces that do not break a line may grow as well.
      final probe = layout(fontSize, 1);
      final perUnit = probe.width - painter.width;
      probe.dispose();
      final spacing = perUnit > 0 ? free / perUnit : 0.0;
      if (spacing <= size * _widestGap) {
        painter.dispose();
        painter = layout(fontSize, spacing);
      }
    }
    final offset = Offset((width - painter.width) / 2, 0);

    return Semantics(
      container: true,
      button: true,
      label: [for (final w in words) w.text].join(' '),
      textDirection: TextDirection.rtl,
      onTap: () => onAyah(words.first.ayah),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapUp: (d) {
          final at = painter
              .getPositionForOffset(
                Offset(d.localPosition.dx - offset.dx, painter.height / 2),
              )
              .offset;
          final i = ends.indexWhere((e) => at < e);
          HapticFeedback.selectionClick();
          onAyah(words[i < 0 ? words.length - 1 : i].ayah);
        },
        child: CustomPaint(
          key: const Key('mushaf line'),
          size: Size(width, double.infinity),
          painter: MushafLinePainter(painter, offset.dx),
        ),
      ),
    );
  }
}

class MushafLinePainter extends CustomPainter {
  const MushafLinePainter(this.text, this.dx);
  final TextPainter text;
  final double dx;

  @override
  void paint(Canvas canvas, Size size) =>
      text.paint(canvas, Offset(dx, (size.height - text.height) / 2));

  @override
  bool shouldRepaint(MushafLinePainter old) => old.text != text || old.dx != dx;
}

class _PageDialog extends StatefulWidget {
  const _PageDialog({required this.count});
  final int count;

  @override
  State<_PageDialog> createState() => _PageDialogState();
}

class _PageDialogState extends State<_PageDialog> {
  final _text = TextEditingController();
  bool _wrong = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _open() {
    final n = int.tryParse(_text.text.trim());
    if (n == null || n < 1 || n > widget.count) {
      setState(() => _wrong = true);
      return;
    }
    Navigator.pop(context, n);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Go to page'),
    content: TextField(
      controller: _text,
      autofocus: true,
      keyboardType: TextInputType.number,
      inputFormatters: [LengthLimitingTextInputFormatter(3)],
      onSubmitted: (_) => _open(),
      decoration: InputDecoration(
        hintText: '1–${widget.count}',
        errorText: _wrong
            ? context.tr('Enter a page from 1 to ${widget.count}')
            : null,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      TextButton(onPressed: _open, child: const Text('Open')),
    ],
  );
}
