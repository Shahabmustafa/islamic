import 'package:flutter/material.dart' hide Text;
import 'package:hijri/hijri_calendar.dart';
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/auth/account.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/my_events.dart';
import '../../core/notification_service.dart';
import '../../core/prayer_service.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../account/login_screen.dart';

/// Adds an event on the given Hijri day, or edits [event].
Future<void> showMyEventSheet(
  BuildContext context, {
  required int year,
  required int month,
  required int day,
  MyEvent? event,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) =>
      _MyEventSheet(year: year, month: month, day: day, event: event),
);

class _MyEventSheet extends StatefulWidget {
  const _MyEventSheet({
    required this.year,
    required this.month,
    required this.day,
    this.event,
  });
  final int year;
  final int month;
  final int day;
  final MyEvent? event;

  @override
  State<_MyEventSheet> createState() => _MyEventSheetState();
}

class _MyEventSheetState extends State<_MyEventSheet> {
  static const _yearsAhead = 10;

  late final _title = TextEditingController(text: widget.event?.title);
  late int _year = widget.event?.year ?? widget.year;
  late int _month = widget.event?.month ?? widget.month;
  late int _day = widget.event?.day ?? widget.day;
  late bool _yearly = widget.event?.yearly ?? true;
  late bool _remind = widget.event?.remind ?? false;
  bool _titleMissing = false;
  bool _blocked = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  /// A yearly event may use day 30: other years can have it.
  int get _days =>
      _yearly ? 30 : HijriCalendar().getDaysInMonth(_year, _month);

  void _change(VoidCallback change) => setState(() {
    change();
    if (_day > _days) _day = _days;
  });

  MyEvent get _draft => MyEvent(
    id: widget.event?.id ?? 0,
    title: _title.text.trim(),
    month: _month,
    day: _day,
    year: _yearly ? null : _year,
    remind: _remind,
  );

  Future<void> _setRemind(bool on) async {
    // 7 in the morning may be a few minutes off, so no exact-alarm request.
    final ok =
        !on ||
        await NotificationService.instance.requestPermission(exact: false);
    if (!mounted) return;
    setState(() {
      _remind = on && ok;
      _blocked = !ok;
    });
  }

  Future<void> _save() async {
    final event = _draft;
    if (event.title.isEmpty) {
      setState(() => _titleMissing = true);
      return;
    }
    // Events that are already on the phone can be changed without a login.
    if (widget.event == null &&
        !await requireLogin(context, LoginFeature.myEvents)) {
      return;
    }
    if (!mounted) return;
    context.read<AppSettings>().saveMyEvent(event);
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this event?'),
        content: const Text('Its reminder is removed too.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!(yes ?? false) || !mounted) return;
    context.read<AppSettings>().deleteMyEvent(widget.event!.id);
    Navigator.pop(context);
  }

  Widget _picker(
    String label,
    int value,
    Map<int, String> options,
    ValueChanged<int> onChanged,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(label, style: Theme.of(context).textTheme.bodyLarge),
      const SizedBox(height: Gap.xs),
      Semantics(
        label: context.tr(label),
        child: DropdownButtonFormField<int>(
          // A new key makes the field follow a day that had to be shortened.
          key: ValueKey('$label $value'),
          initialValue: value,
          isExpanded: true,
          menuMaxHeight: 320,
          icon: const Padding(
            padding: EdgeInsetsDirectional.only(end: Gap.sm),
            child: AppIcon(AppIcons.arrowDropDownRounded, size: 20),
          ),
          // The default menu style has no Urdu letters.
          style: Theme.of(context).textTheme.bodyLarge,
          items: [
            for (final o in options.entries)
              DropdownMenuItem(
                value: o.key,
                child: Text(
                  o.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (v) => onChanged(v!),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final thisYear = hijriFor(now, s.hijriOffset).hYear;
    final years = {
      _year,
      widget.year,
      for (var i = 0; i <= _yearsAhead; i++) thisYear + i,
    }.toList()..sort();
    final date = _draft.nextDate(now, s.hijriOffset);

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom:
            Gap.lg +
            MediaQuery.viewPaddingOf(context).bottom +
            MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHeader(widget.event == null ? 'Add event' : 'Edit event'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.page),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Event name', style: text.bodyLarge),
                const SizedBox(height: Gap.xs),
                Semantics(
                  label: context.tr('Event name'),
                  child: TextField(
                    controller: _title,
                    maxLength: 60,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) {
                      if (_titleMissing) setState(() => _titleMissing = false);
                    },
                    decoration: InputDecoration(
                      counterText: '',
                      errorText: _titleMissing
                          ? context.tr('Write a name for the event')
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: Gap.lg),
                _picker('Month', _month, {
                  for (var m = 1; m <= 12; m++) m: hijriMonthsEn[m - 1],
                }, (v) => _change(() => _month = v)),
                const SizedBox(height: Gap.lg),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _picker('Day', _day, {
                        for (var d = 1; d <= _days; d++) d: '$d',
                      }, (v) => _change(() => _day = v)),
                    ),
                    if (!_yearly) ...[
                      const SizedBox(width: Gap.md),
                      Expanded(
                        child: _picker('Year', _year, {
                          for (final y in years) y: '$y',
                        }, (v) => _change(() => _year = v)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: Gap.sm),
                Text(
                  _yearly ? 'Next on ${fmtDate(date)}' : 'On ${fmtDate(date)}',
                  style: text.bodyMedium,
                ),
                if (_yearly && _day == 30)
                  Text(
                    'When the month has 29 days, it is shown on day 29.',
                    style: text.bodyMedium,
                  ),
                const SizedBox(height: Gap.sm),
                MergeSemantics(
                  child: AppRow(
                    horizontalPadding: 0,
                    title: 'Every year',
                    trailing: Switch(
                      value: _yearly,
                      onChanged: (v) => _change(() => _yearly = v),
                    ),
                    onTap: () => _change(() => _yearly = !_yearly),
                  ),
                ),
                const Divider(),
                MergeSemantics(
                  child: AppRow(
                    horizontalPadding: 0,
                    title: 'Remind me',
                    subtitle: 'At 7 in the morning of the day',
                    trailing: Switch(value: _remind, onChanged: _setRemind),
                    onTap: () => _setRemind(!_remind),
                  ),
                ),
                if (_blocked)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      'Notifications are blocked. Allow them in system settings.',
                      style: text.bodyMedium?.copyWith(color: scheme.error),
                    ),
                  ),
                const SizedBox(height: Gap.lg),
                FilledButton(onPressed: _save, child: const Text('Save')),
                if (widget.event != null) ...[
                  const SizedBox(height: Gap.sm),
                  TextButton(
                    onPressed: _delete,
                    style: TextButton.styleFrom(foregroundColor: scheme.error),
                    child: const Text('Delete event'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
