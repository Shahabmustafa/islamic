import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/audio_controller.dart';
import '../../core/l10n.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/reciters.dart';
import 'now_playing_screen.dart';

/// Connects [MiniPlayer] to the active recitation. Tapping it opens the full
/// player. Takes no space while nothing is playing.
class AudioBar extends StatelessWidget {
  const AudioBar({
    super.key,
    this.addBottomInset = false,
    this.floating = false,
  });

  /// True where no tab bar sits below the player.
  final bool addBottomInset;

  /// See [MiniPlayer.floating].
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<QuranAudio>();
    final s = audio.surah;
    if (s == null) return const SizedBox.shrink();
    final ay = audio.ayahIndex;
    return MiniPlayer(
      title: ay == null ? s.englishName : '${s.englishName}, ayah ${ay + 1}',
      reciter: audio.reciter?.label(L10n.lang) ?? '',
      error: audio.error,
      isPlaying: audio.playing,
      isLoading: audio.loading,
      onPrevious: audio.previous,
      onPlayPause: audio.toggle,
      onNext: audio.next,
      onClose: audio.stop,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => const NowPlayingScreen(),
        ),
      ),
      addBottomInset: addBottomInset,
      floating: floating,
    );
  }
}
