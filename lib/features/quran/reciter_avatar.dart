import 'package:flutter/material.dart';

import '../../core/ui/app_theme.dart';
import '../../data/reciters.dart';

/// Round portrait of a reciter. Without a free-licence photo it is a plain
/// tinted circle with Arabic initials. To add a photo, save it as
/// `assets/reciters/<id>.jpg` and set [Reciter.photoCredit].
class ReciterAvatar extends StatelessWidget {
  const ReciterAvatar(this.reciter, {super.key, this.size = 48});
  final Reciter reciter;
  final double size;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tint = HSLColor.fromAHSL(
      1,
      reciter.hue.toDouble(),
      0.35,
      dark ? 0.28 : 0.32,
    ).toColor();
    final initials = ColoredBox(
      color: tint,
      child: Center(
        child: Text(
          reciter.monogram,
          textDirection: TextDirection.rtl,
          textScaler: TextScaler.noScaling, // must fit the circle
          style: TextStyle(
            fontFamily: AppTheme.displayFont,
            fontSize: size * 0.34,
            height: 1,
            leadingDistribution: TextLeadingDistribution.even,
            color: Colors.white,
          ),
        ),
      ),
    );
    final photo = reciter.photo;
    return ExcludeSemantics(
      child: ClipOval(
        child: SizedBox.square(
          dimension: size,
          child: photo == null
              ? initials
              : Image.asset(
                  photo,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (_, _, _) => initials,
                ),
        ),
      ),
    );
  }
}
