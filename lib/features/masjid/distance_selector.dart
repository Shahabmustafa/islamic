import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;

import '../../core/l10n.dart';
import '../../core/ui/app_buttons.dart';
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
    final count = kilometres.length;
    final index = kilometres.indexOf(selected);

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
                    child: SegmentTrack(
                      labels: [for (final km in kilometres) '$km'],
                      index: index,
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
