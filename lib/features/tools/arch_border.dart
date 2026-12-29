import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A pointed arch that stands on the ground.
class ArchBorder extends ShapeBorder {
  const ArchBorder({this.side = BorderSide.none});

  final BorderSide side;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  Path _path(Rect r) {
    // Where the straight sides end and the curves begin.
    final spring = r.top + math.min(r.width * 0.62, r.height * 0.6);
    final rise = spring - r.top;
    return Path()
      ..moveTo(r.left, r.bottom)
      ..lineTo(r.left, spring)
      ..cubicTo(
        r.left,
        spring - rise * 0.6,
        r.center.dx - r.width * 0.16,
        r.top + rise * 0.18,
        r.center.dx,
        r.top,
      )
      ..cubicTo(
        r.center.dx + r.width * 0.16,
        r.top + rise * 0.18,
        r.right,
        spring - rise * 0.6,
        r.right,
        spring,
      )
      ..lineTo(r.right, r.bottom)
      ..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side == BorderSide.none) return;
    canvas.drawPath(_path(rect.deflate(side.width / 2)), side.toPaint());
  }

  @override
  ShapeBorder scale(double t) => ArchBorder(side: side.scale(t));
}

/// The direction in which a name is written, whatever the app language.
TextDirection nameDirection(String name) {
  // The first letter decides: Arabic script and Hebrew run from the right.
  final letter = RegExp(r'\p{L}', unicode: true).stringMatch(name) ?? '';
  return RegExp(r'[\u0590-\u08FF\uFB1D-\uFEFC]').hasMatch(letter)
      ? TextDirection.rtl
      : TextDirection.ltr;
}
