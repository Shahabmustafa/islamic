import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/audio_controller.dart';
import '../../core/l10n.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/reciters.dart';
import 'reader_screen.dart';
import 'reciter_avatar.dart';

/// Lets the user choose a reciter; if a recitation is running it restarts with the new voice.
Future<void> showReciterPicker(BuildContext context) {
  final audio = context.read<QuranAudio>();
  final settings = context.read<AppSettings>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      final p = ctx.pal;
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.92,
        builder: (_, sc) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'Choose reciter',
                  style: TextStyle(
                    fontFamily: kSerif,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                controller: sc,
                children: [
                  for (final r in reciters)
                    Row1(
                      onTap: () {
                        settings.setReciter(r.id);
                        final cur = audio.surah;
                        if (cur != null) {
                          audio.play(cur, audio.ayahIndex ?? 0, r);
                        }
                        Navigator.pop(ctx);
                      },
                      leading: ReciterAvatar(
                        r,
                        size: 48,
                        playing: r.id == settings.reciterId,
                      ),
                      title: Text(
                        r.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: p.ink,
                        ),
                      ),
                      subtitle: Text(
                        r.arabic,
                        style: TextStyle(
                          fontFamily: kArabicFont,
                          fontSize: 17,
                          color: p.muted,
                        ),
                      ),
                      trailing: r.id == settings.reciterId
                          ? AppIcon(AppIcons.checkCircle, color: p.accent)
                          : null,
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Full-screen "now playing" view: reciter portrait, surah, ayah progress and transport controls.
class NowPlayingScreen extends StatelessWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<QuranAudio>();
    final s = audio.surah;
    final r = audio.reciter;
    final p = context.pal;
    if (s == null || r == null) {
      // Playback was stopped while this page was open.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && Navigator.canPop(context)) Navigator.pop(context);
      });
      return const Scaffold();
    }
    final ay = audio.ayahIndex;
    final total = s.ayahs.length;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const RotatedBox(
            quarterTurns: 1,
            child: AppIcon(AppIcons.chevronRight, size: 28),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Now playing'),
        actions: [
          IconButton(
            tooltip: context.tr('Open reader'),
            icon: const AppIcon(AppIcons.menuBookOutlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ReaderScreen(surah: s, startAyah: ay == null ? null : ay + 1),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(28, 12, 28, 24),
          children: [
            const SizedBox(height: 8),
            Center(
              child: ReciterAvatar(r, size: 190, playing: audio.playing),
            ),
            const SizedBox(height: 24),
            Text(
              r.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: kSerif,
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: p.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              r.arabic,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: kArabicFont, fontSize: 20, color: p.gold),
            ),
            const Ornament(),
            Text(
              s.arabicName,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: kArabicFont, fontSize: 38, height: 1.5, color: p.accent),
            ),
            Text(
              ay == null
                  ? s.englishName
                  : '${s.englishName}  •  Ayah ${ay + 1}',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: p.muted, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 20),
            if (audio.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  audio.error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            _AyahSeek(audio: audio),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ay == null ? 0 : (ay + 1) / total,
                minHeight: 4,
                backgroundColor: p.line,
                color: p.gold,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${ay == null ? 0 : ay + 1} / $total',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: p.muted, letterSpacing: 1),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  iconSize: 40,
                  onPressed: audio.previous,
                  icon: const AppIcon(AppIcons.skipPreviousRounded, size: 40),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.accent,
                    boxShadow: [
                      BoxShadow(
                        color: p.accent.withValues(alpha: 0.35),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: audio.loading
                      ? Padding(
                          padding: const EdgeInsets.all(26),
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        )
                      : IconButton(
                          onPressed: audio.toggle,
                          icon: AppIcon(
                            audio.playing
                                ? AppIcons.pauseCircleFilled
                                : AppIcons.playArrowRounded,
                            size: 44,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  iconSize: 40,
                  onPressed: audio.next,
                  icon: const AppIcon(AppIcons.skipNextRounded, size: 40),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: () => showReciterPicker(context),
                  icon: const AppIcon(AppIcons.translate, size: 18),
                  label: const Text('Change reciter'),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: audio.stop,
                  icon: const AppIcon(AppIcons.close, size: 18),
                  label: const Text('Stop'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Position within the ayah currently being recited.
class _AyahSeek extends StatelessWidget {
  const _AyahSeek({required this.audio});
  final QuranAudio audio;

  String _fmt(Duration d) =>
      '${d.inMinutes}:${two(d.inSeconds % 60)}';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return StreamBuilder<Duration?>(
      stream: audio.durationStream,
      builder: (_, ds) => StreamBuilder<Duration>(
        stream: audio.positionStream,
        builder: (_, ps) {
          final dur = ds.data ?? Duration.zero;
          final pos = ps.data ?? Duration.zero;
          final max = dur.inMilliseconds.toDouble();
          final v = pos.inMilliseconds.toDouble().clamp(0, max <= 0 ? 1 : max);
          return Column(
            children: [
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                ),
                child: Slider(
                  value: v.toDouble(),
                  max: max <= 0 ? 1 : max,
                  onChanged: max <= 0
                      ? null
                      : (x) => audio.seek(Duration(milliseconds: x.round())),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_fmt(pos), style: TextStyle(fontSize: 12, color: p.muted)),
                    Text(_fmt(dur), style: TextStyle(fontSize: 12, color: p.muted)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
