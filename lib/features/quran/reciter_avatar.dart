import 'package:flutter/material.dart';

import '../../core/ui/app_theme.dart';
import '../../data/reciters.dart';

/// Round portrait of a reciter. Without a free-licence photo it is a plain
/// green circle with Arabic initials. To add a photo, save it as
/// `assets/reciters/<id>.jpg` and set [Reciter.photoCredit].
class ReciterAvatar extends StatelessWidget {
  const ReciterAvatar(this.reciter, {super.key, this.size = 48});
  final Reciter reciter;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final initials = ColoredBox(
      color: colors.brandCard,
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
            color: colors.goldOnBrandCard,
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
