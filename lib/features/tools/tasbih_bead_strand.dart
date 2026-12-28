import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart' hide Text;

import '../../core/l10n.dart';
import '../../core/ui/app_theme.dart';
import 'tasbih_bead_renderer.dart';
import 'tasbih_bead_styles.dart';

/// Where each bead sits on the string.
///
/// The string has no end. [position] is how many beads have crossed from left
/// to right, so it falls by one with each count; its fraction is the bead that is crossing now. Everything follows
/// from that one number, so quick taps blend instead of jumping.
@visibleForTesting
class StrandLayout {
  const StrandLayout({required this.bead, required this.gap});

  /// Bead diameter.
  final double bead;

  /// Distance between the two resting beads beside the open string.
  final double gap;

  /// Distance of a bead from the middle, along the string. Left is negative.
  double offsetOf(int id, double position) {
    final n = position.floor();
    final moved = gap * (position - n);
    if (id == n) return moved - gap / 2;
    if (id > n) {
      // Left group: follows the crossing bead until the next one is in place.
      return -gap / 2 - (id - n) * bead + math.min(bead, moved);
    }
    // Right group: pushed along by the bead that arrives.
    return gap / 2 + (n - id - 1) * bead + math.max(0.0, bead - (gap - moved));
  }
}

/// A string of tasbih beads. A tap on the right half brings a bead to the left
/// and counts one. A tap on the left half sends it back and takes one away.
class BeadStrand extends StatefulWidget {
  const BeadStrand({
    super.key,
    required this.style,
    required this.start,
    required this.markerEvery,
    required this.count,
    required this.onMove,
    required this.number,
    required this.target,
  });

  final BeadStyle style;

  /// Beads already counted in this round.
  final int start;

  /// Every such bead is a metal marker, like the divider on a real tasbih.
  final int markerEvery;

  /// Read out by a screen reader.
  final int count;

  /// Adds 1 or -1 to the count. Returns false when the bead has to stay.
  final bool Function(int by) onMove;

  /// The count above the string. A tap on it counts too.
  final Widget number;

  /// The button between the number and the string.
  final Widget target;

  @override
  State<BeadStrand> createState() => _BeadStrandState();
}

