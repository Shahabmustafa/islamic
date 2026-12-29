import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/auth/account.dart';
import '../../core/bead_sound.dart';
import '../../core/sync/account_sync.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../account/login_screen.dart';
import 'tasbih_bead_picker.dart';
import 'tasbih_bead_strand.dart';
import 'tasbih_bead_styles.dart';
import 'tasbih_feedback_sheet.dart';
import 'tasbih_history_screen.dart';
import 'tasbih_store.dart';
import 'tasbih_target_sheet.dart';

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen>
    with SingleTickerProviderStateMixin {
  SharedPreferences? _p;
  TasbihStore? _store;
  int _sel = 0;
  final Map<String, int> _counts = {};
  final Map<String, int> _targets = {};
  bool _vibrate = true;
  bool _sound = true;
  BeadStyle _beads = beadStyleById(null);

  /// Changes when the string has to start again from the saved count.
  int _restring = 0;
  late final AccountSync _sync = context.read<AccountSync>();
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  @override
  void dispose() {
    _sync.removeListener(_syncChanged);
    _pulse.dispose();
    super.dispose();
  }

  Dhikr get d => dhikrs[_sel];
  int get count => _counts[d.id] ?? 0;
  int get target => _targets[d.id] ?? d.defaultTarget;

  @override
  void initState() {
    super.initState();
    _sync.addListener(_syncChanged);
    BeadSound.prepare();
    SharedPreferences.getInstance().then((p) {
      if (mounted) _read(p);
    });
  }

  void _read(SharedPreferences p) => setState(() {
    _p = p;
    final store = _store = TasbihStore(p);
    for (final x in dhikrs) {
      _counts[x.id] = store.count(x);
      _targets[x.id] = store.target(x);
    }
    _vibrate = p.getBool('tasbih_vibrate') ?? true;
    _sound = p.getBool('tasbih_sound') ?? true;
    _beads = beadStyleById(p.getString('tasbih_beads'));
    _restring++;
  });

  /// Counts from another phone may have arrived. Without a change the string
  /// is left alone, so that it does not jump under the finger.
  void _syncChanged() {
    final p = _p, store = _store;
    if (p == null || store == null || _sync.busy) return;
    final changed =
        _beads.id != beadStyleById(p.getString('tasbih_beads')).id ||
        dhikrs.any(
          (x) =>
              _counts[x.id] != store.count(x) ||
              _targets[x.id] != store.target(x),
        );
    if (changed) _read(p);
  }

  bool _move(int by) {
    final store = _store;
    if (store == null) return false; // The saved count is not loaded yet.
    final next = count + by;
    if (next < 0) return false;
    setState(() => _counts[d.id] = next);
    store.change(d, count: next, by: by, now: DateTime.now());
    if (_sound) BeadSound.play();
    final roundDone = by > 0 && target > 0 && next % target == 0;
    if (roundDone) _pulse.forward(from: 0);
    if (_vibrate) {
      if (roundDone) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.selectionClick();
      }
    }
    return true;
  }

  void _openFeedback() => showTasbihFeedback(
    context,
    sound: _sound,
    vibrate: _vibrate,
    onSound: (on) {
      setState(() => _sound = on);
      _p?.setBool('tasbih_sound', on);
      if (on) BeadSound.play();
    },
    onVibrate: (on) {
      setState(() => _vibrate = on);
      _p?.setBool('tasbih_vibrate', on);
      if (on) HapticFeedback.selectionClick();
    },
  );

  Future<void> _chooseBeads() async {
    final picked = await showBeadPicker(context, _beads);
    if (picked == null || picked.id == _beads.id || !mounted) return;
    if (!await requireLogin(context, LoginFeature.beads) || !mounted) return;
    setState(() => _beads = picked);
    _p?.setString('tasbih_beads', picked.id);
  }

  Future<void> _editTarget() async {
    final picked = await showTargetSheet(context, target);
    if (picked == null || picked == target || !mounted) return;
    if (!await requireLogin(context, LoginFeature.tasbihTarget) || !mounted) {
      return;
    }
    setState(() {
      _targets[d.id] = picked;
      _restring++;
    });
    _store?.setTarget(d, picked);
  }

  void _openHistory() {
    final store = _store;
    if (store == null) return;
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => TasbihHistoryScreen(days: store.history()),
      ),
    );
  }

  void _reset() {
    setState(() {
      _counts[d.id] = 0;
      _restring++;
    });
    _store?.reset(d);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final target = this.target;
    final rounds = target > 0 ? count ~/ target : 0;
    final inRound = target > 0 ? count % target : count;
    final shown = target > 0 ? inRound : count;
    final left = target > 0 ? (inRound == 0 ? target : target - inRound) : 0;

    return Scaffold(
      appBar: AppBar(
        title: const ScreenTitle('Tasbih'),
        actions: [
          IconButton(
            tooltip: context.tr('History'),
            icon: const AppIcon(AppIcons.accessTime),
            onPressed: _openHistory,
          ),
          IconButton(
            tooltip: context.tr('Sound and vibration'),
            icon: const AppIcon(AppIcons.settings),
            onPressed: _openFeedback,
          ),
          IconButton(
            tooltip: context.tr('Reset'),
            icon: const AppIcon(AppIcons.restartAlt),
            onPressed: count == 0 ? null : _reset,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        // Scrolls when a small screen or a large font needs more height.
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: Gap.page - Gap.xs,
                    ),
                    child: Row(
                      children: [
                        for (var i = 0; i < dhikrs.length; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Gap.xs,
                            ),
                            child: ChoiceChip(
                              label: Text(dhikrs[i].label),
                              selected: i == _sel,
                              onSelected: (_) => setState(() => _sel = i),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Gap.page),
                    child: Column(
                      children: [
                        ArabicText(
                          d.arabic,
                          size: 32,
                          textAlign: TextAlign.center,
                        ),
                        Text(d.label, style: text.bodyMedium),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Gap.lg),
                    child: Column(
                      children: [
                        BeadStrand(
                          key: ValueKey('${d.id} $_restring'),
                          style: _beads,
                          start: inRound,
                          markerEvery: target > 0 ? target : 33,
                          count: count,
                          onMove: _move,
                          number: _number(shown),
                          target: _TargetButton(
                            target: target,
                            onPressed: _editTarget,
                          ),
                        ),
                        const SizedBox(height: Gap.sm),
                        BeadStyleButton(style: _beads, onPressed: _chooseBeads),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Gap.page,
                      0,
                      Gap.page,
                      Gap.lg,
                    ),
                    child: Row(
                      children: [
                        _Stat(label: 'Total', value: '$count'),
                        _Stat(
                          label: 'Rounds',
                          value: target > 0 ? '$rounds' : '–',
                        ),
                        if (target > 0) _Stat(label: 'Left', value: '$left'),
                      ],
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

  /// Grows and turns gold for a moment when a round is complete.
  Widget _number(int shown) {
    final cs = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, _) {
        final t = _pulse.isAnimating
            ? 1 - Curves.easeOut.transform(_pulse.value)
            : 0.0;
        return Transform.scale(
          scale: 1 + 0.12 * t,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$shown',
              maxLines: 1,
              style: text.headlineMedium?.copyWith(
                fontSize: 72,
                height: 1.2,
                color: Color.lerp(cs.primary, colors.gold, t),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// "of 33" under the number. Opens the sheet that changes it.
class _TargetButton extends StatelessWidget {
  const _TargetButton({required this.target, required this.onPressed});

  final int target;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = target > 0 ? 'of $target' : 'No limit';
    return TextButton(
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            semanticsLabel:
                '${context.tr(label)}, ${context.tr('Change target')}',
          ),
          const SizedBox(width: Gap.xs),
          const AppIcon(AppIcons.arrowDropDownRounded, size: 20),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label, value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: text.titleSmall?.copyWith(fontSize: 22, height: 1.3),
          ),
          Text(label, style: text.bodyMedium),
        ],
      ),
    );
  }
}
