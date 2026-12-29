import 'package:flutter/material.dart' hide Text;
import 'package:flutter/widgets.dart' as w show Text;
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/l10n.dart';
import '../../core/quran_repo.dart';
import '../../core/quran_search.dart';
import '../../core/quran_texts.dart';
import '../../core/recitation_downloads.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../shell.dart';
import 'ayah_meaning.dart';
import 'downloads_list.dart';
import 'juz_quarters_sheet.dart';
import 'mushaf_screen.dart';
import 'search_results.dart';

/// Surahs that people read most, shown under Bookmarks for everyone. They are
/// not saved as bookmarks, so the user's own list and account stay as they are.
const oftenReadSurahs = [36, 55, 56, 67, 73, 18, 32, 78];

enum _Tab {
  surah('Surah'),
  juz('Juz'),
  downloads('Downloads'),
  bookmarks('Bookmarks');

  const _Tab(this.label);
  final String label;
}

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  final _search = GlobalKey<SearchFieldState>();
  static final _tabs = [
    for (final t in _Tab.values)
      if (t != _Tab.downloads || RecitationDownloads.supported) t,
  ];
  _Tab _tab = _Tab.surah;
  String _query = '';

  /// Built the first time someone searches, then kept.
  Future<QuranSearch>? _index;

  Future<QuranSearch> _loadIndex() async {
    try {
      return await (_index ??= QuranSearch.load(context.read<QuranRepo>()));
    } catch (_) {
      _index = null; // the next search tries again
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.read<QuranRepo>();
    final s = context.watch<AppSettings>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TabHeader(
          title: 'Quran',
          action: TextButton.icon(
            onPressed: () => openMushaf(context),
            icon: const AppIcon(AppIcons.menuBookOutlined, size: 20),
            label: const Text(
              'Mushaf',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        TextTabs(
          labels: [for (final t in _tabs) t.label],
          index: _tabs.indexOf(_tab),
          onChanged: (i) => setState(() {
            _tab = _tabs[i];
            _query = '';
          }),
        ),
        if (_tab == _Tab.surah)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Gap.page,
              Gap.md,
              Gap.page,
              Gap.xs,
            ),
            child: SearchField(
              key: _search,
              hint: 'Search a surah or any words',
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
        Expanded(
          child: switch (_tab) {
            _Tab.surah when _query.trim().isNotEmpty => QuranSearchResults(
              repo: repo,
              index: _loadIndex,
              query: _query,
              surahRow: _surahRow,
              onClear: () => _search.currentState?.clear(),
            ),
            _Tab.surah => _surahs(repo, s),
            _Tab.juz => _JuzList(repo: repo),
            _Tab.downloads => DownloadsList(
              repo: repo,
              onOpenQuran: () => setState(() => _tab = _Tab.surah),
            ),
            _Tab.bookmarks => _BookmarkList(
              repo: repo,
              settings: s,
              surahRow: _surahRow,
            ),
          },
        ),
      ],
    );
  }

  Widget _surahs(QuranRepo repo, AppSettings s) {
    final last = switch (s.lastSurah) {
      final n? => (surah: repo.surah(n), ayah: s.lastAyah ?? 1),
      null => null,
    };
    final top = last == null ? 0 : 1;
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: Gap.lg),
      itemCount: repo.surahs.length + top,
      separatorBuilder: (_, i) => i < top
          ? const SizedBox(height: Gap.sm)
          : const Divider(indent: Gap.page, endIndent: Gap.page),
      itemBuilder: (_, i) => i < top
          ? Padding(
              padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, 0),
              child: RowGroup(
                children: [
                  AppRow(
                    leading: AppIcon(
                      AppIcons.bookmark,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: 'Continue reading',
                    subtitle: '${last!.surah.englishName}, ayah ${last.ayah}',
                    onTap: () =>
                        openSurah(context, last.surah, ayah: last.ayah),
                  ),
                ],
              ),
            )
          : _surahRow(repo.surahs[i - top]),
    );
  }

  Widget _surahRow(Surah s) => SurahRow(
    numberBadge: NumberMark(s.number),
    name: s.englishName,
    meaning: s.meaning,
    ayahCount: s.ayahs.length,
    arabicName: s.shortArabicName,
    onTap: () => openSurah(context, s),
  );
}

class _JuzList extends StatelessWidget {
  const _JuzList({required this.repo});
  final QuranRepo repo;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: Gap.lg),
      itemCount: repo.juzStarts.length,
      separatorBuilder: (_, _) =>
          const Divider(indent: Gap.page, endIndent: Gap.page),
      itemBuilder: (context, i) {
        final j = repo.juzStarts[i];
        return AppRow(
          horizontalPadding: Gap.page,
          leading: NumberMark(j.juz),
          title: 'Juz ${j.juz}',
          subtitle: 'From ${j.surah.englishName}, ayah ${j.ayah}',
          trailing: RowArabic(j.surah.shortArabicName),
          onTap: () => showJuzQuarters(context, repo, j.juz),
        );
      },
    );
  }
}

class _BookmarkList extends StatelessWidget {
  const _BookmarkList({
    required this.repo,
    required this.settings,
    required this.surahRow,
  });
  final QuranRepo repo;
  final AppSettings settings;
  final Widget Function(Surah) surahRow;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final own = settings.bookmarks;
    Widget heading(String title, {bool first = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.page),
      child: SectionTitle(title, first: first),
    );
    return CustomScrollView(
      slivers: [
        if (own.isNotEmpty) ...[
          SliverToBoxAdapter(child: heading('Your bookmarks', first: true)),
          SliverList.separated(
            itemCount: own.length,
            separatorBuilder: (_, _) =>
                const Divider(indent: Gap.page, endIndent: Gap.page),
            itemBuilder: (context, i) => _ownRow(context, own[i]),
          ),
        ],
        SliverToBoxAdapter(child: heading('Often read', first: own.isEmpty)),
        SliverList.separated(
          itemCount: oftenReadSurahs.length,
          separatorBuilder: (_, _) =>
              const Divider(indent: Gap.page, endIndent: Gap.page),
          itemBuilder: (_, i) => surahRow(repo.surah(oftenReadSurahs[i])),
        ),
        if (own.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Gap.page, Gap.lg, Gap.page, 0),
              child: Text(
                'Tap any ayah while reading and choose Bookmark.',
                style: text.bodyMedium,
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: Gap.lg)),
      ],
    );
  }

  Widget _ownRow(BuildContext context, String bookmark) {
    final text = Theme.of(context).textTheme;
    final texts = context.watch<QuranTexts>();
    final parts = bookmark.split(':');
    final sur = repo.surah(int.parse(parts[0]));
    final n = int.parse(parts[1]);
    final ay = sur.ayahs[n - 1];
    final meaning = ayahMeaning(texts, sur.number, ay);
    return InkWell(
      onTap: () => openSurah(context, sur, ayah: n),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          Gap.page,
          Gap.sm,
          Gap.sm,
          Gap.sm,
        ),
        child: Row(
          children: [
            NumberMark(n),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(sur.englishName, style: text.bodyLarge),
                  if (meaning != null)
                    w.Text(
                      meaning.text,
                      textDirection: isRtlCode(meaning.code)
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium,
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: context.tr('Remove bookmark'),
              constraints: const BoxConstraints.tightFor(
                width: kTouchTarget,
                height: kTouchTarget,
              ),
              icon: AppIcon(
                AppIcons.deleteOutline,
                color: AppColors.of(context).muted,
              ),
              onPressed: () => settings.toggleBookmark(sur.number, n),
            ),
          ],
        ),
      ),
    );
  }
}
