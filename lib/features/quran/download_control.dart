import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/l10n.dart';
import '../../core/quran_repo.dart';
import '../../core/recitation_downloads.dart';
import '../../core/ui/app_theme.dart';
import '../../data/reciters.dart';

/// One of the actions under the player: an icon with its name below it.
class PlayerAction extends StatelessWidget {
  const PlayerAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.tooltip,
  });
  final Widget icon;
  final String label;

  /// Says more than [label] where that is short.
  final String? tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: context.tr(tooltip ?? label),
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Corner.control),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kTouchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Gap.xs,
              vertical: Gap.sm,
            ),
            child: Column(
              children: [
                IconTheme.merge(
                  data: IconThemeData(size: Gap.xl, color: scheme.primary),
                  child: SizedBox.square(
                    dimension: Gap.xl,
                    child: Center(child: icon),
                  ),
                ),
                const SizedBox(height: Gap.xs),
                // Long words, as in German, must not break in the middle.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: scheme.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Says why the download stopped. Takes no space otherwise.
class DownloadError extends StatelessWidget {
  const DownloadError({super.key, required this.surah, required this.reciter});
  final Surah surah;
  final Reciter reciter;

  @override
  Widget build(BuildContext context) {
    final status = context.watch<RecitationDownloads>().status(reciter, surah);
    if (status != DownloadStatus.failed) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: Gap.md),
      child: Text(
        'Download stopped. Check your internet and free storage.',
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    );
  }
}

/// Asks first, because getting it back needs internet.
Future<void> confirmRemoveDownload(
  BuildContext context,
  Reciter reciter,
  Surah surah,
) async {
  final downloads = context.read<RecitationDownloads>();
  final yes = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Remove download?'),
      content: const Text('You will need internet to listen to it again.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Keep'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Remove'),
        ),
      ],
    ),
  );
  if (yes ?? false) await downloads.remove(reciter, surah);
}

/// Saves the surah in this reciter's voice for listening without internet, and
/// shows how far that is.
class DownloadControl extends StatelessWidget {
  const DownloadControl({
    super.key,
    required this.surah,
    required this.reciter,
  });
  final Surah surah;
  final Reciter reciter;

  @override
  Widget build(BuildContext context) {
    final downloads = context.watch<RecitationDownloads>();
    final scheme = Theme.of(context).colorScheme;
    void start() => downloads.download(reciter, surah);

    switch (downloads.status(reciter, surah)) {
      case DownloadStatus.none:
        return PlayerAction(
          icon: const AppIcon(AppIcons.download),
          label: 'Download',
          tooltip: 'Download surah',
          onTap: start,
        );
      case DownloadStatus.downloading:
        final done = downloads.completed(reciter, surah);
        final total = downloads.total(surah);
        return PlayerAction(
          icon: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: done / total,
                strokeWidth: 2.5,
                color: scheme.primary,
                backgroundColor: AppColors.of(context).hairline,
              ),
              const Center(child: AppIcon(AppIcons.close, size: 12)),
            ],
          ),
          // LRM keeps the order of the numbers in right-to-left languages.
          label: '\u200E$done / $total',
          tooltip:
              '${context.tr('Downloading, $done of $total')}. '
              '${context.tr('Cancel')}',
          onTap: () => downloads.cancel(reciter, surah),
        );
      case DownloadStatus.failed:
        return PlayerAction(
          icon: AppIcon(AppIcons.download, color: scheme.error),
          label: 'Try again',
          onTap: start,
        );
      case DownloadStatus.done:
        return PlayerAction(
          icon: const AppIcon(AppIcons.checkCircle),
          label: 'Downloaded',
          tooltip: 'Downloaded, plays without internet',
          onTap: () => confirmRemoveDownload(context, reciter, surah),
        );
    }
  }
}
