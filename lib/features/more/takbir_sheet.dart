import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/audio_controller.dart';
import '../../core/auth/account.dart';
import '../../core/l10n.dart';
import '../../core/settings.dart';
import '../../core/takbir_preview.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/takbir_voices.dart';
import '../account/login_screen.dart';

/// Lets the user hear the recordings of "Allahu Akbar" and choose the one that
/// prayer alerts play: every one, or only that of [prayer], which can also be
/// muted or turned off here.
Future<void> showTakbirPicker(BuildContext context, {PrayerChoice? prayer}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _TakbirSheet(prayer),
    );

/// A fard prayer: its key in the settings and its name.
typedef PrayerChoice = ({String key, String name});

class _TakbirSheet extends StatefulWidget {
  const _TakbirSheet(this.prayer);

  final PrayerChoice? prayer;

  @override
  State<_TakbirSheet> createState() => _TakbirSheetState();
}

class _TakbirSheetState extends State<_TakbirSheet> {
  TakbirVoice? _playing;
  bool _failed = false;

  /// Tells the latest press from earlier ones, which end when it starts.
  int _press = 0;

  @override
  void dispose() {
    if (_playing != null) unawaited(TakbirPreview.stop());
    super.dispose();
  }

  Future<void> _play(TakbirVoice voice) async {
    final press = ++_press;
    setState(() {
      _playing = voice;
      _failed = false;
    });
    var failed = false;
    try {
      final recitation = context.read<QuranAudio>();
      if (recitation.playing) await recitation.toggle();
      if (!mounted || press != _press) return;
      await TakbirPreview.play(voice);
    } catch (e) {
      debugPrint('Preview failed: $e');
      failed = true;
    }
    if (!mounted || press != _press) return;
    setState(() {
      _playing = null;
      _failed = failed;
    });
  }

  /// Anyone can listen with the play button. Choosing needs a login.
  Future<void> _choose(TakbirVoice voice) async {
    final settings = context.read<AppSettings>();
    final prayer = widget.prayer?.key;
    final current = prayer == null
        ? settings.takbirVoice
        : settings.voiceFor(prayer);
    if (voice != current) {
      if (_playing != null) _stop();
      if (!await requireLogin(context, LoginFeature.azanVoice)) return;
    }
    // Also for the same voice: the prayer may be muted, or others may differ.
    if (prayer == null) {
      settings.setTakbirVoice(voice);
    } else {
      settings.setPrayerVoice(prayer, voice);
    }
    if (mounted) await _play(voice);
  }

  void _stop() {
    _press++;
    setState(() => _playing = null);
    unawaited(TakbirPreview.stop());
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final text = Theme.of(context).textTheme;
    final prayer = widget.prayer?.key;
    final off = prayer != null && !s.alertPrayers.contains(prayer);
    final muted = prayer != null && !off && s.mutedPrayers.contains(prayer);
    final TakbirVoice? chosen;
    if (prayer != null) {
      chosen = off || muted ? null : s.voiceFor(prayer);
    } else {
      chosen = s.oneVoice ? s.voiceFor(fardKeys.first) : null;
    }
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeader(widget.prayer?.name ?? 'Allahu Akbar voice'),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: Gap.lg),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Gap.page,
                      0,
                      Gap.page,
                      Gap.sm,
                    ),
                    child: Semantics(
                      liveRegion: _failed,
                      child: Text(
                        _failed
                            ? 'The voice could not be played. Please try again.'
                            : 'Tap the play button to listen. Tap a voice to use it for prayer alerts.',
                        style: text.bodyMedium,
                      ),
                    ),
                  ),
                  if (prayer != null) ...[
                    _SilentRow(
                      icon: AppIcons.volumeOff,
                      title: 'Muted',
                      subtitle: 'The notification comes without sound',
                      chosen: muted,
                      onTap: () {
                        if (_playing != null) _stop();
                        s.setPrayerMuted(prayer, true);
                      },
                    ),
                    _SilentRow(
                      icon: AppIcons.notificationsOff,
                      title: 'Alert off',
                      subtitle: 'No notification for this prayer',
                      chosen: off,
                      onTap: () {
                        if (_playing != null) _stop();
                        s.turnOffAlert(prayer);
                      },
                    ),
                  ],
                  for (final closeUp in [true, false]) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Gap.page),
                      child: SectionTitle(
                        closeUp ? 'Recorded up close' : 'Recorded at mosques',
                      ),
                    ),
                    for (final v in TakbirVoice.values)
                      if (v.closeUp == closeUp)
                        _VoiceRow(
                          voice: v,
                          chosen: chosen == v,
                          playing: _playing == v,
                          onListen: () => _playing == v ? _stop() : _play(v),
                          onChoose: () => _choose(v),
                        ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SilentRow extends StatelessWidget {
  const _SilentRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.chosen,
    required this.onTap,
  });

  final String icon;
  final String title;
  final String subtitle;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: chosen,
    child: AppRow(
      horizontalPadding: Gap.page,
      // As wide as the play buttons below, so that the titles line up.
      leading: SizedBox(
        width: kTouchTarget,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppIcon(icon, color: AppColors.of(context).muted),
        ),
      ),
      title: title,
      subtitle: subtitle,
      selected: chosen,
      trailing: chosen
          ? AppIcon(
              AppIcons.checkCircle,
              color: Theme.of(context).colorScheme.primary,
            )
          : const SizedBox.shrink(),
      onTap: onTap,
    ),
  );
}

class _VoiceRow extends StatelessWidget {
  const _VoiceRow({
    required this.voice,
    required this.chosen,
    required this.playing,
    required this.onListen,
    required this.onChoose,
  });

  final TakbirVoice voice;
  final bool chosen;
  final bool playing;
  final VoidCallback onListen;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Stack(
      children: [
        Semantics(
          selected: chosen,
          child: AppRow(
            horizontalPadding: Gap.page,
            leading: IconButton(
              // The icon on the page margin, inside a full touch target.
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              alignment: AlignmentDirectional.centerStart,
              tooltip: context.tr(playing ? 'Stop' : 'Listen'),
              onPressed: onListen,
              icon: AppIcon(
                playing ? AppIcons.stopCircleFill : AppIcons.playCircleFill,
                color: primary,
              ),
            ),
            title: voice.title,
            subtitle: voice.detail,
            selected: chosen,
            trailing: chosen
                ? AppIcon(AppIcons.checkCircle, color: primary)
                : const SizedBox.shrink(),
            onTap: onChoose,
          ),
        ),
        if (playing)
          PositionedDirectional(
            start: Gap.page,
            end: Gap.page,
            bottom: 0,
            child: ExcludeSemantics(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(
                  milliseconds: (voice.seconds * 1000).round(),
                ),
                builder: (_, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 2,
                  color: primary,
                  backgroundColor: AppColors.of(context).hairline,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