class _BeadStrandState extends State<BeadStrand>
    with SingleTickerProviderStateMixin {
  static const _dragDistance = 28.0;

  late int _target = -widget.start;
  late final AnimationController _position = AnimationController.unbounded(
    vsync: this,
    value: -widget.start.toDouble(),
  );
  List<ui.Image>? _images, _marker;
  double _dragged = 0;
  bool _dragCounted = false;

  @override
  void initState() {
    super.initState();
    _loadImages();
  }

  @override
  void didUpdateWidget(BeadStrand old) {
    super.didUpdateWidget(old);
    if (old.style.id != widget.style.id) _loadImages();
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  /// Gold, or silver on strings where a gold bead would not stand out.
  BeadStyle get _markerStyle => beadStyleById(switch (widget.style.id) {
    'metal_gold' ||
    'metal_copper' ||
    'amber_honey' ||
    'amber_butter' ||
    'crystal_topaz' ||
    'tiger_gold' => 'metal_silver',
    _ => 'metal_gold',
  });

  void _loadImages() {
    final style = widget.style;
    _images = BeadImages.ready(style);
    _marker = BeadImages.ready(_markerStyle);
    if (_images != null && _marker != null) return;
    unawaited(
      Future.wait([BeadImages.load(style), BeadImages.load(_markerStyle)]).then(
        (loaded) {
          if (!mounted || widget.style.id != style.id) return;
          setState(() {
            _images = loaded[0];
            _marker = loaded[1];
          });
        },
      ),
    );
  }

  void _move(int by) {
    if (!widget.onMove(by)) return;
    _target -= by;
    if (MediaQuery.disableAnimationsOf(context)) {
      _position.value = _target.toDouble();
    } else {
      _position.animateTo(
        _target.toDouble(),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _drag(DragUpdateDetails details) {
    if (_dragCounted) return;
    _dragged += details.delta.dx;
    if (_dragged.abs() < _dragDistance) return;
    _dragCounted = true; // One bead per swipe.
    _move(_dragged < 0 ? 1 : -1); // The bead goes where the finger goes.
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final bead = (width * 0.16).clamp(kTouchTarget, 76.0);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapUp: (d) =>
          _move(d.localPosition.dx < context.size!.width / 2 ? -1 : 1),
      onHorizontalDragStart: (_) {
        _dragged = 0;
        _dragCounted = false;
      },
      onHorizontalDragUpdate: _drag,
      child: Column(
        children: [
          ExcludeSemantics(child: widget.number),
          widget.target,
          Semantics(
            container: true,
            button: true,
            label: context.tr('Count one bead'),
            value: '${widget.count}',
            onTap: () => _move(1),
            increasedValue: '${widget.count + 1}',
            onIncrease: () => _move(1),
            decreasedValue: widget.count > 0 ? '${widget.count - 1}' : null,
            onDecrease: widget.count > 0 ? () => _move(-1) : null,
            child: SizedBox(
              width: double.infinity,
              height: _StrandPainter.heightFor(width, bead),
              child: CustomPaint(
                painter: _StrandPainter(
                  position: _position,
                  images: _images,
                  marker: _marker,
                  markerEvery: widget.markerEvery,
                  fallback: Color(0xFF000000 | widget.style.base),
                  cord: colors.controlBorder,
                  shadow: Theme.of(context).colorScheme.shadow,
                  layout: StrandLayout(bead: bead, gap: bead * 2.6),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StrandPainter extends CustomPainter {
  _StrandPainter({
    required this.position,
    required this.images,
    required this.marker,
    required this.markerEvery,
    required this.fallback,
    required this.cord,
    required this.shadow,
    required this.layout,
  }) : super(repaint: position);

  final Animation<double> position;
  final List<ui.Image>? images, marker;
  final int markerEvery;
  final Color fallback, cord, shadow;
  final StrandLayout layout;

  /// The string hangs as part of a large circle.
  static double _radius(double width) => math.min(width, 480) * 1.25;

  static double _sag(double width) {
    final r = _radius(width);
    final half = math.min(width / 2, r * 0.8);
    return r - math.sqrt(r * r - half * half);
  }

  static double heightFor(double width, double bead) =>
      _sag(width) + bead * 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final d = layout.bead;
    final r = _radius(size.width);
    final center = Offset(size.width / 2, size.height - d * 0.8 - r);
    Offset at(double along) =>
        center + Offset(math.sin(along / r), math.cos(along / r)) * r;

    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = cord,
    );

    final p = position.value;
    final n = p.floor();
    final perSide = (size.width / 2 / d).ceil() + 1;
    final spots = [
      for (var id = n - perSide; id <= n + perSide; id++)
        (id, at(layout.offsetOf(id, p))),
    ];

    final shade = Paint()
      ..color = shadow.withValues(alpha: 0.22)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, d * 0.07);
    for (final (_, c) in spots) {
      canvas.drawOval(
        Rect.fromCenter(
          center: c + Offset(d * 0.05, d * 0.13),
          width: d * 0.94,
          height: d * 0.92,
        ),
        shade,
      );
    }

    final paint = Paint()..filterQuality = FilterQuality.medium;
    for (final (id, c) in spots) {
      final set = id % markerEvery == 0 ? marker : images;
      if (set == null) {
        // Shown for the few frames before the bead has been drawn.
        canvas.drawCircle(c, d / 2, Paint()..color = fallback);
        continue;
      }
      final image = set[id % set.length];
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        Rect.fromCircle(center: c, radius: d / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StrandPainter o) =>
      o.position != position ||
      o.images != images ||
      o.marker != marker ||
      o.markerEvery != markerEvery ||
      o.cord != cord ||
      o.fallback != fallback ||
      o.layout.bead != layout.bead;
}
