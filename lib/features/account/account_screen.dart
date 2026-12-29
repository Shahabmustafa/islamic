import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/app_icons.dart';
import '../../core/auth/account.dart';
import '../../core/auth/auth_service.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/leaderboard/leaderboard.dart';
import '../../core/sync/account_sync.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../tools/profile_screen.dart';
import 'login_screen.dart';

/// The account group at the top of Settings. Empty while login is not set up.
class AccountRow extends StatelessWidget {
  const AccountRow({super.key});

  @override
  Widget build(BuildContext context) {
    final account = context.watch<Account>();
    if (!account.enabled) return const SizedBox.shrink();
    final user = account.user;
    return Padding(
      padding: const EdgeInsets.only(top: Gap.sm),
      child: RowGroup(
        children: [
          if (user == null)
            AppRow(
              icon: AppIcons.person,
              title: 'Log in',
              subtitle: 'Keep your data when you change phones',
              onTap: () => openLogin(context),
            )
          else
            AppRow(
              icon: AppIcons.person,
              title: 'Account',
              subtitle: user.email,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AccountScreen()),
              ),
            ),
        ],
      ),
    );
  }
}

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  bool _busy = false;

  Future<bool> _confirm({
    required String title,
    required String message,
    required String action,
    bool destructive = false,
  }) async {
    final scheme = Theme.of(context).colorScheme;
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
        title: Text(title, style: Theme.of(c).textTheme.titleLarge),
        content: Text(message, style: Theme.of(c).textTheme.bodyLarge),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: destructive
                ? TextButton.styleFrom(foregroundColor: scheme.error)
                : null,
            onPressed: () => Navigator.pop(c, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return yes ?? false;
  }

  Future<void> _run(
    Future<void> Function(AuthService auth) action, {
    required String done,
    VoidCallback? after,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final auth = context.read<Account>().service!;
    setState(() => _busy = true);
    try {
      await action(auth);
      after?.call();
      if (mounted) navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _logOut() async {
    final sync = context.read<AccountSync>();
    if (!await _confirm(
      title: 'Log out?',
      message:
          'Your data stays on this phone. If another person logs in here, theirs takes its place.',
      action: 'Log out',
    )) {
      return;
    }
    if (!mounted) return;
    await _run((auth) async {
      await sync.sync(); // Saves the last changes; without internet it skips.
      await auth.logOut();
    }, done: 'You are logged out');
  }

  Future<void> _delete() async {
    final sync = context.read<AccountSync>();
    if (!await _confirm(
      title: 'Delete your account?',
      message:
          'Your account and everything saved in it are deleted for good. What is on this phone stays here.',
      action: 'Delete account',
      destructive: true,
    )) {
      return;
    }
    if (!mounted) return;
    await _run(
      (auth) => auth.deleteAccount(),
      done: 'Your account is deleted',
      after: sync.forget,
    );
  }

  String _status(AccountSync sync) {
    if (sync.busy) return 'Saving…';
    if (sync.failed) return 'Could not save. It will try again by itself.';
    return switch (sync.lastSync) {
      final at? =>
        'Last saved ${fmtDate(at)}, ${fmtTime(at)}',
      null => 'Not saved yet',
    };
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<Account>().user;
    final sync = context.watch<AccountSync>();
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const ScreenTitle('Account')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            Gap.page,
            Gap.sm,
            Gap.page,
            Gap.xl,
          ),
          children: [
            RowGroup(
              children: [
                AppRow(
                  icon: AppIcons.person,
                  title: user?.email ?? '',
                  translateTitle: false,
                ),
                if (context.read<Leaderboard?>() != null)
                  AppRow(
                    icon: AppIcons.leaderboard,
                    title: 'Your profile',
                    subtitle: 'What others see on the leaderboard',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ProfileScreen(),
                      ),
                    ),
                  ),
                AppRow(
                  icon: AppIcons.restartAlt,
                  title: 'Save now',
                  subtitle: _status(sync),
                  onTap: sync.busy || _busy ? null : sync.sync,
                ),
              ],
            ),
            const SizedBox(height: Gap.md),
            Text(
              'Saved in your account: settings, bookmarks, last read ayah, prayer record, qaza counts, tasbih and your own calendar events. Your location is not.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: Gap.xl),
            OutlinedButton(
              onPressed: _busy ? null : _logOut,
              child: const Text('Log out'),
            ),
            const SizedBox(height: Gap.sm),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              onPressed: _busy ? null : _delete,
              child: const Text('Delete account'),
            ),
          ],
        ),
      ),
    );
  }
}
