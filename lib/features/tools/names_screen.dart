import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../core/audio_controller.dart';
import '../../core/l10n.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/names.dart';

class NamesScreen extends StatefulWidget {
  const NamesScreen({super.key, this.canPlay = nameRecordingsReady});

  /// Whether the names can be listened to.
  final bool canPlay;

  @override
  State<NamesScreen> createState() => _NamesScreenState();
}

class _NamesScreenState extends State<NamesScreen> {
  final _scroll = ItemScrollController();
  final _positions = ItemPositionsListener.create();
  late final QuranAudio _audio = context.read<QuranAudio>();
  int? _shown;

  @override
  void initState() {
    super.initState();
    _audio.addListener(_followRecitation);
  }

  @override
  void dispose() {
    _audio.removeListener(_followRecitation);
    // Later, because the audio notifies widgets that are being removed now.
    scheduleMicrotask(_audio.stopNames);
    super.dispose();
  }

  /// Keeps the name being recited on screen.
  void _followRecitation() {
    final i = _audio.nameIndex;
    if (i == _shown) return;
    _shown = i;
    if (i == null || !_scroll.isAttached) return;
    final visible = _positions.itemPositions.value.any(
      (p) => p.index == i && p.itemLeadingEdge >= 0 && p.itemTrailingEdge <= 1,
    );
    if (visible) return;
    _scroll.scrollTo(
      index: i,
      alignment: 0.3,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<QuranAudio>();
    final active = audio.namesActive;
    final current = audio.nameIndex;
    final name = current == null ? null : divineNames[current];
    return Scaffold(
      appBar: AppBar(title: const Text('99 Names of Allah')),
      body: SafeArea(
        top: false,
        bottom: false,
        child: ScrollablePositionedList.separated(
          itemScrollController: _scroll,
          itemPositionsListener: _positions,
          padding: const EdgeInsets.only(bottom: Gap.xl),
          itemCount: divineNames.length,
          separatorBuilder: (_, _) =>
              const Divider(indent: Gap.page, endIndent: Gap.page),
          itemBuilder: (_, i) {
            final n = divineNames[i];
            return NameRow(
              number: i + 1,
              transliteration: n.transliteration,
              meaning: n.meaning,
              arabic: n.arabic,
              selected: i == current,
              onTap: widget.canPlay ? () => audio.playName(i) : null,
            );
          },
        ),
      ),
      bottomNavigationBar: !widget.canPlay
          ? null
          : MiniPlayer(
              title: name?.transliteration ?? 'Listen to all 99 names',
              reciter: name?.meaning ?? 'Or tap a name to hear it',
              error: active ? audio.error : null,
              isPlaying: active && audio.playing,
              isLoading: active && audio.loading,
              previousLabel: 'Previous name',
              nextLabel: 'Next name',
              onPrevious: current == null || current == 0
                  ? null
                  : () => audio.stepName(-1),
              onPlayPause: audio.toggleNames,
              onNext: current == null || current == divineNames.length - 1
                  ? null
                  : () => audio.stepName(1),
              addBottomInset: true,
            ),
    );
  }
}
