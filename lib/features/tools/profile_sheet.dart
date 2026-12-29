import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/auth/auth_service.dart';
import '../../core/l10n.dart';
import '../../core/leaderboard/leaderboard.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';

/// Asks what others see of the user. [profile] is the present one, or null for
/// a user who joins now. Returns true when it was saved.
Future<bool> showProfileSheet(
  BuildContext context, {
  UserProfile? profile,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ProfileSheet(profile: profile),
    ) ??
    false;

class _ProfileSheet extends StatefulWidget {
  const _ProfileSheet({this.profile});

  final UserProfile? profile;

  @override
  State<_ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends State<_ProfileSheet> {
  late final _name = TextEditingController(text: widget.profile?.name);
  late bool _sharesTotals = widget.profile?.sharesTotals ?? true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _setSharesTotals(bool value) => setState(() => _sharesTotals = value);

  Future<void> _save() async {
    if (_busy) return;
    final name = Leaderboard.cleanName(_name.text);
    if (name == null) {
      setState(
        () =>
            _error = 'Use 2 to 20 letters. No links, emails or phone numbers.',
      );
      return;
    }
    final board = context.read<Leaderboard?>()!;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await board.saveProfile(name, sharesTotals: _sharesTotals);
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
    final joining = widget.profile == null;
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
          SheetHeader(joining ? 'Join the leaderboard' : 'Edit profile'),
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
                MergeSemantics(
                  child: AppRow(
                    title: 'Show my prayer totals',
                    subtitle:
                        'Total prayers, longest streak and days with all five prayers',
                    horizontalPadding: 0,
                    trailing: Switch(
                      value: _sharesTotals,
                      onChanged: _setSharesTotals,
                    ),
                    onTap: () => _setSharesTotals(!_sharesTotals),
                  ),
                ),
                const SizedBox(height: Gap.sm),
                Text(
                  'Everyone who is logged in can see your name and streak, and the totals if you show them. Your email and which prayers you marked stay private.',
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
