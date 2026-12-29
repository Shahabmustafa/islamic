import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/widgets.dart' as w show Text;
import 'package:provider/provider.dart';

import '../../core/app_icons.dart';
import '../../core/auth/auth_service.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/leaderboard/leaderboard.dart';
import '../../core/prayer_streak.dart';
import '../../core/settings.dart';
import '../../core/sync/account_sync.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import 'arch_border.dart';
import 'profile_sheet.dart';

/// A user of the leaderboard: name, place, streak and prayer totals.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.id, this.clock = DateTime.now});

  /// From the leaderboard. Null opens the user's own profile.
  final String? id;

  /// The current time; tests pass a fixed one.
  final DateTime Function() clock;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _loading = true;
  UserProfile? _profile;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Syncing notifies its listeners, which cannot happen during a build.
    scheduleMicrotask(_load);
  }

  Future<void> _load() async {
    if (!mounted) return;
    final board = context.read<Leaderboard?>()!;
    final sync = context.read<AccountSync>();
    final settings = context.read<AppSettings>();
    setState(() {
      _loading = true;
      _error = null;
    });
    UserProfile? profile;
    String? error;
    try {
      if (widget.id == null) {
        // The server counts the synced prayers, so those of today go first.
        // The leaderboard has done this before it opens a profile.
        await sync.syncIfNeeded();
        await board.publish(listedStreak(settings, widget.clock()));
      }
      profile = await board.loadProfile(widget.id);
    } on AuthFailure catch (e) {
      error = e.message;
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      _profile = profile;
      _error = error;
    });
  }

  Future<void> _edit() async {
    if (await showProfileSheet(context, profile: _profile)) await _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: ScreenTitle(
        widget.id == null || (_profile?.isMe ?? false)
            ? 'Your profile'
            : 'Profile',
      ),
    ),
    body: SafeArea(top: false, child: _body()),
  );

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error case final error?) {
      return StateMessage(
        icon: AppIcons.person,
        title: 'Could not load the profile',
        message: error,
        primaryLabel: 'Try again',
        onPrimary: _load,
      );
    }
    final profile = _profile;
    if (profile == null) {
      return widget.id == null
          ? StateMessage(
              icon: AppIcons.person,
              title: 'You have no profile yet',
              message:
                  'Choose a name to get a profile and a place on the leaderboard.',
              primaryLabel: 'Join the leaderboard',
              onPrimary: _edit,
            )
          : const StateMessage(
              icon: AppIcons.person,
              title: 'This profile is gone',
              message: 'The user has left the leaderboard.',
            );
    }
    return _details(profile);
  }

  Widget _details(UserProfile p) {
    final text = Theme.of(context).textTheme;
    final totals = p.totals;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, Gap.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: totals == null
                ? _ArchFigure(value: '${p.days}', title: 'Current streak')
                : _ArchFigure(
                    value: fmtCount(totals.prayers),
                    title: 'Total prayers',
                  ),
          ),
          const SizedBox(height: Gap.lg),
          w.Text(
            p.name,
            textAlign: TextAlign.center,
            textDirection: nameDirection(p.name),
            style: text.headlineMedium,
          ),
          const SizedBox(height: Gap.xs),
          Text(
            p.place == null
                ? 'No streak'
                : 'Place ${p.place} on the leaderboard',
            textAlign: TextAlign.center,
            style: text.bodyMedium,
          ),
          const SizedBox(height: Gap.xl),
          if (totals != null)
            RowGroup(
              children: [
                FigureRow([
                  (title: 'Current streak', value: fmtDays(p.days)),
                  (title: 'Longest streak', value: fmtDays(totals.longest)),
                ]),
                FigureRow([
                  (
                    title: 'Days with all five prayers',
                    value: fmtCount(totals.fullDays),
                  ),
                ]),
              ],
            )
          else
            Text(
              'This user keeps the prayer totals private.',
              textAlign: TextAlign.center,
              style: text.bodyMedium,
            ),
          if (p.isMe) ...[
            const SizedBox(height: Gap.md),
            Text(
              p.sharesTotals
                  ? 'Others see this page as you do. They cannot see which prayers you marked.'
                  : 'Others see only your name, place and streak.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: Gap.page),
            OutlinedButton(onPressed: _edit, child: const Text('Edit profile')),
          ],
        ],
      ),
    );
  }
}

/// The main number of the profile, in the arch of the leaderboard.
class _ArchFigure extends StatelessWidget {
  const _ArchFigure({required this.value, required this.title});

  final String value;
  final String title;

  static const _size = Size(208, 232);

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Container(
        width: _size.width,
        height: _size.height,
        decoration: ShapeDecoration(
          color: colors.brandCard,
          shape: const ArchBorder(),
        ),
        // Keeps the text below the point, where the arch is wide enough.
        padding: const EdgeInsets.fromLTRB(Gap.xl, 88, Gap.xl, Gap.xl),
        // Large system fonts shrink to the arch instead of spilling over.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              w.Text(
                value,
                style: text.displayMedium?.copyWith(
                  fontFamily: AppTheme.displayFont,
                  fontWeight: FontWeight.w700,
                  color: colors.goldOnBrandCard,
                ),
              ),
              const SizedBox(height: Gap.xs),
              Text(
                title,
                style: text.bodyLarge?.copyWith(color: colors.onBrandCardMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
