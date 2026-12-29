import 'package:flutter/material.dart';

import '../../core/ui/app_theme.dart';
import '../../data/namaz_guide.dart';

/// A faceless outline of someone in a posture of the prayer. Decoration only:
/// the text next to it says the same.
class PostureFigure extends StatelessWidget {
  const PostureFigure(
    this.posture, {
    super.key,
    required this.size,
    required this.background,
  });

  final Posture posture;
  final double size;

  /// The color behind it. It parts the arm from the body.
  final Color background;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _PosturePainter(
        posture,
        body: Theme.of(context).colorScheme.primary,
        mat: AppColors.of(context).gold,
        background: background,
      ),
    ),
  );
}

/// Draws on a square of 100 by 100, with the ground at 94.
class _PosturePainter extends CustomPainter {
  const _PosturePainter(
    this.posture, {
    required this.body,
    required this.mat,
    required this.background,
  });

  final Posture posture;
  final Color body, mat, background;

  static const double _arm = 6.5;
  static const double _gap = 2.2;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 100);
    canvas.drawLine(
      const Offset(8, 96),
      const Offset(92, 96),
      Paint()
        ..color = mat
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    switch (posture) {
      case Posture.raisingHands:
        _stand(canvas);
        _limb(canvas, const [Offset(49, 31), Offset(57, 43), Offset(59, 19)]);
      case Posture.handsFolded:
        _stand(canvas);
        _limb(canvas, const [Offset(48, 31), Offset(43, 46), Offset(58, 48)]);
      case Posture.standing:
        _stand(canvas);
        _limb(canvas, const [Offset(49, 31), Offset(49, 45), Offset(51, 58)]);
      case Posture.ruku:
        _fill(canvas, [
          // Legs, then the straight back.
          const Offset(27, 94),
          const Offset(25, 42),
          const Offset(33, 36),
          const Offset(68, 36),
          const Offset(70, 49),
          const Offset(43, 53),
          const Offset(41, 94),
        ]);
        _limb(canvas, const [Offset(37, 91.5), Offset(47, 91.5)], width: 5);
        _head(canvas, const Offset(80, 42));
        _limb(canvas, const [Offset(65, 43), Offset(56, 58), Offset(43, 67)]);
      case Posture.sajda:
        _fill(canvas, [
          // Hips over the knees, the back going down to the head.
          const Offset(33, 91),
          const Offset(24, 60),
          const Offset(32, 53),
          const Offset(68, 72),
          const Offset(66, 84),
          const Offset(47, 78),
          const Offset(48, 91),
        ]);
        _limb(canvas, const [Offset(44, 90), Offset(17, 90)], width: 8);
        _limb(canvas, const [Offset(17, 90), Offset(14, 84)], width: 5);
        _head(canvas, const Offset(76, 85));
        _limb(canvas, const [
          Offset(63, 77),
          Offset(57, 87),
          Offset(70, 92),
        ], width: 5);
      case Posture.sitting:
        _fill(canvas, [
          const Offset(33, 80),
          const Offset(32, 50),
          const Offset(37, 41),
          const Offset(48, 41),
          const Offset(53, 52),
          const Offset(53, 80),
        ]);
        _limb(canvas, const [Offset(41, 79), Offset(69, 82)], width: 13);
        _limb(canvas, const [Offset(68, 90.5), Offset(27, 90.5)], width: 7);
        _limb(canvas, const [Offset(27, 90), Offset(23, 82)], width: 5);
        _head(canvas, const Offset(45, 28));
        _limb(canvas, const [Offset(43, 48), Offset(44, 64), Offset(62, 73)]);
      case Posture.salam:
        // From the front, with an arrow to each side.
        _fill(canvas, [
          const Offset(34, 84),
          const Offset(33, 50),
          const Offset(40, 42),
          const Offset(60, 42),
          const Offset(67, 50),
          const Offset(66, 84),
        ]);
        _limb(canvas, const [Offset(26, 87), Offset(74, 87)], width: 13);
        _limb(canvas, const [Offset(37, 51), Offset(33, 66), Offset(37, 80)]);
        _limb(canvas, const [Offset(63, 51), Offset(67, 66), Offset(63, 80)]);
        _head(canvas, const Offset(50, 28));
        _arrow(canvas);
    }
  }

  void _stand(Canvas canvas) {
    _fill(canvas, const [
      Offset(41, 91),
      Offset(39, 34),
      Offset(43, 25),
      Offset(53, 25),
      Offset(58, 35),
      Offset(58, 91),
    ]);
    _limb(canvas, const [Offset(45, 91.5), Offset(62, 91.5)], width: 5);
    _head(canvas, const Offset(50, 13));
  }

  void _head(Canvas canvas, Offset center) =>
      canvas.drawCircle(center, 8.5, Paint()..color = body);

  void _arrow(Canvas canvas) {
    final paint = Paint()
      ..color = mat
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(30, 17)
        ..quadraticBezierTo(50, 5, 70, 17)
        ..moveTo(63, 18)
        ..lineTo(70, 17)
        ..lineTo(68.5, 10)
        ..moveTo(37, 18)
        ..lineTo(30, 17)
        ..lineTo(31.5, 10),
      paint,
    );
  }

  /// A closed shape with soft corners.
  void _fill(Canvas canvas, List<Offset> points) {
    final path = Path()..addPolygon(points, true);
    canvas.drawPath(path, Paint()..color = body);
    canvas.drawPath(
      path,
      Paint()
        ..color = body
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  /// A bent line, parted from what is behind it.
  void _limb(Canvas canvas, List<Offset> points, {double width = _arm}) {
    final path = Path()..addPolygon(points, false);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      path,
      paint
        ..color = background
        ..strokeWidth = width + 2 * _gap,
    );
    canvas.drawPath(
      path,
      paint
        ..color = body
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(_PosturePainter old) =>
      old.posture != posture ||
      old.body != body ||
      old.mat != mat ||
      old.background != background;
}
