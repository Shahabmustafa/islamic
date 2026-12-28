import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;

import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';

/// The drawn parts of a mushaf page: border, surah panel and page number.
/// All shapes are our own geometry, so there is no artwork to license.
abstract final class MushafOrnament {
  /// Width of the patterned border.
  static const double band = 10;

  /// Height of the page number, which sits on the lower border.
  static const double number = 24;

  static const double rule = 1;
  static const double fineRule = 0.6;

  /// Distance from the band to the fine rule inside it.
  static const double fineRuleInset = 2.5;
}

/// The three colors of an illuminated page.
@immutable
class OrnamentColors {
  const OrnamentColors({
    required this.ground,
    required this.gold,
    required this.paper,
  });

  factory OrnamentColors.of(BuildContext context) {
    final colors = AppColors.of(context);
    return OrnamentColors(
      ground: colors.brandCard,
      gold: colors.goldOnBrandCard,
      paper: Theme.of(context).colorScheme.surface,
    );
  }

  final Color ground;
  final Color gold;
  final Color paper;

  Paint line(double width) => Paint()
    ..color = gold
    ..style = PaintingStyle.stroke
    ..strokeWidth = width;

  Paint get fill => Paint()..color = gold;

  @override
  bool operator ==(Object other) =>
      other is OrnamentColors &&
      other.ground == ground &&
      other.gold == gold &&
      other.paper == paper;

  @override
  int get hashCode => Object.hash(ground, gold, paper);
}

/// Two strands that cross each other, with a bead in every eye.
/// Runs from the origin along the x axis.
void _braid(
  Canvas canvas,
  OrnamentColors colors, {
  required double length,
  required double amplitude,
}) {
  final eyes = math.max(1, (length / (amplitude * 4.6)).round());
  final step = length / eyes;
  final over = Path()..moveTo(0, 0);
  final under = Path()..moveTo(0, 0);
  for (var i = 0; i < eyes; i++) {
    final x = i * step;
    final side = i.isEven ? 1.0 : -1.0;
    // A cubic reaches three quarters of the height of its control points.
    final y = amplitude * side * 4 / 3;
    over.cubicTo(x + step * .35, -y, x + step * .65, -y, x + step, 0);
    under.cubicTo(x + step * .35, y, x + step * .65, y, x + step, 0);
    canvas.drawCircle(Offset(x + step / 2, 0), amplitude * .34, colors.fill);
  }
  final pen = colors.line(math.max(MushafOrnament.rule, amplitude * .16));
  canvas
    ..drawPath(over, pen)
    ..drawPath(under, pen);
}

/// An eight-pointed star, the sign that also marks a quarter of a hizb.
void _star(Canvas canvas, OrnamentColors colors, Offset center, double radius) {
  final path = Path();
  final inner = radius * .765; // where the two squares of the star cross
  for (var i = 0; i < 16; i++) {
    final r = i.isEven ? radius : inner;
    final a = i * math.pi / 8;
    final p = center + Offset(math.cos(a) * r, math.sin(a) * r);
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  canvas
    ..drawPath(path..close(), colors.fill)
    ..drawCircle(center, radius * .42, Paint()..color = colors.ground)
    ..drawCircle(center, radius * .18, colors.fill);
}

/// A field with pointed ends, as used for titles in printed mushafs.
Path _cartouche(Rect r) {
  final tip = math.min(r.height * .55, r.width * .15);
  return Path()
    ..moveTo(r.left, r.center.dy)
    ..quadraticBezierTo(r.left + tip * .55, r.center.dy, r.left + tip, r.top)
    ..lineTo(r.right - tip, r.top)
    ..quadraticBezierTo(r.right - tip * .55, r.center.dy, r.right, r.center.dy)
    ..quadraticBezierTo(
      r.right - tip * .55,
      r.center.dy,
      r.right - tip,
      r.bottom,
    )
    ..lineTo(r.left + tip, r.bottom)
    ..quadraticBezierTo(r.left + tip * .55, r.center.dy, r.left, r.center.dy)
    ..close();
}

/// The border around the text, with paper inside it.
class MushafFramePainter extends CustomPainter {
  const MushafFramePainter(this.colors);
  final OrnamentColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    const band = MushafOrnament.band;
    final outer = Offset.zero & size;
    final inner = outer.deflate(band);
    canvas
      ..drawRect(outer, Paint()..color = colors.ground)
      ..drawRect(inner, Paint()..color = colors.paper)
      ..drawRect(
        outer.deflate(MushafOrnament.rule / 2),
        colors.line(MushafOrnament.rule),
      )
      ..drawRect(inner, colors.line(MushafOrnament.rule))
      ..drawRect(
        inner.deflate(MushafOrnament.fineRuleInset),
        colors.line(MushafOrnament.fineRule),
      );

    void side(Offset from, double turn, double length) {
      canvas
        ..save()
        ..translate(from.dx, from.dy)
        ..rotate(turn);
      _braid(canvas, colors, length: length, amplitude: band * .24);
      canvas.restore();
    }

    const half = band / 2;
    final across = size.width - 2 * band, down = size.height - 2 * band;
    side(const Offset(band, half), 0, across);
    side(Offset(band, size.height - half), 0, across);
    side(const Offset(half, band), math.pi / 2, down);
    side(Offset(size.width - half, band), math.pi / 2, down);
    for (final corner in [
      const Offset(half, half),
      Offset(size.width - half, half),
      Offset(half, size.height - half),
      Offset(size.width - half, size.height - half),
    ]) {
      _star(canvas, colors, corner, half * .8);
    }
  }

  @override
  bool shouldRepaint(MushafFramePainter old) => old.colors != colors;
}

