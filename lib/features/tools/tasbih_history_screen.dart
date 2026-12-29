import 'package:flutter/material.dart' hide Text;

import '../../core/app_icons.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import 'tasbih_store.dart';

/// Which wazifas were read on which day, and how many times.
class TasbihHistoryScreen extends StatelessWidget {
  const TasbihHistoryScreen({super.key, required this.days});

  /// Newest first.
  final List<TasbihDay> days;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const ScreenTitle('Tasbih history')),
      body: SafeArea(
        child: days.isEmpty
            ? const StateMessage(
                icon: AppIcons.accessTime,
                title: 'Nothing counted yet',
                message:
                    'What you read on the Tasbih screen is saved here for each day.',
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  Gap.page,
                  0,
                  Gap.page,
                  Gap.xl,
                ),
                itemCount: days.length,
                itemBuilder: (_, i) => _Day(days[i]),
              ),
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day(this.day);

  final TasbihDay day;

  static String _title(DateTime date) {
    final now = DateTime.now();
    if (date == DateTime(now.year, now.month, now.day)) return 'Today';
    if (date == DateTime(now.year, now.month, now.day - 1)) return 'Yesterday';
    return fmtDate(date);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: SectionTitle(_title(day.date))),
            const SizedBox(width: Gap.md),
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.sm),
              child: Text('Total ${day.total}', style: text.bodyMedium),
            ),
          ],
        ),
        RowGroup(
          children: [
            for (final (dhikr, count) in day.counts)
              MergeSemantics(
                child: AppRow(
                  title: dhikr.label,
                  trailing: Text(
                    '$count',
                    style: text.titleSmall?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
