import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/qaza_log.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';

/// Counts missed prayers that still have to be made up.
class QazaScreen extends StatelessWidget {
  const QazaScreen({super.key});

  /// Runs [change] and offers to take it back.
  void _withUndo(BuildContext context, String message, VoidCallback change) {
    final log = context.read<QazaLog>();
    final before = log.snapshot();
    change();
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(
            label: context.tr('Undo'),
            onPressed: () => log.restore(before),
          ),
        ),
      );
  }

  /// An older "Undo" must not take back a change made after it.
  void _plain(BuildContext context, VoidCallback change) {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    change();
  }

  Future<void> _edit(BuildContext context, QazaPrayer q) async {
    final log = context.read<QazaLog>();
    final count = await showDialog<int>(
      context: context,
      builder: (_) => _CountDialog(prayer: q, count: log.left(q)),
    );
    if (count == null || !context.mounted) return;
    _plain(context, () => log.setLeft(q, count));
  }

  Future<void> _addDays(
    BuildContext context,
    List<QazaPrayer> prayers,
  ) async {
    final log = context.read<QazaLog>();
    final days = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AddDaysSheet(withWitr: prayers.contains(QazaPrayer.witr)),
    );
    if (days == null || !context.mounted) return;
    _withUndo(
      context,
      '${fmtCount(days)} added to each prayer',
      () => log.addDays(days, prayers),
    );
  }

  Future<void> _clear(BuildContext context) async {
    final log = context.read<QazaLog>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all qaza counts?'),
        content: const Text('Every count goes back to zero.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (!(yes ?? false) || !context.mounted) return;
    _withUndo(context, 'Counts cleared', log.clear);
  }

  @override
  Widget build(BuildContext context) {
    final log = context.watch<QazaLog>();
    final hanafi = context.select<AppSettings, bool>((s) => s.hanafi);
    final prayers = log.visible(hanafi: hanafi);
    final empty = log.total == 0 && log.madeUp == 0;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const ScreenTitle('Qaza prayers'),
        actions: [
          IconButton(
            tooltip: context.tr('Clear all'),
            icon: const AppIcon(AppIcons.restartAlt),
            onPressed: empty ? null : () => _clear(context),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.xl),
          children: [
            if (empty)
              Text(
                'Nothing counted yet. Add the days you missed, or tap plus for a single prayer.',
                style: text.bodyLarge,
              )
            else
              _Total(left: log.total, madeUp: log.madeUp),
            const SizedBox(height: Gap.lg),
            RowGroup(
              children: [
                for (final q in prayers)
                  _PrayerCount(
                    prayer: q,
                    count: log.left(q),
                    onMadeUp: () => _withUndo(
                      context,
                      'One ${q.label} made up',
                      () => log.makeUp(q),
                    ),
                    onMissed: () => _plain(context, () => log.addMissed(q)),
                    onEdit: () => _edit(context, q),
                  ),
              ],
            ),
            const SizedBox(height: Gap.md),
            Text(
              'Tap minus when you have made one up. Tap a number to type it.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: Gap.lg),
            OutlinedButton(
              onPressed: () => _addDays(context, prayers),
              child: const Text('Add missed days'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.left, required this.madeUp});
  final int left;
  final int madeUp;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            fmtCount(left),
            style: text.displayMedium?.copyWith(
              color: scheme.primary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        Text(
          left == 0 ? 'Nothing left to make up. Alhamdulillah!' : 'left to make up',
          style: text.bodyLarge,
        ),
        if (madeUp > 0)
          Text('${fmtCount(madeUp)} made up so far', style: text.bodyMedium),
      ],
    );
  }
}

class _PrayerCount extends StatelessWidget {
  const _PrayerCount({
    required this.prayer,
    required this.count,
    required this.onMadeUp,
    required this.onMissed,
    required this.onEdit,
  });
  final QazaPrayer prayer;
  final int count;
  final VoidCallback onMadeUp;
  final VoidCallback onMissed;
  final VoidCallback onEdit;

  static const double _numberWidth = 64;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final name = context.tr(prayer.label);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        Gap.lg,
        Gap.sm,
        Gap.xs,
        Gap.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(prayer.label, style: text.bodyLarge),
            ),
          ),
          const SizedBox(width: Gap.sm),
          _StepButton(
            icon: AppIcons.removeCircleOutline,
            tooltip: '$name: ${context.tr('One made up')}',
            onPressed: count == 0 ? null : onMadeUp,
          ),
          Semantics(
            button: true,
            label: '$name: ${context.tr('${fmtCount(count)} left to make up')}',
            excludeSemantics: true,
            onTap: onEdit,
            child: InkWell(
              onTap: onEdit,
              borderRadius: BorderRadius.circular(Corner.control),
              child: Container(
                width: _numberWidth,
                height: kTouchTarget,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Corner.control),
                  border: Border.all(
                    color: AppColors.of(context).controlBorder,
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    fmtCount(count),
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
          ),
          _StepButton(
            icon: AppIcons.add,
            tooltip: '$name: ${context.tr('One missed')}',
            onPressed: count >= QazaLog.maxCount ? null : onMissed,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });
  final String icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    constraints: const BoxConstraints.tightFor(
      width: kTouchTarget,
      height: kTouchTarget,
    ),
    onPressed: onPressed,
    icon: AppIcon(icon),
  );
}

