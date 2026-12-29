import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/audio_controller.dart';
import '../../core/auth/account.dart';
import '../../core/l10n.dart';
import '../../core/format.dart';
import '../../core/recitation_downloads.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/reciters.dart';
import '../account/login_screen.dart';
import 'download_control.dart';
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
      final scheme = Theme.of(ctx).colorScheme;
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.92,
        builder: (_, controller) => Column(
          children: [
            const SheetHeader('Choose reciter'),
            Expanded(
              child: ListView(
                controller: controller,
                // Keeps the last reciter above the gesture bar.
                padding: EdgeInsets.only(
                  bottom: Gap.lg + MediaQuery.viewPaddingOf(ctx).bottom,
                ),
                children: [
                  for (final r in reciters)
                    AppRow(
                      horizontalPadding: Gap.page,
                      leading: ReciterAvatar(r),
                      title: r.name,
                      subtitle: r.arabic,
                      selected: r.id == settings.reciterId,
                      trailing: r.id == settings.reciterId
                          ? AppIcon(AppIcons.checkCircle, color: scheme.primary)
                          : const SizedBox.shrink(),
                      onTap: () async {
                        if (r.id != settings.reciterId &&
                            !await requireLogin(ctx, LoginFeature.reciter)) {
                          return;
                        }
                        if (!ctx.mounted) return;
                        settings.setReciter(r.id);
                        final cur = audio.surah;
                        if (cur != null) {
                          audio.play(cur, audio.ayahIndex ?? 0, r);
                        }
                        Navigator.pop(ctx);
                      },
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
    final scheme = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    if (s == null || r == null) {
      // Playback was stopped while this page was open.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      });
      return const Scaffold();
    }
    final ay = audio.ayahIndex;
    // Smaller on short phones, so the buttons stay on the screen.
    final portrait = ((MediaQuery.sizeOf(context).height - 480) * 0.6).clamp(
      72.0,
      192.0,
    );
    // A phone on its side: the actions scroll too.
    final short = MediaQuery.sizeOf(context).height < 480;
    final actions = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: PlayerAction(
            icon: const AppIcon(AppIcons.person),
            label: 'Reciter',
            tooltip: 'Change reciter',
            onTap: () => showReciterPicker(context),
          ),
        ),
        if (RecitationDownloads.supported)
          Expanded(
            child: DownloadControl(surah: s, reciter: r),
          ),
        Expanded(
          child: PlayerAction(
            icon: const AppIcon(AppIcons.stopCircleFill),
            label: 'Stop',
            onTap: audio.stop,
          ),
        ),
      ],
    );
    return Scaffold(
      appBar: AppBar(
        title: const ScreenTitle('Now playing'),
        actions: [
          AppIconButton(
            tooltip: 'Open reader',
            icon: AppIcons.menuBookOutlined,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ReaderScreen(
                  surah: s,
                  startAyah: ay == null ? null : ay + 1,
                ),
              ),
            ),
          ),
          const SizedBox(width: Gap.lg),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Scrolls when a short screen or a large font needs more height,
            // while the controls below stay in reach.
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Gap.page,
                        vertical: Gap.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Spacer(),
                          Center(child: ReciterAvatar(r, size: portrait)),
                          const SizedBox(height: Gap.lg),
                          ArabicText(
                            s.arabicName,
                            size: 34,
                            height: 1.6,
                            color: scheme.primary,
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            ay == null
                                ? s.englishName
                                : '${s.englishName}, ayah ${ay + 1}',
                            textAlign: TextAlign.center,
                            style: text.titleLarge,
                          ),
                          const SizedBox(height: Gap.xs),
                          Text(
                            r.label(L10n.lang),
                            textAlign: TextAlign.center,
                            style: text.bodyLarge?.copyWith(
                              color: colors.muted,
                            ),
                          ),
                          DownloadError(surah: s, reciter: r),
                          if (short) actions,
                          const Spacer(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Gap.page,
                Gap.sm,
                Gap.page,
                Gap.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!short) actions,
                  const SizedBox(height: Gap.sm),
                  if (audio.error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Gap.md),
                      child: Text(
                        audio.error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  _SeekBar(audio: audio),
                  const SizedBox(height: Gap.md),
                  Row(
                    // Transport buttons keep their order in every language.
                    textDirection: TextDirection.ltr,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        tooltip: context.tr('Previous ayah'),
                        onPressed: audio.previous,
                        icon: const AppIcon(
                          AppIcons.skipPreviousRounded,
                          size: 36,
                        ),
                      ),
                      const SizedBox(width: Gap.lg),
                      Material(
                        color: scheme.primary,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: SizedBox.square(
                          dimension: 72,
                          child: audio.loading
                              ? Center(
                                  child: SizedBox.square(
                                    dimension: 28,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 3,
                                      color: scheme.onPrimary,
                                    ),
                                  ),
                                )
                              : IconButton(
                                  tooltip: context.tr(
                                    audio.playing ? 'Pause' : 'Play',
                                  ),
                                  onPressed: audio.toggle,
                                  icon: AppIcon(
                                    audio.playing
                                        ? AppIcons.pause
                                        : AppIcons.playArrowRounded,
                                    size: 40,
                                    color: scheme.onPrimary,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: Gap.lg),
                      IconButton(
                        tooltip: context.tr('Next ayah'),
                        onPressed: audio.next,
                        icon: const AppIcon(AppIcons.skipNextRounded, size: 36),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Position in the whole surah. Where the ayah lengths are not known, it is the
/// position in the current ayah.
class _SeekBar extends StatefulWidget {
  const _SeekBar({required this.audio});
  final QuranAudio audio;

  @override
  State<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<_SeekBar> {
  /// Milliseconds under the finger. The recitation moves when it is lifted.
  double? _dragged;

  @override
  Widget build(BuildContext context) {
    final audio = widget.audio;
    final whole = audio.timeline?.total;
    if (whole != null) return _bar(audio.surahPositionStream, whole);
    return StreamBuilder<Duration?>(
      stream: audio.durationStream,
      builder: (_, length) =>
          _bar(audio.positionStream, length.data ?? Duration.zero),
    );
  }

  Widget _bar(Stream<Duration> positions, Duration length) {
    final audio = widget.audio;
    final time = Theme.of(context).textTheme.bodySmall;
    final total = audio.surah?.ayahs.length ?? 0;
    final max = length.inMilliseconds.toDouble();
    return StreamBuilder<Duration>(
      stream: positions,
      builder: (_, position) {
        final playing = audio.completed && audio.timeline != null
            ? length
            : position.data ?? Duration.zero;
        final ms = (_dragged ?? playing.inMilliseconds.toDouble()).clamp(
          0.0,
          max,
        );
        final shown = Duration(milliseconds: ms.round());
        final dragged = _dragged == null ? null : audio.ayahAtTime(shown);
        final ayah =
            dragged ?? (audio.completed ? total - 1 : audio.ayahIndex ?? -1);
        return Directionality(
          // Media time runs left to right in every language.
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              Slider(
                value: ms,
                max: max <= 0 ? 1 : max,
                semanticFormatterCallback: (x) =>
                    fmtLength(Duration(milliseconds: x.round())),
                onChanged: max <= 0
                    ? null
                    : (x) => setState(() => _dragged = x),
                onChangeEnd: (x) async {
                  final to = Duration(milliseconds: x.round());
                  await (audio.timeline != null
                      ? audio.seekSurah(to)
                      : audio.seek(to));
                  if (mounted) setState(() => _dragged = null);
                },
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(fmtLength(shown), style: time),
                  Text('${ayah + 1} / $total', style: time),
                  Text(fmtLength(length), style: time),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
