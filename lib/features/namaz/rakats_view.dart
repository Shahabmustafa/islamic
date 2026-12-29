import 'package:flutter/material.dart' hide Text;

import '../../core/l10n.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/namaz_guide.dart';
import 'reference_rows.dart';

/// The rakats of the five prayers, in the order in which they are prayed.
class RakatsView extends StatelessWidget {
  const RakatsView({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(Gap.page, Gap.md, Gap.page, Gap.xl),
    children: [
      const SectionTitle('In one day', first: true),
      RowGroup(
        children: [
          FigureRow([
            for (final kind in const [
              RakatKind.farz,
              RakatKind.sunnah,
              RakatKind.witr,
            ])
              (title: kind.title, value: '${rakatsPerDay(kind)}'),
          ]),
        ],
      ),
      const SectionTitle('Each prayer, in order'),
      RowGroup(children: [for (final p in dailyRakats) _Prayer(p)]),
      const SectionTitle('On Friday'),
      const RowGroup(children: [_Prayer(fridayRakats)]),
      const SectionTitle('What the names mean'),
      RowList(
        children: [
          for (final kind in RakatKind.values)
            AppRow(
              title: kind.title,
              subtitle: kind.explanation,
              horizontalPadding: 0,
            ),
        ],
      ),
      const SectionTitle('Sources'),
      const ReferenceRows(rakatSources),
    ],
  );
}

class _Prayer extends StatelessWidget {
  const _Prayer(this.prayer);

  final PrayerRakats prayer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: Gap.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Gap.sm,
            children: [
              Text(
                prayer.name,
                style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text('${prayer.total} rakats', style: text.bodyMedium),
            ],
          ),
          if (prayer.note case final note?) Text(note, style: text.bodyMedium),
          const SizedBox(height: Gap.sm),
          LayoutBuilder(
            builder: (context, box) {
              // Two in a row when a large font needs the room.
              final scale = MediaQuery.textScalerOf(context).scale(1);
              final columns = box.maxWidth / scale < 230 ? 2 : 3;
              return Wrap(
                runSpacing: Gap.sm,
                children: [
                  for (final (count, kind) in prayer.rakats)
                    SizedBox(
                      width: (box.maxWidth / columns).floorToDouble(),
                      child: _Count(count, kind),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.count, this.kind);

  final int count;
  final RakatKind kind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final farz = kind == RakatKind.farz;
    final color = farz ? theme.colorScheme.primary : null;
    final weight = farz ? FontWeight.w600 : null;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: Gap.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$count',
              style: theme.textTheme.titleSmall?.copyWith(
                fontSize: 22,
                height: 1.4,
                color: color,
              ),
            ),
            Text(
              kind.title,
              style: theme.textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: weight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