List<TextInputFormatter> _digits(int length) => [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(length),
];

/// Types an exact count for one prayer.
class _CountDialog extends StatefulWidget {
  const _CountDialog({required this.prayer, required this.count});
  final QazaPrayer prayer;
  final int count;

  @override
  State<_CountDialog> createState() => _CountDialogState();
}

class _CountDialogState extends State<_CountDialog> {
  late final _text = TextEditingController(text: '${widget.count}')
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: '${widget.count}'.length,
    );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() => Navigator.pop(context, int.tryParse(_text.text) ?? 0);

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text('${widget.prayer.label} left to make up'),
    content: TextField(
      controller: _text,
      autofocus: true,
      keyboardType: TextInputType.number,
      inputFormatters: _digits('${QazaLog.maxCount}'.length),
      onSubmitted: (_) => _save(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      TextButton(onPressed: _save, child: const Text('Save')),
    ],
  );
}

/// Turns a period of missed prayers into a number of days.
class _AddDaysSheet extends StatefulWidget {
  const _AddDaysSheet({required this.withWitr});
  final bool withWitr;

  @override
  State<_AddDaysSheet> createState() => _AddDaysSheetState();
}

class _AddDaysSheetState extends State<_AddDaysSheet> {
  final _years = TextEditingController();
  final _months = TextEditingController();
  final _days = TextEditingController();

  @override
  void dispose() {
    _years.dispose();
    _months.dispose();
    _days.dispose();
    super.dispose();
  }

  int get _total => QazaLog.daysIn(
    years: int.tryParse(_years.text) ?? 0,
    months: int.tryParse(_months.text) ?? 0,
    days: int.tryParse(_days.text) ?? 0,
  );

  Widget _field(String label, TextEditingController c, int length) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
        ),
        const SizedBox(height: Gap.xs),
        Semantics(
          label: context.tr(label),
          child: TextField(
            controller: c,
            keyboardType: TextInputType.number,
            inputFormatters: _digits(length),
            onChanged: (_) => setState(() {}),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final total = _total;
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHeader('Add missed days'),
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _field('Years', _years, 2),
                    const SizedBox(width: Gap.sm),
                    _field('Months', _months, 3),
                    const SizedBox(width: Gap.sm),
                    _field('Days', _days, 5),
                  ],
                ),
                const SizedBox(height: Gap.lg),
                Text(
                  widget.withWitr
                      ? 'Adds ${fmtCount(total)} to each prayer, with Witr'
                      : 'Adds ${fmtCount(total)} to each prayer',
                  style: text.bodyLarge,
                ),
                const SizedBox(height: Gap.xs),
                Text(
                  'A year is counted as 365 days and a month as 30. Leave out days on which prayer was not due for you. If you are unsure, ask a scholar.',
                  style: text.bodyMedium,
                ),
                const SizedBox(height: Gap.lg),
                FilledButton(
                  onPressed: total == 0
                      ? null
                      : () => Navigator.pop(context, total),
                  child: const Text('Add'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
