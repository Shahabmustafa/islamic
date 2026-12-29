import 'package:flutter/material.dart' hide Text;

import '../app_icon.dart';
import '../app_icons.dart';
import '../l10n.dart';
import 'app_theme.dart';

/// Height of the small buttons. The touch target around them is larger.
const double kSmallControl = 40;

/// A short action inside a screen, such as "Directions" on a masjid row. The
/// main action of a screen is a [FilledButton].
class SmallButton extends StatelessWidget {
  const SmallButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.leading,
    this.opensMenu = false,
    this.maxLines = 2,
    this.semanticsLabel,
  });

  final String label;

  /// null disables the button.
  final VoidCallback? onPressed;

  /// One of [AppIcons].
  final String? icon;

  /// Replaces [icon] when the button starts with something else.
  final Widget? leading;

  /// Adds the arrow of a button that opens a list of choices.
  final bool opensMenu;
  final int maxLines;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final start = leading ?? (icon == null ? null : AppIcon(icon!, size: 18));
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: AppColors.of(context).tonal,
        foregroundColor: Theme.of(context).colorScheme.primary,
        minimumSize: const Size(kTouchTarget, kSmallControl),
        padding: EdgeInsetsDirectional.fromSTEB(
          Gap.md,
          Gap.xs,
          opensMenu ? Gap.sm : Gap.md,
          Gap.xs,
        ),
        textStyle: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(fontSize: 14),
        tapTargetSize: MaterialTapTargetSize.padded,
        visualDensity: VisualDensity.standard,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (start != null) ...[start, const SizedBox(width: Gap.sm)],
          Flexible(
            child: Text(
              label,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              semanticsLabel: semanticsLabel,
            ),
          ),
          if (opensMenu) ...[
            const SizedBox(width: Gap.xs),
            const AppIcon(AppIcons.arrowDropDownRounded, size: 18),
          ],
        ],
      ),
    );
  }
}

/// Every button that is only an icon, except those of the audio players.
/// Draws 40dp and can be touched on 48dp.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.flush = 0,
  });

  /// One of [AppIcons].
  final String icon;
  final String tooltip;

  /// null disables the button.
  final VoidCallback? onPressed;

  /// Defaults to the brand green.
  final Color? color;

  /// The button is drawn this far toward the end of the line, so that its edge
  /// meets the margin instead of its touch target. See [toStart], [toEnd].
  final double flush;

  static const double toEnd = (kTouchTarget - kSmallControl) / 2;
  static const double toStart = -toEnd;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Transform.translate(
      offset: Offset(rtl ? -flush : flush, 0),
      child: IconButton(
        tooltip: context.tr(tooltip),
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: colors.tonal,
          disabledBackgroundColor: Colors.transparent,
          foregroundColor: color ?? Theme.of(context).colorScheme.primary,
          disabledForegroundColor: colors.controlBorder,
          fixedSize: const Size.square(kSmallControl),
          minimumSize: const Size.square(kSmallControl),
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Corner.control),
          ),
          tapTargetSize: MaterialTapTargetSize.padded,
          visualDensity: VisualDensity.standard,
        ),
        icon: AppIcon(icon, size: 22),
      ),
    );
  }
}

/// The look of a "choose one" control: a track with a filled segment that
/// slides to the chosen label. Touch and semantics belong to the parent.
class SegmentTrack extends StatelessWidget {
  const SegmentTrack({
    super.key,
    required this.labels,
    required this.index,
    this.style,
  });

  final List<String> labels;

  /// The chosen label; anything outside of [labels] shows no segment.
  final int index;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);
    final text = style ?? theme.textTheme.bodyLarge!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(Corner.control),
        border: Border.all(color: AppColors.of(context).controlBorder),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final segment = box.maxWidth / labels.length;
          return Stack(
            fit: StackFit.expand,
            children: [
              if (index >= 0 && index < labels.length)
                AnimatedPositionedDirectional(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  start: segment * index,
                  top: 0,
                  bottom: 0,
                  width: segment,
                  child: Padding(
                    padding: const EdgeInsets.all(Gap.xs),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        // Concentric with the track.
                        borderRadius: BorderRadius.circular(
                          Corner.control - Gap.xs,
                        ),
                      ),
                    ),
                  ),
                ),
              Row(
                children: [
                  for (final (i, label) in labels.indexed)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(Gap.xs),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AnimatedDefaultTextStyle(
                            duration: duration,
                            style: text.copyWith(
                              fontWeight: i == index
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: i == index
                                  ? scheme.onPrimary
                                  : scheme.onSurface,
                            ),
                            child: Text(label, maxLines: 1),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Minus, a number and plus in one control. Used for Hijri days, prayer
/// minutes and qaza counts.
class ValueStepper extends StatelessWidget {
  const ValueStepper({
    super.key,
    required this.label,
    this.onMinus,
    this.onPlus,
    this.numberWidth = 28,
    this.minusTooltip,
    this.plusTooltip,
    this.onNumberTap,
    this.numberSemantics,
  });

  final String label;

  /// null disables the button.
  final VoidCallback? onMinus, onPlus;
  final double numberWidth;

  /// Already translated. "Decrease" and "Increase" when null.
  final String? minusTooltip, plusTooltip;

  /// Lets the number be typed. [numberSemantics] then says what it is.
  final VoidCallback? onNumberTap;
  final String? numberSemantics;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Corner.control),
    );
    Widget button(String tooltip, String icon, VoidCallback? onPressed) =>
        IconButton(
          tooltip: tooltip,
          constraints: const BoxConstraints.tightFor(
            width: kTouchTarget,
            height: kTouchTarget,
          ),
          style: IconButton.styleFrom(
            foregroundColor: scheme.primary,
            disabledForegroundColor: colors.controlBorder,
            shape: shape,
          ),
          onPressed: onPressed,
          icon: AppIcon(icon, size: 20),
        );
    Widget number = SizedBox(
      width: numberWidth,
      height: onNumberTap == null ? null : kTouchTarget,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
            // The same sign as a link: this number can be tapped.
            color: onNumberTap == null ? null : scheme.primary,
          ),
        ),
      ),
    );
    if (onNumberTap != null) {
      number = Semantics(
        button: true,
        label: numberSemantics,
        excludeSemantics: true,
        onTap: onNumberTap,
        child: InkWell(
          onTap: onNumberTap,
          borderRadius: BorderRadius.circular(Corner.control),
          child: number,
        ),
      );
    }
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Lower than the touch targets, so rows do not look crowded.
            Positioned.fill(
              top: AppIconButton.toEnd,
              bottom: AppIconButton.toEnd,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: scheme.surface,
                  shape: shape.copyWith(
                    side: BorderSide(color: colors.controlBorder),
                  ),
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                button(
                  minusTooltip ?? context.tr('Decrease'),
                  AppIcons.removeCircleOutline,
                  onMinus,
                ),
                number,
                button(
                  plusTooltip ?? context.tr('Increase'),
                  AppIcons.add,
                  onPlus,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
