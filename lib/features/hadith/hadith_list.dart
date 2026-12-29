import 'package:flutter/material.dart' hide Text;

import '../../core/app_icons.dart';
import '../../core/hadith_repo.dart';
import '../../core/l10n.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/hadith_books.dart';
import '../quran/edition_text.dart';
import 'hadith_screen.dart';

/// Hadiths under each other, or a message when a search found none.
class HadithList extends StatelessWidget {
  const HadithList({super.key, required this.hadiths, required this.onClear});

  final List<Hadith> hadiths;

  /// Clears the search.
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    if (hadiths.isEmpty) {
      return StateMessage(
        icon: AppIcons.search,
        title: 'No hadith found',
        message: 'Try another word, or clear the search.',
        secondaryLabel: 'Clear search',
        onSecondary: onClear,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: Gap.xl),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: hadiths.length,
      separatorBuilder: (_, _) =>
          const Divider(indent: Gap.page, endIndent: Gap.page),
      itemBuilder: (_, i) => _HadithRow(
        hadith: hadiths[i],
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => HadithScreen(hadiths: hadiths, index: i),
          ),
        ),
      ),
    );
  }
}

/// "Sahih al-Bukhari 1521 · Sahih Muslim 1350", in the language of the app.
String hadithBookNames(BuildContext context, Hadith hadith) =>
    bookNames(context, hadith.books);

String bookNames(BuildContext context, Map<HadithBook, String?> books) => [
  for (final MapEntry(key: book, value: number) in books.entries)
    [
      context.tr(book.title),
      // Isolated, so that "1258-1259" is not turned round in Urdu.
      if (number != null) '\u2066$number\u2069',
    ].join(' '),
].join(' · ');

class _HadithRow extends StatelessWidget {
  const _HadithRow({required this.hadith, required this.onTap});

  final Hadith hadith;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.page,
          vertical: Gap.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EditionText(hadith.title, code: hadith.language, size: 16, maxLines: 3),
            const SizedBox(height: Gap.xs),
            Text(
              hadithBookNames(context, hadith),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.of(context).gold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
