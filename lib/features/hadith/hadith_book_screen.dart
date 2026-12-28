import 'package:flutter/material.dart' hide Text;

import '../../core/hadith_repo.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/hadith_books.dart';
import 'hadith_list.dart';
import 'hadith_loader.dart';

/// The hadiths of one book, with a search inside that book.
class HadithBookScreen extends StatefulWidget {
  const HadithBookScreen({super.key, required this.book});

  final HadithBook book;

  @override
  State<HadithBookScreen> createState() => _HadithBookScreenState();
}

class _HadithBookScreenState extends State<HadithBookScreen> {
  final _search = GlobalKey<SearchFieldState>();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(widget.book.title)),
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
                builder: (_, all) => HadithList(
                  key: ValueKey(_query), // a new search starts at the top
                  hadiths: searchHadiths([
                    for (final h in all)
                      if (h.books.containsKey(widget.book)) h,
                  ], _query),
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