/// The ruled lines under the text. They lie behind it, so that a mark that
/// reaches over the edge of its line stays whole.
class MushafRulesPainter extends CustomPainter {
  const MushafRulesPainter({
    required this.color,
    required this.rowHeight,
    required this.ruled,
    required this.overhang,
  });

  final Color color;
  final double rowHeight;

  /// For each row from the top, whether a line is drawn under it.
  final List<bool> ruled;

  /// How far the lines run past the text, to meet the border.
  final double overhang;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..strokeWidth = MushafOrnament.fineRule;
    for (final (i, on) in ruled.indexed) {
      if (!on) continue;
      final y = rowHeight * (i + 1);
      canvas.drawLine(
        Offset(-overhang, y),
        Offset(size.width + overhang, y),
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(MushafRulesPainter old) =>
      old.color != color ||
      old.rowHeight != rowHeight ||
      old.overhang != overhang ||
      !listEquals(old.ruled, ruled);
}

/// The panel that opens a surah. [text] stands on paper in the middle.
class MushafPanel extends StatelessWidget {
  const MushafPanel(this.text, {super.key, required this.size});

  final String text;

  /// Font size of the text; it gets smaller where the panel is too low.
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _PanelPainter(OrnamentColors.of(context)),
    child: Center(
      child: FractionallySizedBox(
        widthFactor: _PanelPainter.textWidth,
        heightFactor: .74,
        child: MushafLabel(
          text,
          size: size,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    ),
  );
}

class _PanelPainter extends CustomPainter {
  const _PanelPainter(this.colors);
  final OrnamentColors colors;

  static const double fieldWidth = .62;
  static const double textWidth = .44;

  @override
  void paint(Canvas canvas, Size size) {
    final panel = Offset.zero & size;
    final center = panel.center;
    canvas
      ..drawRect(panel, Paint()..color = colors.ground)
      ..drawRect(
        panel.deflate(MushafOrnament.rule / 2),
        colors.line(MushafOrnament.rule),
      )
      ..drawRect(panel.deflate(3), colors.line(MushafOrnament.fineRule));

    final side = size.width * (1 - fieldWidth) / 2;
    // Large enough to be seen, small enough to leave the star its room.
    final amplitude = math.min(size.height * .17, side * .12);
    final star = math.min(size.height * .3, side * .24);
    for (final x in [0.0, size.width - side]) {
      final middle = x + side / 2;
      canvas
        ..save()
        ..clipRect(panel.deflate(3))
        ..translate(x + 3, center.dy);
      _braid(canvas, colors, length: side - 6, amplitude: amplitude);
      canvas.restore();
      canvas.drawCircle(
        Offset(middle, center.dy),
        star * 1.2,
        Paint()..color = colors.ground,
      );
      _star(canvas, colors, Offset(middle, center.dy), star);
    }

    final field = _cartouche(
      Rect.fromCenter(
        center: center,
        width: size.width * fieldWidth,
        height: size.height - 8,
      ),
    );
    canvas
      ..drawPath(field, Paint()..color = colors.paper)
      ..drawPath(field, colors.line(MushafOrnament.rule));
  }

  @override
  bool shouldRepaint(_PanelPainter old) => old.colors != colors;
}

/// The page number on the lower border.
class MushafPageNumber extends StatelessWidget {
  const MushafPageNumber(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _NumberPainter(
      paper: Theme.of(context).colorScheme.surface,
      outline: Theme.of(context).colorScheme.primary,
    ),
    child: SizedBox(
      width: MushafOrnament.number * 3,
      height: MushafOrnament.number,
      child: MushafLabel(
        text,
        size: 15,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}

class _NumberPainter extends CustomPainter {
  const _NumberPainter({required this.paper, required this.outline});
  final Color paper;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final field = _cartouche(Offset.zero & size);
    canvas
      ..drawPath(field, Paint()..color = paper)
      ..drawPath(
        field,
        Paint()
          ..color = outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = MushafOrnament.rule * 1.5,
      );
  }

  @override
  bool shouldRepaint(_NumberPainter old) =>
      old.paper != paper || old.outline != outline;
}

/// Arabic that belongs to the page. Its size follows the page, not the text
/// size of the phone, and it shrinks instead of leaving its field.
class MushafLabel extends StatelessWidget {
  const MushafLabel(this.text, {super.key, required this.size, this.color});

  final String text;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: ArabicText(text, size: size, color: color, height: 1.7),
    ),
  );
}
