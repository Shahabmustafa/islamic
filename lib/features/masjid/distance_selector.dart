import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;

import '../../core/l10n.dart';
import '../../core/ui/app_theme.dart';

/// Search distance as one connected scale, with the unit named once above it.
///
/// Give it the full screen width: it draws its own [Gap.page] margins, so the
/// first and last choices can also be tapped in the margin. That keeps every
/// touch target at least [kTouchTarget] wide on a 320dp phone.
class DistanceSelector extends StatelessWidget {
  const DistanceSelector({
    super.key,
    required this.kilometres,
    required this.selected,
    required this.onChanged,
  });

  final List<int> kilometres;

  /// One of [kilometres].
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final count = kilometres.length;
    final index = kilometres.indexOf(selected);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.page),
          child: Text('Distance in km', style: theme.textTheme.bodyMedium),
        ),
        const SizedBox(height: Gap.sm),
        SizedBox(
          height: kTouchTarget,
          child: LayoutBuilder(
            builder: (context, box) {
              final segment = (box.maxWidth - Gap.page * 2) / count;
              final target = math.max(kTouchTarget, segment);
              return Stack(
                fit: StackFit.expand,
                children: [
                  // Track, selected segment and numbers.
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Gap.page),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        borderRadius: BorderRadius.circular(Corner.control),
                        border: Border.all(
                          color: AppColors.of(context).controlBorder,
                        ),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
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
                              for (final km in kilometres)
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(Gap.xs),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: AnimatedDefaultTextStyle(
                                        duration: duration,
                                        style: theme.textTheme.bodyLarge!
                                            .copyWith(
                                              fontWeight: km == selected
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                              color: km == selected
                                                  ? scheme.onPrimary
                                                  : scheme.onSurface,
                                            ),
                                        child: Text('$km'),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Touch targets. The outer two also cover the page margin.
                  Material(
                    type: MaterialType.transparency,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, km) in kilometres.indexed)
                          if (i == 0 || i == count - 1)
                            Expanded(child: _target(context, km))
                          else
                            SizedBox(
                              width: target,
                              child: _target(context, km),
                            ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _target(BuildContext context, int km) => Semantics(
    key: ValueKey('distance-$km'),
    container: true,
    button: true,
    inMutuallyExclusiveGroup: true,
    selected: km == selected,
    label: context.tr('$km km'),
    child: InkWell(
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      onTap: () => onChanged(km),
    ),
  );
}
