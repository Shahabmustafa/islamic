import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/audio_controller.dart';
import '../../core/l10n.dart';
import '../../core/quran_repo.dart';
import '../../core/recitation_downloads.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/reciters.dart';
import 'download_control.dart';

/// The recitations saved on the device, to find and play without internet.
class DownloadsList extends StatelessWidget {
  const DownloadsList({
    super.key,
    required this.repo,
    required this.onOpenQuran,
  });
  final QuranRepo repo;
  final VoidCallback onOpenQuran;

  @override
  Widget build(BuildContext context) {
    final downloads = context.watch<RecitationDownloads>();
    if (downloads.opening) {
      return const Center(child: CircularProgressIndicator());
    }
    if (downloads.unavailable) {
      return StateMessage(
        icon: AppIcons.download,
        title: 'Could not open your downloads',
        message: 'Check the free storage on your phone and try again.',
        primaryLabel: 'Try again',
        onPrimary: downloads.reopen,
      );
    }
    final all = downloads.all;
    if (all.isEmpty) {
      return StateMessage(
        icon: AppIcons.download,
        title: 'No downloads yet',
        message:
            'Play a surah and tap Download in the player. You can then listen to it here without internet.',
        primaryLabel: 'Open Quran',
        onPrimary: onOpenQuran,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: Gap.lg),
      itemCount: all.length,
      separatorBuilder: (_, _) =>
          const Divider(indent: Gap.page, endIndent: Gap.page),
      itemBuilder: (_, i) {
        final (reciter, surah) = all[i];
        return _DownloadRow(reciter: reciter, surah: repo.surah(surah));
      },
    );
  }
}

/// Tapping the row plays or pauses it. The button at the end removes it, stops
/// it while it is downloading, or carries on with one that was cut off.
class _DownloadRow extends StatelessWidget {
  const _DownloadRow({required this.reciter, required this.surah});
  final Reciter reciter;
  final Surah surah;

  @override
  Widget build(BuildContext context) {
    final downloads = context.watch<RecitationDownloads>();
    final audio = context.watch<QuranAudio>();
    final scheme = Theme.of(context).colorScheme;
    final current =
        audio.surah?.number == surah.number && audio.reciter?.id == reciter.id;
    final playing = current && audio.playing;
    final status = downloads.status(reciter, surah);
    final done = downloads.completed(reciter, surah);
    final total = downloads.total(surah);
    final progress = switch (status) {
      DownloadStatus.done => null,
      DownloadStatus.downloading => 'Downloading, $done of $total',
      _ => 'Not finished, $done of $total',
    };

    final (icon, tooltip, action) = switch (status) {
      DownloadStatus.done => (
        AppIcons.deleteOutline,
        'Remove',
        () {
          confirmRemoveDownload(context, reciter, surah);
        },
      ),
      DownloadStatus.downloading => (
        AppIcons.close,
        'Cancel',
        () => downloads.cancel(reciter, surah),
      ),
      _ => (
        AppIcons.download,
        'Download',
        () {
          downloads.download(reciter, surah);
        },
      ),
    };

    return AppRow(
      horizontalPadding: Gap.page,
      selected: current,
      leading: Semantics(
        label: context.tr(playing ? 'Pause' : 'Play'),
        child: AppIcon(
          playing ? AppIcons.pause : AppIcons.playArrowRounded,
          color: scheme.primary,
        ),
      ),
      title: surah.englishName,
      subtitle: [
        reciter.label(L10n.lang),
        if (progress != null) context.tr(progress),
      ].join('\n'),
      trailing: IconButton(
        tooltip: context.tr(tooltip),
        constraints: const BoxConstraints.tightFor(
          width: kTouchTarget,
          height: kTouchTarget,
        ),
        icon: AppIcon(icon, color: AppColors.of(context).muted),
        onPressed: action,
      ),
      onTap: () => current ? audio.toggle() : audio.play(surah, 0, reciter),
    );
  }
}
