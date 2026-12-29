import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/hadith_repo.dart';
import '../../core/l10n.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/hadith_books.dart';
import '../quran/edition_text.dart';
import 'hadith_list.dart';

/// One hadith with its translation, source, grade, explanation and lessons.
class HadithScreen extends StatefulWidget {
  const HadithScreen({super.key, required this.hadiths, required this.index});

  /// The list it was opened from; the arrows go through it.
  final List<Hadith> hadiths;
  final int index;

  @override
  State<HadithScreen> createState() => _HadithScreenState();
}

class _HadithScreenState extends State<HadithScreen> {
  final _scroll = ScrollController();
  late int _index = widget.index;

  Hadith get _hadith => widget.hadiths[_index];

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _go(int index) {
    setState(() => _index = index);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Uri _page(String code) =>
      Uri.parse('https://hadeethenc.com/$code/browse/hadith/${_hadith.id}');

  void _copy(String code) {
    final h = _hadith;
    Clipboard.setData(
      ClipboardData(
        text: [
          h.arabic,
          if (code != 'ar') h.text,
          [
            if (!h.books.containsKey(HadithBook.others))
              hadithBookNames(context, h),
            h.attribution,
            h.grade,
          ].join('\n'),
          '${_page(code)}',
        ].join('\n\n'),
      ),
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Copied')));
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final code = settings.hadithLang.code;
    final colors = AppColors.of(context);
    final style = Theme.of(context).textTheme;
    final h = _hadith;
    final last = widget.hadiths.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: const ScreenTitle('Hadith'),
        actions: [
          IconButton(
            tooltip: context.tr('Copy'),
            constraints: const BoxConstraints.tightFor(
              width: kTouchTarget,
              height: kTouchTarget,
            ),
            onPressed: () => _copy(code),
            icon: AppIcon(AppIcons.copy, color: colors.muted),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, Gap.xl),
        children: [
          ..._paragraphs(
            h.arabic,
            (p) => ArabicText(p, size: settings.arabicSize),
          ),
          if (code != 'ar')
            ..._paragraphs(
              h.text,
              (p) => EditionText(p, code: code, size: settings.transSize),
            ),
          if (!h.books.containsKey(HadithBook.others))
            Text(
              hadithBookNames(context, h),
              style: style.bodyMedium?.copyWith(color: colors.gold),
            ),
          EditionText(
            h.attribution,
            code: _codeOf(h.attribution, code),
            size: 15,
            color: colors.gold,
          ),
          const SectionTitle('Grade'),
          EditionText(
            h.grade,
            code: _codeOf(h.grade, code),
            size: settings.transSize,
          ),
          if (h.explanation.isNotEmpty) ...[
            const SectionTitle('Explanation'),
            ..._paragraphs(
              h.explanation,
              (p) => EditionText(p, code: code, size: settings.transSize),
            ),
          ],
          if (h.lessons.isNotEmpty) ...[
            const SectionTitle('Lessons'),
            ..._paragraphs(
              h.lessons,
              (p) => EditionText(p, code: code, size: settings.transSize),
            ),
          ],
          const SectionTitle('Source'),
          Text(
            'HadeethEnc.com, hadith ${h.id}, version ${h.version}',
            style: style.bodyMedium,
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              // Starts at the page margin, like the text above it.
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () =>
                  launchUrl(_page(code), mode: LaunchMode.externalApplication),
              child: const Text('View on HadeethEnc.com'),
            ),
          ),
        ],
      ),
      bottomNavigationBar: StepBar(
        // Kept in this order in right-to-left languages.
        label: '\u2066${_index + 1} / ${last + 1}\u2069',
        previousLabel: 'Previous hadith',
        nextLabel: 'Next hadith',
        onPrevious: _index > 0 ? () => _go(_index - 1) : null,
        onNext: _index < last ? () => _go(_index + 1) : null,
      ),
    );
  }

  /// The source leaves some of these lines in Arabic, as in Malay.
  static String _codeOf(String line, String code) =>
      !isRtlCode(code) && line.startsWith(RegExp('[\u0600-\u06FF]'))
      ? 'ar'
      : code;

  /// One widget for each paragraph keeps long texts quick to lay out.
  Iterable<Widget> _paragraphs(String text, Widget Function(String) build) => [
    for (final p in text.split('\n'))
      if (p.trim().isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: Gap.md),
          child: build(p),
        ),
  ];
}
