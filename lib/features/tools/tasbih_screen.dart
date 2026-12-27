import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';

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
  bool _down = false;
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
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
      });
    });
  }

  void _tap() {
    final next = count + 1;
    setState(() => _counts[d.id] = next);
    _p?.setInt('tasbih_${d.id}', next);
    if (_vibrate) {
      if (d.target > 0 && next % d.target == 0) {
        _pulse.forward(from: 0);
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.selectionClick();
      }
    }
  }

  void _reset() {
    setState(() => _counts[d.id] = 0);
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
    final progress = target > 0
        ? (count > 0 && inRound == 0 ? 1.0 : inRound / target)
        : 0.0;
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
                    child: _counter(
                      shown: shown,
                      target: target,
                      progress: progress,
                      inRound: inRound,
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

  Widget _counter({
    required int shown,
    required int target,
    required double progress,
    required int inRound,
  }) {
    final cs = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);
    final size = (MediaQuery.sizeOf(context).shortestSide - 2 * Gap.page).clamp(
      200.0,
      288.0,
    );
    final disc = size - 62;
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, _) {
        final t = Curves.easeOut.transform(_pulse.value);
        return Semantics(
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _down = true),
            onTapCancel: () => setState(() => _down = false),
            onTapUp: (_) => setState(() => _down = false),
            onTap: _tap,
            child: SizedBox.square(
              dimension: size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (_pulse.isAnimating)
                    Container(
                      width: disc + (size - disc) * t,
                      height: disc + (size - disc) * t,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.gold.withValues(alpha: 0.7 * (1 - t)),
                          width: 3,
                        ),
                      ),
                    ),
                  SizedBox.expand(
                    child: CustomPaint(
                      painter: _RingPainter(
                        progress: progress,
                        ticks: target > 0 && target <= 100 ? target : 0,
                        done: inRound,
                        track: colors.hairline,
                        active: colors.gold,
                        tick: colors.controlBorder,
                      ),
                    ),
                  ),
                  AnimatedScale(
                    scale: _down ? 0.95 : 1,
                    duration: const Duration(milliseconds: 110),
                    curve: Curves.easeOut,
                    child: Container(
                      width: disc,
                      height: disc,
                      padding: const EdgeInsets.all(Gap.xl),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: cs.primary,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$shown',
                              style: TextStyle(
                                color: cs.onPrimary,
                                fontSize: 72,
                                height: 1.2,
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            Text(
                              target > 0 ? 'of $target' : 'tap to count',
                              style: TextStyle(
                                fontSize: 16,
                                color: cs.onPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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

/// Track + gold progress arc, with one small bead mark per count in the round.
class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.ticks,
    required this.done,
    required this.track,
    required this.active,
    required this.tick,
  });
  final double progress;
  final int ticks, done;
  final Color track, active, tick;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 8;
    final rect = Rect.fromCircle(center: c, radius: r);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawCircle(c, r, base);
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        base..color = active,
      );
    }
    if (ticks > 0) {
      final dot = Paint()..style = PaintingStyle.fill;
      for (var i = 0; i < ticks; i++) {
        final a = -math.pi / 2 + 2 * math.pi * i / ticks;
        final pos = c + Offset(math.cos(a), math.sin(a)) * (r - 14);
        dot.color = i < done ? active : tick;
        canvas.drawCircle(pos, i < done ? 1.8 : 1.3, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) =>
      o.progress != progress ||
      o.ticks != ticks ||
      o.done != done ||
      o.track != track ||
      o.active != active;
}
