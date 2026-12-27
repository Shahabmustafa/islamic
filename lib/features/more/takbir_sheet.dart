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
/// prayer alerts play.
Future<void> showTakbirPicker(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _TakbirSheet(),
    );

class _TakbirSheet extends StatefulWidget {
  const _TakbirSheet();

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
    if (voice != settings.takbirVoice) {
      if (_playing != null) _stop();
      if (!await requireLogin(context, LoginFeature.azanVoice)) return;
      settings.setTakbirVoice(voice);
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
    final primary = Theme.of(context).colorScheme.primary;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHeader('Allahu Akbar voice'),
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
                            : 'Tap a voice to hear it and use it for prayer alerts.',
                        style: text.bodyMedium,
                      ),
                    ),
                  ),
                  for (final v in TakbirVoice.values)
                    Semantics(
                      selected: s.takbirVoice == v,
                      child: AppRow(
                        horizontalPadding: Gap.page,
                        leading: IconButton(
                          // The icon on the page margin, inside a full touch target.
                          padding: EdgeInsets.zero,
                          alignment: AlignmentDirectional.centerStart,
                          tooltip: context.tr(
                            _playing == v ? 'Stop' : 'Listen',
                          ),
                          onPressed: () => _playing == v ? _stop() : _play(v),
                          icon: AppIcon(
                            _playing == v
                                ? AppIcons.pauseCircleFilled
                                : AppIcons.playCircleFill,
                            color: primary,
                          ),
                        ),
                        title: v.title,
                        subtitle: v.detail,
                        selected: s.takbirVoice == v,
                        trailing: s.takbirVoice == v
                            ? AppIcon(AppIcons.checkCircle, color: primary)
                            : const SizedBox.shrink(),
                        onTap: () => _choose(v),
                      ),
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
