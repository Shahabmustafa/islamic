import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:provider/provider.dart';

import '../../core/audio_controller.dart';
import 'now_playing_screen.dart';
import 'reciter_avatar.dart';
import '../../core/app_icon.dart';
import '../../core/app_icons.dart';

/// Playback controls for the active recitation. Tapping it opens the surah being recited.
class AudioBar extends StatelessWidget {
  const AudioBar({super.key, this.openOnTap = true});
  final bool openOnTap;

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<QuranAudio>();
    final s = audio.surah;
    if (s == null) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final ay = audio.ayahIndex;
    return Material(
      color: cs.primary,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => const NowPlayingScreen(),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
          child: Row(
            children: [
              if (audio.reciter != null) ...[
                ReciterAvatar(audio.reciter!, size: 44, playing: audio.playing),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${s.englishName}${ay == null ? '' : '  •  Ayah ${ay + 1}'}',
                      style: TextStyle(
                        color: cs.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      audio.error ?? audio.reciter?.name ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: cs.onPrimary.withValues(alpha: 0.85),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                color: cs.onPrimary,
                onPressed: audio.previous,
                icon: const AppIcon(AppIcons.skipPreviousRounded),
              ),
              audio.loading
                  ? Padding(
                      padding: const EdgeInsets.all(12),
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: cs.onPrimary,
                        ),
                      ),
                    )
                  : IconButton(
                      color: cs.onPrimary,
                      onPressed: audio.toggle,
                      icon: AppIcon(
                        audio.playing
                            ? AppIcons.pauseCircleFilled
                            : AppIcons.playCircleFill,
                        size: 34,
                      ),
                    ),
              IconButton(
                color: cs.onPrimary,
                onPressed: audio.next,
                icon: const AppIcon(AppIcons.skipNextRounded),
              ),
              IconButton(
                color: cs.onPrimary,
                onPressed: audio.stop,
                icon: const AppIcon(AppIcons.close),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
