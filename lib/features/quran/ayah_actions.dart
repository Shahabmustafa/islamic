import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/audio_controller.dart';
import '../../core/l10n.dart';
import '../../core/quran_repo.dart';
import '../../core/quran_texts.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import 'ayah_meaning.dart';
import '../../data/reciters.dart';
import 'tafseer_screen.dart';

/// What can be done with one ayah. Opens from the reader and the mushaf.
Future<void> showAyahActions(BuildContext context, Surah s, Ayah a) {
  final settings = context.read<AppSettings>();
  final audio = context.read<QuranAudio>();
  final marked = settings.isBookmarked(s.number, a.number);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) {
      Widget action(String icon, String title, VoidCallback run) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: Gap.page),
        leading: AppIcon(icon),
        title: Text(title),
        onTap: () {
          Navigator.pop(ctx);
          run();
        },
      );
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetHeader('${s.englishName} • Ayah ${a.number}'),
              action(
                AppIcons.playArrowRounded,
                'Play from this ayah',
                () => audio.play(
                  s,
                  a.number - 1,
                  reciterById(settings.reciterId),
                ),
              ),
              action(
                AppIcons.autoStories,
                'Tafseer',
                () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TafseerScreen(surah: s, ayah: a.number),
                  ),
                ),
              ),
              action(
                marked ? AppIcons.bookmarkRemove : AppIcons.bookmarkAddOutlined,
                marked ? 'Remove bookmark' : 'Bookmark',
                () => settings.toggleBookmark(s.number, a.number),
              ),
              action(AppIcons.copy, 'Copy ayah with translation', () {
                final meaning = ayahMeaning(
                  context.read<QuranTexts>(),
                  s.number,
                  a,
                );
                Clipboard.setData(
                  ClipboardData(
                    text: [
                      a.arabic,
                      ?meaning?.text,
                      '— Quran ${s.number}:${a.number} (${s.englishName})',
                    ].join('\n\n'),
                  ),
                );
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Copied')));
              }),
            ],
          ),
        ),
      );
    },
  );
}
