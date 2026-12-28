import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;

import '../../core/quran_repo.dart';
import '../../core/ui/app_widgets.dart';
import '../../core/ui/app_theme.dart';
import '../../data/juz_quarters.dart';
import '../shell.dart';

const _titles = [
  'From the start',
  'From the quarter',
  'From the half',
  'From the third quarter',
];

/// Lets the reader begin a juz at its start, quarter, half or third quarter.
Future<void> showJuzQuarters(BuildContext context, QuranRepo repo, int juz) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetHeader('Juz $juz'),
              for (final (i, (surah, ayah)) in juzQuarters[juz - 1].indexed)
                AppRow(
                  horizontalPadding: Gap.page,
                  leading: ExcludeSemantics(child: _Pie(i)),
                  title: _titles[i],
                  subtitle: '${repo.surah(surah).englishName}, ayah $ayah',
                  trailing: RowArabic(repo.surah(surah).shortArabicName),
                  onTap: () {
                    Navigator.pop(sheet);
                    openSurah(context, repo.surah(surah), ayah: ayah);
                  },
                ),
              const SizedBox(height: Gap.md),
            ],
          ),
        ),
      ),
    );

/// A circle filled as far as the juz has been passed.
class _Pie extends StatelessWidget {
  const _Pie(this.quarters);
  final int quarters;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(Gap.xl),
    painter: _PiePainter(quarters, Theme.of(context).colorScheme.primary),
  );
}

class _PiePainter extends CustomPainter {
  const _PiePainter(this.quarters, this.color);
  final int quarters;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final circle = (Offset.zero & size).deflate(1);
    canvas
      ..drawArc(
        circle.deflate(3),
        -math.pi / 2,
        quarters * math.pi / 2,
        true,
        Paint()..color = color,
      )
      ..drawOval(
        circle,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
  }

  @override
  bool shouldRepaint(_PiePainter old) =>
      old.quarters != quarters || old.color != color;
}
