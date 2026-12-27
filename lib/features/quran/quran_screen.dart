import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/quran_repo.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../shell.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  int _tab = 0;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final repo = context.read<QuranRepo>();
    final s = context.watch<AppSettings>();
    final p = context.pal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PageTitle('Quran', arabic: 'القرآن الكريم'),
        TextTabs(
          labels: const ['Surah', 'Juz', 'Bookmarks'],
          index: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        if (_tab == 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: context.tr('Search by name or number'),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: AppIcon(AppIcons.search, size: 20, color: p.muted),
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 30),
              ),
            ),
          ),
        Expanded(
          child: switch (_tab) {
            0 => _SurahList(surahs: repo.search(_query)),
            1 => _JuzList(repo: repo),
            _ => _BookmarkList(repo: repo, settings: s),
          },
        ),
      ],
    );
  }
}

class _SurahList extends StatelessWidget {
  const _SurahList({required this.surahs});
  final List<Surah> surahs;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    if (surahs.isEmpty)
      return Center(
        child: Text('No surah found', style: TextStyle(color: p.muted)),
      );
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: surahs.length,
      itemBuilder: (_, i) {
        final s = surahs[i];
        return Row1(
          onTap: () => openSurah(context, s),
          leading: NumberMark(s.number),
          title: Text(
            s.englishName,
            style: TextStyle(
              fontFamily: kSerif,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: p.ink,
            ),
          ),
          subtitle: Text(
            '${s.meaning}  ·  ${s.ayahs.length} ayahs',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.5, color: p.muted),
          ),
          trailing: Text(
            s.arabicName,
            style: TextStyle(
              fontFamily: kArabicFont,
              fontSize: 25,
              color: p.accent,
            ),
          ),
        );
      },
    );
  }
}

class _JuzList extends StatelessWidget {
  const _JuzList({required this.repo});
  final QuranRepo repo;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: repo.juzStarts.length,
      itemBuilder: (_, i) {
        final j = repo.juzStarts[i];
        return Row1(
          onTap: () => openSurah(context, j.surah, ayah: j.ayah),
          leading: NumberMark(j.juz),
          title: Text(
            'Juz ${j.juz}',
            style: TextStyle(
              fontFamily: kSerif,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: p.ink,
            ),
          ),
          subtitle: Text(
            'From ${j.surah.englishName}, ayah ${j.ayah}',
            style: TextStyle(fontSize: 12.5, color: p.muted),
          ),
          trailing: Text(
            j.surah.arabicName,
            style: TextStyle(
              fontFamily: kArabicFont,
              fontSize: 22,
              color: p.accent,
            ),
          ),
        );
      },
    );
  }
}

class _BookmarkList extends StatelessWidget {
  const _BookmarkList({required this.repo, required this.settings});
  final QuranRepo repo;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    if (settings.bookmarks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(AppIcons.bookmarkAddOutlined, size: 34, color: p.gold),
              const SizedBox(height: 12),
              Text(
                'Nothing saved yet',
                style: TextStyle(
                  fontFamily: kSerif,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tap any ayah while reading and choose Bookmark.',
                textAlign: TextAlign.center,
                style: TextStyle(color: p.muted),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      itemCount: settings.bookmarks.length,
      itemBuilder: (_, i) {
        final parts = settings.bookmarks[i].split(':');
        final sur = repo.surah(int.parse(parts[0]));
        final n = int.parse(parts[1]);
        final ay = sur.ayahs[n - 1];
        return Row1(
          onTap: () => openSurah(context, sur, ayah: n),
          leading: NumberMark(n),
          title: Text(
            sur.englishName,
            style: TextStyle(
              fontFamily: kSerif,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: p.ink,
            ),
          ),
          subtitle: Text(
            L10n.isUr ? ay.urdu : ay.english,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.5, color: p.muted),
          ),
          trailing: IconButton(
            icon: AppIcon(AppIcons.deleteOutline, color: p.muted),
            onPressed: () => settings.toggleBookmark(sur.number, n),
          ),
        );
      },
    );
  }
}
