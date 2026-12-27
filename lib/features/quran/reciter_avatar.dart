import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/reciters.dart';

/// Round portrait stand-in for a reciter: tinted gradient, gold ring and Arabic monogram.
/// Drop a photo at `assets/reciters/<id>.jpg` and list it in pubspec to have it shown instead.
class ReciterAvatar extends StatelessWidget {
  const ReciterAvatar(this.reciter, {super.key, this.size = 56, this.playing = false});
  final Reciter reciter;
  final double size;
  final bool playing;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final h = reciter.hue.toDouble();
    final top = HSLColor.fromAHSL(1, h, 0.38, p.dark ? 0.34 : 0.42).toColor();
    final bottom = HSLColor.fromAHSL(1, h, 0.45, p.dark ? 0.18 : 0.26).toColor();
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.04),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: p.gold, width: playing ? 2.4 : 1.4),
        boxShadow: playing
            ? [BoxShadow(color: p.gold.withValues(alpha: 0.35), blurRadius: size * 0.3)]
            : null,
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/reciters/${reciter.id}.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [top, bottom],
              ),
            ),
            child: Center(
              child: Text(
                reciter.monogram,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: kArabicFont,
                  fontSize: size * 0.34,
                  color: Colors.white.withValues(alpha: 0.95),
                  height: 1.2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
