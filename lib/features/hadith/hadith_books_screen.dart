import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/hadith_repo.dart';
import '../../core/l10n.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/hadith_books.dart';
import 'hadith_book_screen.dart';
import 'hadith_list.dart';
import 'hadith_loader.dart';

/// The books of hadith, and a search through all of them.
class HadithBooksScreen extends StatefulWidget {
  const HadithBooksScreen({super.key});

  @override
  State<HadithBooksScreen> createState() => _HadithBooksScreenState();
}

class _HadithBooksScreenState extends State<HadithBooksScreen> {
  final _search = GlobalKey<SearchFieldState>();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const ScreenTitle('Hadith')),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.sm),
              child: SearchField(
                key: _search,
                hint: 'Search hadith',
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: HadithLoader(
                builder: (_, all) => _query.trim().isEmpty
                    ? _Books(all)
                    : HadithList(
                        key: ValueKey(_query),
                        hadiths: searchHadiths(all, _query),
                        onClear: () => _search.currentState?.clear(),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Books extends StatelessWidget {
  const _Books(this.hadiths);

  final List<Hadith> hadiths;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final lang = context.watch<AppSettings>().hadithLang;
    return ListView(
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, Gap.xl),
      children: [
        RowGroup(
          children: [
            AppRow(
              icon: AppIcons.translate,
              title: 'Hadith translation',
              subtitle: lang.english,
              onTap: () => _pickLanguage(context),
            ),
          ],
        ),
        const SizedBox(height: Gap.lg),
        RowGroup(
          children: [
            for (final book in HadithBook.values)
              if (hadiths.where((h) => h.books.containsKey(book)).length
                  case final count when count > 0)
                AppRow(
                  title: book.title,
                  subtitle: count == 1 ? '1 hadith' : '$count hadiths',
                  // The name is already in these letters in RTL languages.
                  trailing: switch (book.arabic) {
                    final name? when !L10n.lang.isRtl => RowArabic(name),
                    _ => null,
                  },
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => HadithBookScreen(book: book),
                    ),
                  ),
                ),
          ],
        ),
        const SizedBox(height: Gap.lg),
        Text(
          'Selected hadiths from each book, not the whole book. Texts, grades and explanations are from HadeethEnc.com, shown unchanged.',
          style: text.bodySmall,
        ),
      ],
    );
  }

  void _pickLanguage(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _LanguageSheet(),
  );
}

class _LanguageSheet extends StatelessWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHeader('Hadith translation'),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final l in AppLang.values)
                    Semantics(
                      selected: l == settings.hadithLang,
                      child: AppRow(
                        title: l.native,
                        translateTitle: false,
                        subtitle: l.subtitle,
                        selected: l == settings.hadithLang,
                        horizontalPadding: Gap.page,
                        trailing: l == settings.hadithLang
                            ? AppIcon(
                                AppIcons.checkCircle,
                                color: Theme.of(context).colorScheme.primary,
                              )
                            : const SizedBox.shrink(),
                        onTap: () {
                          settings.setHadithLang(l);
                          Navigator.pop(context);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
