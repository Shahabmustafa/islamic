import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/auth/auth_service.dart';
import '../../core/l10n.dart';
import '../../core/leaderboard/leaderboard.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';

/// Asks for the name that others see. [name] is the present one, or null for a
/// user who joins now. Returns true when it was saved.
Future<bool> showLeaderboardNameSheet(
  BuildContext context, {
  String? name,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _NameSheet(name: name),
    ) ??
    false;

class _NameSheet extends StatefulWidget {
  const _NameSheet({this.name});

  final String? name;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late final _name = TextEditingController(text: widget.name);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final name = Leaderboard.cleanName(_name.text);
    if (name == null) {
      setState(
        () => _error =
            'Use 2 to 20 letters. No links, emails or phone numbers.',
      );
      return;
    }
    final board = context.read<Leaderboard?>()!;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await board.join(name);
      if (mounted) Navigator.pop(context, true);
    } on AuthFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final joining = widget.name == null;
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
          SheetHeader(joining ? 'Join the leaderboard' : 'Change name'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.page),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Your name on the list', style: text.bodyLarge),
                const SizedBox(height: Gap.xs),
                Semantics(
                  label: context.tr('Your name on the list'),
                  child: TextField(
                    controller: _name,
                    autofocus: true,
                    maxLength: Leaderboard.maxName,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                    onSubmitted: (_) => _save(),
                    decoration: InputDecoration(
                      counterText: '',
                      errorText: _error == null ? null : context.tr(_error!),
                      errorMaxLines: 4,
                    ),
                  ),
                ),
                const SizedBox(height: Gap.sm),
                Text(
                  'Everyone who is logged in can see this name and your streak. Your email and prayer record stay private.',
                  style: text.bodyMedium,
                ),
                const SizedBox(height: Gap.page),
                FilledButton(
                  onPressed: _busy ? null : _save,
                  child: Text(joining ? 'Join the leaderboard' : 'Save'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
