import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import 'tasbih_bead_picker.dart';
import 'tasbih_bead_strand.dart';
import 'tasbih_bead_styles.dart';

class _Dhikr {
  const _Dhikr(this.id, this.arabic, this.label, this.target);
  final String id;
  final String arabic;
  final String label;
  final int target;
}

const _dhikrs = [
  _Dhikr('subhanallah', 'سُبْحَانَ اللَّهِ', 'SubhanAllah', 33),
  _Dhikr('alhamdulillah', 'الْحَمْدُ لِلَّهِ', 'Alhamdulillah', 33),
  _Dhikr('allahuakbar', 'اللَّهُ أَكْبَرُ', 'Allahu Akbar', 34),
  _Dhikr('istighfar', 'أَسْتَغْفِرُ اللَّهَ', 'Astaghfirullah', 100),
  _Dhikr('durood', 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ', 'Durood', 100),
  _Dhikr('kalima', 'لَا إِلَهَ إِلَّا اللَّهُ', 'La ilaha illallah', 100),
  _Dhikr('free', 'ذِكْر', 'Free counter', 0),
];

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen>
    with SingleTickerProviderStateMixin {
  SharedPreferences? _p;
  int _sel = 0;
  final Map<String, int> _counts = {};
  bool _vibrate = true;
  BeadStyle _beads = beadStyleById(null);

  /// Changes when the string has to start again from the saved count.
  int _restring = 0;
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  _Dhikr get d => _dhikrs[_sel];
  int get count => _counts[d.id] ?? 0;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() {
        _p = p;
        for (final x in _dhikrs) {
          _counts[x.id] = p.getInt('tasbih_${x.id}') ?? 0;
        }
        _vibrate = p.getBool('tasbih_vibrate') ?? true;
        _beads = beadStyleById(p.getString('tasbih_beads'));
        _restring++;
      });
    });
  }

  void _tap() {
    final next = count + 1;
    setState(() => _counts[d.id] = next);
    _p?.setInt('tasbih_${d.id}', next);
    final roundDone = d.target > 0 && next % d.target == 0;
    if (roundDone) _pulse.forward(from: 0);
    if (_vibrate) {
      if (roundDone) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.selectionClick();
      }
    }
  }

  Future<void> _chooseBeads() async {
    final picked = await showBeadPicker(context, _beads);
    if (picked == null || !mounted) return;
    setState(() => _beads = picked);
    _p?.setString('tasbih_beads', picked.id);
  }

  void _reset() {
    setState(() {
      _counts[d.id] = 0;
      _restring++;
    });
    _p?.setInt('tasbih_${d.id}', 0);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final target = d.target;
    final rounds = target > 0 ? count ~/ target : 0;
    final inRound = target > 0 ? count % target : count;
    final shown = target > 0 ? inRound : count;
    final left = target > 0 ? (inRound == 0 ? target : target - inRound) : 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasbih'),
        actions: [
          IconButton(
            tooltip: context.tr('Vibration'),
            icon: AppIcon(
              _vibrate ? AppIcons.vibration : AppIcons.phoneAndroid,
              color: _vibrate ? cs.primary : colors.muted,
            ),
            onPressed: () {
              setState(() => _vibrate = !_vibrate);
              _p?.setBool('tasbih_vibrate', _vibrate);
            },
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
                        for (var i = 0; i < _dhikrs.length; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Gap.xs,
                            ),
                            child: ChoiceChip(
                              label: Text(_dhikrs[i].label),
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
                          semanticValue: '$count',
                          onCount: _tap,
                          child: _number(shown, target),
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

  Widget _number(int shown, int target) {
    final cs = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Grows and turns gold for a moment when a round is complete.
        AnimatedBuilder(
          animation: _pulse,
          builder: (_, _) {
            final t = _pulse.isAnimating
                ? 1 - Curves.easeOut.transform(_pulse.value)
                : 0.0;
            return Transform.scale(
              scale: 1 + 0.12 * t,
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
            );
          },
        ),
        Text(
          target > 0 ? 'of $target' : 'tap to count',
          style: text.bodyLarge?.copyWith(color: colors.muted),
        ),
      ],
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
