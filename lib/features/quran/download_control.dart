import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/l10n.dart';
import '../../core/quran_repo.dart';
import '../../core/recitation_downloads.dart';
import '../../core/ui/app_theme.dart';
import '../../data/reciters.dart';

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

  Future<void> _confirmRemove(
    BuildContext context,
    RecitationDownloads downloads,
  ) async {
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

  @override
  Widget build(BuildContext context) {
    if (!RecitationDownloads.supported) return const SizedBox.shrink();
    final downloads = context.watch<RecitationDownloads>();
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final status = downloads.status(reciter, surah);

    switch (status) {
      case DownloadStatus.none:
        return Center(
          child: OutlinedButton.icon(
            onPressed: () => downloads.download(reciter, surah),
            icon: const AppIcon(AppIcons.download, size: 20),
            label: const Text('Download surah'),
          ),
        );
      case DownloadStatus.downloading:
        final done = downloads.completed(reciter, surah);
        final total = downloads.total(surah);
        return Column(
          children: [
            LinearProgressIndicator(
              value: done / total,
              color: scheme.primary,
              backgroundColor: AppColors.of(context).hairline,
              semanticsLabel: context.tr('Downloading'),
            ),
            const SizedBox(height: Gap.xs),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Downloading, $done of $total',
                    style: text.bodyMedium,
                  ),
                ),
                TextButton(
                  onPressed: () => downloads.cancel(reciter, surah),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ],
        );
      case DownloadStatus.failed:
        return Row(
          children: [
            Expanded(
              child: Text(
                'Download stopped. Check your internet and free storage.',
                style: text.bodyMedium?.copyWith(color: scheme.error),
              ),
            ),
            const SizedBox(width: Gap.sm),
            TextButton(
              onPressed: () => downloads.download(reciter, surah),
              child: const Text('Try again'),
            ),
          ],
        );
      case DownloadStatus.done:
        return Row(
          children: [
            AppIcon(AppIcons.checkCircle, size: 20, color: scheme.primary),
            const SizedBox(width: Gap.sm),
            Expanded(
              child: Text(
                'Downloaded, plays without internet',
                style: text.bodyMedium,
              ),
            ),
            TextButton(
              onPressed: () => _confirmRemove(context, downloads),
              child: const Text('Remove'),
            ),
          ],
        );
    }
  }
}
