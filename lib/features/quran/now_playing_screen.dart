import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/audio_controller.dart';
import '../../core/auth/account.dart';
import '../../core/l10n.dart';
import '../../core/settings.dart';
import '../../core/format.dart';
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
    final total = s.ayahs.length;
    // Smaller on short phones, so the buttons stay on the screen.
    final portrait = (MediaQuery.sizeOf(context).height * 0.19).clamp(
      80.0,
      144.0,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Now playing'),
        actions: [
          IconButton(
            tooltip: context.tr('Open reader'),
            icon: const AppIcon(AppIcons.menuBookOutlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ReaderScreen(
                  surah: s,
                  startAyah: ay == null ? null : ay + 1,
                ),
              ),
            ),
          ),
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
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(child: ReciterAvatar(r, size: portrait)),
                          const SizedBox(height: Gap.lg),
                          Text(
                            r.name,
                            textAlign: TextAlign.center,
                            style: text.titleLarge,
                          ),
                          Text(
                            r.arabic,
                            textAlign: TextAlign.center,
                            style: ArabicText.style(
                              context,
                              size: 20,
                              height: 1.8,
                              color: colors.muted,
                            ),
                          ),
                          const SizedBox(height: Gap.lg),
                          ArabicText(
                            s.arabicName,
                            size: 34,
                            color: scheme.primary,
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            ay == null
                                ? s.englishName
                                : '${s.englishName}, ayah ${ay + 1}',
                            textAlign: TextAlign.center,
                            style: text.bodyLarge,
                          ),
                          const SizedBox(height: Gap.xl),
                          DownloadControl(surah: s, reciter: r),
                          const SizedBox(height: Gap.sm),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: Gap.sm,
                            children: [
                              TextButton(
                                onPressed: () => showReciterPicker(context),
                                child: const Text('Change reciter'),
                              ),
                              TextButton(
                                onPressed: audio.stop,
                                child: const Text('Stop'),
                              ),
                            ],
                          ),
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
                  _AyahSeek(
                    audio: audio,
                    progress:
                        '${audio.completed ? total : (ay ?? -1) + 1} / $total',
                  ),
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

/// Position within the ayah currently being recited.
class _AyahSeek extends StatelessWidget {
  const _AyahSeek({required this.audio, required this.progress});
  final QuranAudio audio;

  /// Ayahs of the surah so far, such as "2 / 200". Shown between the times.
  final String progress;

  String _fmt(Duration d) => '${d.inMinutes}:${two(d.inSeconds % 60)}';

  @override
  Widget build(BuildContext context) {
    final time = Theme.of(context).textTheme.bodySmall;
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
              Directionality(
                textDirection: TextDirection.ltr,
                child: Slider(
                  value: v.toDouble(),
                  max: max <= 0 ? 1 : max,
                  onChanged: max <= 0
                      ? null
                      : (x) => audio.seek(Duration(milliseconds: x.round())),
                ),
              ),
              Directionality(
                // Media time runs left to right in every language.
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_fmt(pos), style: time),
                    Text(progress, style: time),
                    Text(_fmt(dur), style: time),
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
