import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme.dart';
import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/ui.dart';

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
    final p = context.pal;
    final cs = Theme.of(context).colorScheme;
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
              color: _vibrate ? p.accent : p.muted,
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
        child: Column(
          children: [
            SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (var i = 0; i < _dhikrs.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(_dhikrs[i].label),
                        selected: i == _sel,
                        onSelected: (_) => setState(() => _sel = i),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Panel(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Column(
                  key: ValueKey(d.id),
                  children: [
                    Text(
                      d.arabic,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: kArabicFont,
                        fontSize: 32,
                        height: 1.7,
                        color: p.ink,
                      ),
                    ),
                    const Ornament(
                      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    ),
                    Text(
                      d.label,
                      style: TextStyle(
                        fontSize: 14,
                        letterSpacing: 0.4,
                        color: p.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            AnimatedBuilder(
              animation: _pulse,
              builder: (_, _) {
                final t = Curves.easeOut.transform(_pulse.value);
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (_) => setState(() => _down = true),
                  onTapCancel: () => setState(() => _down = false),
                  onTapUp: (_) => setState(() => _down = false),
                  onTap: _tap,
                  child: SizedBox(
                    width: 288,
                    height: 288,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (_pulse.isAnimating)
                          Container(
                            width: 240 + 48 * t,
                            height: 240 + 48 * t,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: p.gold.withValues(alpha: 0.7 * (1 - t)),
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
                              track: p.line,
                              active: p.gold,
                              tick: p.muted.withValues(alpha: 0.45),
                            ),
                          ),
                        ),
                        AnimatedScale(
                          scale: _down ? 0.94 : 1,
                          duration: const Duration(milliseconds: 110),
                          curve: Curves.easeOut,
                          child: Container(
                            width: 226,
                            height: 226,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                center: const Alignment(-0.35, -0.45),
                                radius: 1.05,
                                colors: [
                                  Color.lerp(cs.primary, Colors.white, 0.18)!,
                                  cs.primary,
                                  Color.lerp(cs.primary, Colors.black, 0.28)!,
                                ],
                                stops: const [0, 0.55, 1],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: cs.primary.withValues(
                                    alpha: p.dark ? 0.35 : 0.32,
                                  ),
                                  blurRadius: _down ? 14 : 30,
                                  offset: Offset(0, _down ? 4 : 12),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 160),
                                  transitionBuilder: (c, a) => ScaleTransition(
                                    scale: Tween(begin: 0.85, end: 1.0)
                                        .animate(a),
                                    child: FadeTransition(opacity: a, child: c),
                                  ),
                                  child: Text(
                                    '$shown',
                                    key: ValueKey('$shown${d.id}'),
                                    style: TextStyle(
                                      fontFamily: kSerif,
                                      color: cs.onPrimary,
                                      fontSize: 82,
                                      height: 1.1,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  target > 0 ? 'of $target' : 'tap to count',
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: cs.onPrimary.withValues(alpha: 0.78),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const Spacer(),
            Panel(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    _Stat(label: 'Total', value: '$count'),
                    VerticalDivider(width: 1, color: p.line),
                    if (target > 0) ...[
                      _Stat(label: 'Rounds', value: '$rounds'),
                      VerticalDivider(width: 1, color: p.line),
                      _Stat(label: 'Left', value: '$left'),
                    ] else
                      _Stat(label: 'Rounds', value: '–'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label, value;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: kSerif,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            trUpper(label),
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w700,
              color: p.muted,
            ),
          ),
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
