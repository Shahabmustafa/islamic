import 'package:flutter/material.dart' hide Text;

import '../../core/app_icons.dart';
import '../../core/l10n.dart';
import '../../core/mushaf_layout.dart';
import '../../core/quran_repo.dart';
import '../../core/quran_search.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../shell.dart';

/// Surahs whose name fits, then every ayah that contains the words.
class QuranSearchResults extends StatefulWidget {
  const QuranSearchResults({
    super.key,
    required this.repo,
    required this.index,
    required this.query,
    required this.surahRow,
    required this.onClear,
  });

  final QuranRepo repo;

  /// Loads or returns the search index.
  final Future<QuranSearch> Function() index;
  final String query;
  final Widget Function(Surah) surahRow;
  final VoidCallback onClear;

  @override
  State<QuranSearchResults> createState() => _QuranSearchResultsState();
}

class _QuranSearchResultsState extends State<QuranSearchResults> {
  QuranSearch? _search;
  bool _failed = false;
  String? _query;
  List<AyahMatch> _matches = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final search = await widget.index();
      if (mounted) setState(() => _search = search);
    } catch (e) {
      debugPrint('The search could not start: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  List<AyahMatch> _find() {
    if (_query != widget.query && _search != null) {
      _query = widget.query;
      _matches = _search!.find(widget.query);
    }
    return _matches;
  }

  @override
  Widget build(BuildContext context) {
    final query = widget.query.trim();
    final surahs = widget.repo.search(query);
    final exact = QuranSearch.reference(widget.repo, query);
    final inText = QuranSearch.canSearch(query) && int.tryParse(query) == null;
    final waiting = inText && _search == null && !_failed;
    final matches = inText && exact == null ? _find() : const <AyahMatch>[];

    if (surahs.isEmpty && exact == null && matches.isEmpty && !waiting) {
      return StateMessage(
        icon: AppIcons.search,
        title: _failed ? 'Search is not working' : 'Nothing found for "$query"',
        message: _failed
            ? 'Close the app, open it again and try once more.'
            : 'Try fewer words, or a number such as 36 or 2:255.',
        secondaryLabel: 'Clear search',
        onSecondary: widget.onClear,
      );
    }

    final top = <Widget>[
      if (exact != null)
        _AyahRow(AyahMatch(exact.$1, exact.$2, MatchedText.arabic, const {})),
      for (final s in surahs) widget.surahRow(s),
      if (waiting)
        Padding(
          padding: const EdgeInsets.all(Gap.xl),
          child: Center(
            child: CircularProgressIndicator(
              semanticsLabel: context.tr('Searching'),
            ),
          ),
        ),
      if (matches.isNotEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.page),
          child: SectionTitle(
            matches.length == 1 ? '1 ayah' : '${matches.length} ayahs',
          ),
        ),
    ];
    return ListView.separated(
      key: ValueKey(query), // a new search starts at the top
      padding: EdgeInsets.only(bottom: Gap.lg + bottomInset(context)),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: top.length + matches.length,
      separatorBuilder: (_, i) => i == top.length - 1 && matches.isNotEmpty
          ? const SizedBox.shrink()
          : const Divider(indent: Gap.page, endIndent: Gap.page),
      itemBuilder: (_, i) =>
          i < top.length ? top[i] : _AyahRow(matches[i - top.length]),
    );
  }
}

/// Where the words are, with a few words around them.
class _AyahRow extends StatelessWidget {
  const _AyahRow(this.match);

  final AyahMatch match;

  static const _before = 5;
  static const _shown = 18;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final arabic = match.text == MatchedText.arabic;
    final urdu = match.text == MatchedText.urdu;
    final words = switch (match.text) {
      MatchedText.arabic => MushafLayout.wordsOf(match.ayah.arabic),
      MatchedText.urdu => match.ayah.urdu.split(' '),
      MatchedText.english => match.ayah.english.split(' '),
    };
    final first = match.words.isEmpty
        ? 0
        : match.words.reduce((a, b) => a < b ? a : b);
    final from = words.length <= _shown || first <= _before
        ? 0
        : first - _before;
    final to = (from + _shown).clamp(0, words.length);
    final found = TextStyle(
      color: theme.colorScheme.primary,
      fontWeight: arabic ? null : FontWeight.w700,
      backgroundColor: AppColors.of(context).selectedRow,
    );
    final style = arabic
        ? ArabicText.style(context, size: 22, height: 2)
        : urdu
        ? TextStyle(
            fontFamily: AppTheme.urduFont,
            fontSize: 15,
            height: 2.2,
            color: theme.colorScheme.onSurface,
          )
        : theme.textTheme.bodyLarge;
    return InkWell(
      onTap: () => openSurah(context, match.surah, ayah: match.ayah.number),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.page,
          vertical: Gap.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${match.surah.englishName} ${match.surah.number}:${match.ayah.number}',
              style: theme.textTheme.bodyMedium,
            ),
            Text.rich(
              TextSpan(
                children: [
                  if (from > 0) const TextSpan(text: '… '),
                  for (var i = from; i < to; i++) ...[
                    if (i > from) const TextSpan(text: ' '),
                    TextSpan(
                      text: words[i],
                      style: match.words.contains(i) ? found : null,
                    ),
                  ],
                  if (to < words.length) const TextSpan(text: ' …'),
                ],
              ),
              textDirection: arabic || urdu
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              style: style,
            ),
          ],
        ),
      ),
    );
  }
}
