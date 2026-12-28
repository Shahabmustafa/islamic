import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';

import '../../core/l10n.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import 'tasbih_store.dart';

const _presets = [33, 50, 99, 100, 300, 500, 1000];

/// Lets the user choose or type how many beads make a round.
/// Returns 0 for no limit and null when nothing was chosen.
Future<int?> showTargetSheet(BuildContext context, int current) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _TargetSheet(current),
  );
}

class _TargetSheet extends StatefulWidget {
  const _TargetSheet(this.current);

  final int current;

  @override
  State<_TargetSheet> createState() => _TargetSheetState();
}

class _TargetSheetState extends State<_TargetSheet> {
  late final _number = TextEditingController(
    text: widget.current == 0 || _presets.contains(widget.current)
        ? ''
        : '${widget.current}',
  );
  String? _error;

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  void _save() {
    final value = int.tryParse(_number.text) ?? 0;
    if (value < 1 || value > TasbihStore.maxTarget) {
      setState(
        () => _error = 'Enter a number from 1 to ${TasbihStore.maxTarget}',
      );
      return;
    }
    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom:
            Gap.lg +
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader('How many to read'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.page),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: Gap.sm,
                  runSpacing: Gap.xs,
                  children: [
                    for (final n in [..._presets, 0])
                      ChoiceChip(
                        label: Text(n == 0 ? 'No limit' : '$n'),
                        selected: n == widget.current,
                        onSelected: (_) => Navigator.pop(context, n),
                      ),
                  ],
                ),
                const SizedBox(height: Gap.lg),
                Text('Your own number', style: text.titleSmall),
                const SizedBox(height: Gap.sm),
                TextField(
                  controller: _number,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(5),
                  ],
                  decoration: InputDecoration(
                    hintText: context.tr('For example 70'),
                    errorText: _error == null ? null : context.tr(_error!),
                  ),
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                  onSubmitted: (_) => _save(),
                ),
                const SizedBox(height: Gap.lg),
                FilledButton(onPressed: _save, child: const Text('Save')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
