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
import 'mushaf_ornament.dart';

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
        appBar: AppBar(title: const ScreenTitle('Mushaf')),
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
    final (surah, _) = layout.top(_page);
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(surah.englishName),
        actions: [
          SmallButton(
            label: 'Page $_page',
            opensMenu: true,
            onPressed: _pickPage,
          ),
          const SizedBox(width: Gap.page),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: audio.surah == null,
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
              top: layout.top(i + 1),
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
      bottomNavigationBar: const AudioBar(addBottomInset: true),
    );
  }
}

/// One page, set like print: surah and juz above a patterned border, the text
/// inside it and the page number on its lower edge.
///
/// Everything is sized from the width, so that the longest line fits and each
/// line holds the same words as the printed page.
class MushafPageView extends StatelessWidget {
  const MushafPageView({
    super.key,
    required this.lines,
    required this.top,
    required this.number,
    required this.playing,
    required this.onAyah,
  });

  final List<MushafLine> lines;

  /// Surah and ayah of the first word on the page.
  final (Surah, Ayah) top;
  final int number;

  /// Global number of the ayah being recited.
  final int? playing;
  final ValueChanged<Ayah> onAyah;

  /// Width of a full line at font size 1, in Amiri. Longer lines are set a
  /// little smaller. Checked by test/mushaf_test.dart.
  static const double lineWidth = 18;

  /// Row height at font size 1. At [_rowHeight] the letters and marks of
  /// nearly every line stay between their two ruled lines; the highest waqf
  /// signs need most of it. Below [_minRowHeight] they would look as if they
  /// belonged to the line above, so the page scrolls instead.
  static const double _rowHeight = 2.55;
  static const double _minRowHeight = 2.3;
  static const double _maxRowHeight = 3;

  /// The text may get this much smaller so that the page fits the screen.
  static const double _smallest = 0.88;

  static const double maxPageWidth = 640;

  /// The border lies in the page margin, so the text keeps its full width.
  static const double _borderInset = Gap.xs;
  static const double _borderToText =
      Gap.page - _borderInset - MushafOrnament.band;

  static const double _headHeight = 28;

  /// Height of the page without its lines.
  static const double _fixedHeight =
      _headHeight +
      2 * (MushafOrnament.band + MushafOrnament.fineRuleInset) +
      MushafOrnament.number / 2 +
      Gap.xs;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final width = math.min(box.maxWidth - 2 * Gap.page, maxPageWidth);
        final full = width / lineWidth;
        final row = (box.maxHeight - _fixedHeight) / MushafLayout.linesPerPage;
        var size = (row / _rowHeight).clamp(full * _smallest, full).toDouble();
        var line = math.min(row, size * _maxRowHeight);
        if (line < size * _minRowHeight) {
          size = full;
          line = full * _rowHeight;
        }
        final height = math.max(
          box.maxHeight,
          _fixedHeight + line * MushafLayout.linesPerPage,
        );
        return SingleChildScrollView(
          child: Center(
            child: SizedBox(
              width: width + 2 * (Gap.page - _borderInset),
              height: height,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _head(context),
                  Expanded(
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Positioned.fill(
                          bottom: MushafOrnament.number / 2,
                          child: CustomPaint(
                            painter: MushafFramePainter(
                              OrnamentColors.of(context),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: MushafOrnament.band + _borderToText,
                                vertical:
                                    MushafOrnament.band +
                                    MushafOrnament.fineRuleInset,
                              ),
                              child: _text(context, size, line, width),
                            ),
                          ),
                        ),
                        // The app bar already reads out the page number.
                        ExcludeSemantics(
                          child: MushafPageNumber(arabicDigits(number)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Gap.xs),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Surah on the right and juz on the left, as printed.
  Widget _head(BuildContext context) {
    final (surah, ayah) = top;
    final color = Theme.of(context).colorScheme.primary;
    return Semantics(
      label: context.tr('Juz ${ayah.juz}'),
      excludeSemantics: true,
      child: SizedBox(
        height: _headHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
          child: Row(
            textDirection: TextDirection.rtl,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              MushafLabel(surah.arabicName, size: 15, color: color),
              MushafLabel(
                'الجزء ${arabicDigits(ayah.juz)}',
                size: 15,
                color: color,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _text(BuildContext context, double size, double line, double width) {
    Widget row(MushafLine l, [double stretch = 1]) => SizedBox(
      height: line * stretch,
      width: width,
      child: switch (l) {
        SurahTitleLine(:final surah) => Padding(
          padding: const EdgeInsets.symmetric(vertical: Gap.xs / 2),
          child: _title(surah, size),
        ),
        BismillahLine(:final text) => MushafLabel(text, size: size),
        TextLine(:final words) => _WordLine(
          words: words,
          size: size,
          width: width,
          playing: playing,
          onAyah: onAyah,
        ),
      },
    );

    // The two opening pages hold 8 lines. In print they are the most richly
    // decorated ones, with a panel above and below the text.
    if (lines case [
      SurahTitleLine(:final surah),
      ...final rest,
    ] when lines.length < MushafLayout.linesPerPage) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: Gap.sm),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              height: line * 1.6,
              width: width,
              child: _title(surah, size),
            ),
            _ruled(context, rest, line * 1.2, [
              for (final l in rest) row(l, 1.2),
            ]),
            ExcludeSemantics(
              child: SizedBox(
                height: line * 1.6,
                width: width,
                child: MushafPanel(
                  'آياتها ${arabicDigits(surah.ayahs.length)}',
                  size: size * 1.15,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Center(
      child: _ruled(context, lines, line, [for (final l in lines) row(l)]),
    );
  }

  /// Rows with a line under each of them. A surah panel has its own edges, so
  /// it needs no line above or below it.
  Widget _ruled(
    BuildContext context,
    List<MushafLine> lines,
    double rowHeight,
    List<Widget> rows,
  ) => CustomPaint(
    painter: MushafRulesPainter(
      color: AppColors.of(context).controlBorder,
      rowHeight: rowHeight,
      overhang: _borderToText - MushafOrnament.fineRuleInset,
      ruled: [
        for (final (i, l) in lines.indexed)
          l is! SurahTitleLine &&
              (i == lines.length - 1 || lines[i + 1] is! SurahTitleLine),
      ],
    ),
    child: Column(mainAxisSize: MainAxisSize.min, children: rows),
  );

  Widget _title(Surah surah, double size) => Semantics(
    header: true,
    child: MushafPanel(surah.arabicName, size: size * 1.15),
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
  /// Measured in the full font size of the page.
  static const double _widestGap = 1.4;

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
      if (spacing <= width / MushafPageView.lineWidth * _widestGap) {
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

  /// Marks reach further above the letters than below them, so the text stands
  /// a little under the middle of its row.
  static const double _center = 0.6;

  @override
  void paint(Canvas canvas, Size size) =>
      text.paint(canvas, Offset(dx, size.height * _center - text.height / 2));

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
