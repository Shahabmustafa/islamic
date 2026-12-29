import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart' as w show Text;
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/auth/account.dart';
import '../../core/auth/auth_service.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/leaderboard/leaderboard.dart';
import '../../core/prayer_streak.dart';
import '../../core/settings.dart';
import '../../core/sync/account_sync.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../account/login_screen.dart';
import 'arch_border.dart';
import 'profile_screen.dart';
import 'profile_sheet.dart';

/// The way to the [LeaderboardScreen], on Home and on the streak screen.
class LeaderboardRow extends StatelessWidget {
  const LeaderboardRow({super.key});

  @override
  Widget build(BuildContext context) => AppRow(
    leading: AppIcon(
      AppIcons.leaderboard,
      color: Theme.of(context).colorScheme.primary,
    ),
    title: 'Leaderboard',
    subtitle: 'Top 100 streaks',
    onTap: () => openLeaderboard(context),
  );
}

void openLeaderboard(BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => const LeaderboardScreen()));

/// The 100 longest prayer streaks, and the user's own place.
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key, this.clock = DateTime.now});

  /// The current time; tests pass a fixed one.
  final DateTime Function() clock;

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final _myRow = GlobalKey();

  String? _userId;

  /// Null until the first answer.
  List<LeaderboardEntry>? _entries;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = context.watch<Account>().user?.id;
    if (id == _userId) return;
    _userId = id;
    _entries = null;
    _error = null;
    if (id != null) {
      // Syncing notifies its listeners, which cannot happen during a build.
      scheduleMicrotask(_load);
    }
  }

  Future<void> _load() async {
    if (!mounted) return;
    final board = context.read<Leaderboard?>();
    final sync = context.read<AccountSync>();
    final settings = context.read<AppSettings>();
    final messenger = ScaffoldMessenger.of(context);
    final userId = _userId;
    if (board == null || userId == null) return;
    if (_error != null) setState(() => _error = null);
    List<LeaderboardEntry>? entries;
    String? error;
    try {
      // The server counts the synced prayers, so those of today go first.
      await sync.syncIfNeeded();
      await board.publish(listedStreak(settings, widget.clock()));
      entries = await board.load();
    } on AuthFailure catch (e) {
      error = e.message;
    }
    if (!mounted || _userId != userId) return;
    if (error != null && _entries != null) {
      // A failed refresh keeps the list that is there.
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    setState(() {
      _entries = entries;
      _error = error;
    });
  }

  LeaderboardEntry? get _me => _entries?.where((e) => e.isMe).firstOrNull;

  Future<void> _join() async {
    if (await showProfileSheet(context)) await _load();
  }

  Future<void> _openProfile(LeaderboardEntry e) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileScreen(id: e.profileId, clock: widget.clock),
      ),
    );
    // The user may have changed their name there.
    if (e.isMe) await _load();
  }

  Future<void> _leave() async {
    final board = context.read<Leaderboard?>()!;
    final messenger = ScaffoldMessenger.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
        title: Text(
          'Leave the leaderboard?',
          style: Theme.of(c).textTheme.titleLarge,
        ),
        content: Text(
          'Your name and streak are removed from the list. Your prayer record stays.',
          style: Theme.of(c).textTheme.bodyLarge,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (!(yes ?? false)) return;
    try {
      await board.leave();
    } on AuthFailure catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    await _load();
  }

  void _showMyRow() {
    final row = _myRow.currentContext;
    if (row == null) return;
    unawaited(
      Scrollable.ensureVisible(
        row,
        alignment: 0.5,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = _me;
    return Scaffold(
      appBar: AppBar(
        title: const ScreenTitle('Leaderboard'),
        actions: [if (me != null) _menu()],
      ),
      body: SafeArea(top: false, bottom: _entries == null, child: _body()),
      bottomNavigationBar: _entries == null
          ? null
          : _BottomBar(
              child: me == null
                  ? FilledButton(
                      onPressed: _join,
                      child: const Text('Join the leaderboard'),
                    )
                  : _MyPlace(
                      me: me,
                      atRisk:
                          prayerStreakAt(
                            context.watch<AppSettings>(),
                            widget.clock(),
                          ).status !=
                          StreakStatus.counted,
                      onTap: me.place == null ? null : _showMyRow,
                    ),
            ),
    );
  }

  Widget _menu() => PopupMenuButton<VoidCallback>(
    tooltip: context.tr('Your name on the list'),
    icon: const AppIcon(AppIcons.moreHoriz),
    onSelected: (action) => action(),
    itemBuilder: (context) => [
      for (final (label, action) in [
        if (_me case final me?) ('Your profile', () => _openProfile(me)),
        ('Leave the leaderboard', _leave),
      ])
        PopupMenuItem(
          value: action,
          // The default menu style has no Urdu letters.
          child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
        ),
    ],
  );

  Widget _body() {
    if (_userId == null) {
      return StateMessage(
        icon: AppIcons.leaderboard,
        picture: const _EmptyPodium(),
        title: LoginFeature.leaderboard.reason,
        message: 'Days in a row with at least one prayer',
        primaryLabel: 'Log in',
        onPrimary: () => openLogin(context, feature: LoginFeature.leaderboard),
      );
    }
    if (_error case final error?) {
      return StateMessage(
        icon: AppIcons.leaderboard,
        title: 'Could not load the leaderboard',
        message: error,
        primaryLabel: 'Try again',
        onPrimary: _load,
      );
    }
    final entries = _entries;
    if (entries == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final listed = [
      for (final e in entries)
        if (e.place != null) e,
    ];
    if (listed.isEmpty) {
      return StateMessage(
        icon: AppIcons.leaderboard,
        picture: const _EmptyPodium(),
        title: 'Nobody is on the list yet',
        message: 'Pray today to get on the list',
      );
    }
    final rows = listed.skip(3).toList();
    return RefreshIndicator(
      onRefresh: _load,
      // Not a lazy list: the user's own row must exist to be scrolled to.
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: Gap.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.xl),
              child: Text(
                'Top 100 streaks',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.page),
              child: _Podium(
                listed.take(3).toList(),
                myKey: _myRow,
                onOpen: _openProfile,
              ),
            ),
            for (final (i, e) in rows.indexed) ...[
              if (i > 0) const Divider(indent: Gap.page, endIndent: Gap.page),
              _Row(
                e,
                key: e.isMe ? _myRow : null,
                onTap: () => _openProfile(e),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The first three in arches like those of a mosque, the first in the highest.
class _Podium extends StatefulWidget {
  const _Podium(this.top, {required this.myKey, required this.onOpen});

  final List<LeaderboardEntry> top;
  final Key myKey;
  final ValueChanged<LeaderboardEntry> onOpen;

  @override
  State<_Podium> createState() => _PodiumState();
}

class _PodiumState extends State<_Podium> with SingleTickerProviderStateMixin {
  late final _rise = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// The best three from the middle outwards.
  static const _order = [1, 0, 2];

  /// How much lower each arch is than the first.
  static const _drop = [0.0, 32.0, 56.0];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _rise.value = 1;
    } else if (_rise.isDismissed) {
      _rise.forward();
    }
  }

  @override
  void dispose() {
    _rise.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, n) in _order.indexed) ...[
          if (i > 0) const SizedBox(width: Gap.sm),
          Expanded(
            child: n < widget.top.length
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: _drop[n]),
                      Expanded(child: _arch(n)),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ],
    ),
  );

  /// The third rises first and the winner last.
  Widget _arch(int n) {
    final start = (2 - n) * 0.2;
    final offset = Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _rise,
        curve: Interval(start, start + 0.6, curve: Curves.easeOutCubic),
      ),
    );
    final entry = widget.top[n];
    return ClipRect(
      child: SlideTransition(
        position: offset,
        child: Semantics(
          sortKey: OrdinalSortKey(n.toDouble()),
          child: _Arch(
            entry,
            key: entry.isMe ? widget.myKey : null,
            onTap: () => widget.onOpen(entry),
          ),
        ),
      ),
    );
  }
}

/// The three arches with nobody in them yet.
class _EmptyPodium extends StatelessWidget {
  const _EmptyPodium();

  static const double _height = 148;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return ExcludeSemantics(
      child: SizedBox(
        height: _height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, n) in _PodiumState._order.indexed) ...[
              if (i > 0) const SizedBox(width: Gap.sm),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: _PodiumState._drop[n] / 1.4),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: colors.brandCard,
                      shape: const ArchBorder(),
                    ),
                    child: Center(
                      child: w.Text(
                        '${n + 1}',
                        // Part of the drawing, so it keeps its size.
                        textScaler: TextScaler.noScaling,
                        style: text.headlineMedium?.copyWith(
                          color: colors.goldOnBrandCard,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Arch extends StatelessWidget {
  const _Arch(this.entry, {super.key, required this.onTap});

  final LeaderboardEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Material(
        color: colors.brandCard,
        clipBehavior: Clip.antiAlias,
        shape: ArchBorder(
          side: entry.isMe
              ? BorderSide(color: colors.goldOnBrandCard, width: 3)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            // Keeps the place below the point, where the arch is wide enough.
            padding: const EdgeInsets.fromLTRB(Gap.sm, 44, Gap.sm, Gap.lg),
            child: Column(
              children: [
                w.Text(
                  '${entry.place}',
                  style:
                      (entry.place == 1
                              ? text.displayMedium
                              : text.headlineMedium)
                          ?.copyWith(
                            fontFamily: AppTheme.displayFont,
                            fontWeight: FontWeight.w700,
                            color: colors.goldOnBrandCard,
                          ),
                ),
                const SizedBox(height: Gap.xs),
                // Shrinks a long name: a word must not break in the narrow arch.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: w.Text(
                    _twoLines(entry.name),
                    softWrap: false,
                    textAlign: TextAlign.center,
                    textDirection: nameDirection(entry.name),
                    style: text.titleSmall?.copyWith(color: Colors.white),
                  ),
                ),
                const SizedBox(height: Gap.xs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _Streak(
                    entry.days,
                    flame: colors.goldOnBrandCard,
                    style: text.titleSmall?.copyWith(
                      color: colors.goldOnBrandCard,
                    ),
                  ),
                ),
                if (entry.prayers case final prayers?)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      fmtPrayers(prayers),
                      softWrap: false,
                      style: text.bodySmall?.copyWith(
                        color: colors.onBrandCardMuted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.entry, {super.key, required this.onTap});

  final LeaderboardEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return MergeSemantics(
      child: Material(
        color: entry.isMe
            ? AppColors.of(context).selectedRow
            : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(
              horizontal: Gap.page,
              vertical: Gap.sm,
            ),
            child: _placeNameDays(
              context,
              entry,
              name: _Name(
                entry.name,
                style: text.bodyLarge?.copyWith(
                  color: entry.isMe ? scheme.primary : null,
                  fontWeight: entry.isMe ? FontWeight.w600 : null,
                ),
              ),
              opens: true,
            ),
          ),
        ),
      ),
    );
  }
}

/// A name keeps the direction of its own letters, so that "Fatima Z." stays
/// that way in Urdu. It starts where the line of the app starts.
class _Name extends StatelessWidget {
  const _Name(this.name, {this.style});

  final String name;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => w.Text(
    name,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    textDirection: nameDirection(name),
    textAlign: Directionality.of(context) == TextDirection.rtl
        ? TextAlign.right
        : TextAlign.left,
    style: style,
  );
}

/// Breaks a name of several words at the space nearest to its middle.
String _twoLines(String name) {
  int distance(int i) => (i - name.length ~/ 2).abs();
  final spaces = [
    for (var i = 0; i < name.length; i++)
      if (name[i] == ' ') i,
  ]..sort((a, b) => distance(a).compareTo(distance(b)));
  if (name.length <= 10 || spaces.isEmpty) return name;
  return name.replaceRange(spaces.first, spaces.first + 1, '\n');
}

/// The streak with the flame that stands for it on Home.
class _Streak extends StatelessWidget {
  const _Streak(this.days, {required this.flame, this.style});

  final int days;
  final Color flame;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      AppIcon(AppIcons.flame, size: 16, color: flame),
      const SizedBox(width: Gap.xs),
      Flexible(
        child: Text(
          '${fmtCount(days)} streak',
          textAlign: TextAlign.end,
          style: style,
        ),
      ),
    ],
  );
}

/// The columns of [_Row] and [_MyPlace], so that both line up.
Widget _placeNameDays(
  BuildContext context,
  LeaderboardEntry e, {
  required Widget name,
  bool opens = false,
}) {
  final text = Theme.of(context).textTheme;
  return Row(
    children: [
      if (e.place case final place?) ...[
        SizedBox(
          width: 36,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: w.Text(
              '$place',
              style: text.titleSmall?.copyWith(
                color: AppColors.of(context).gold,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        const SizedBox(width: Gap.sm),
      ],
      Expanded(child: name),
      if (e.days > 0) ...[
        const SizedBox(width: Gap.md),
        ConstrainedBox(
          // Leaves room for the name when the system font is large.
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _Streak(
                e.days,
                flame: Theme.of(context).colorScheme.primary,
                style: text.titleSmall?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (e.prayers case final prayers?)
                Text(
                  fmtPrayers(prayers),
                  textAlign: TextAlign.end,
                  style: text.bodySmall?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
        ),
      ],
      if (opens) ...[const SizedBox(width: Gap.sm), const Chev()],
    ],
  );
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    shape: Border(top: BorderSide(color: AppColors.of(context).hairline)),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.page,
          vertical: Gap.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [child],
        ),
      ),
    ),
  );
}

/// The user's own place, always in sight.
class _MyPlace extends StatelessWidget {
  const _MyPlace({required this.me, required this.atRisk, required this.onTap});

  final LeaderboardEntry me;

  /// No prayer of today is marked yet.
  final bool atRisk;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kTouchTarget),
          child: _placeNameDays(
            context,
            me,
            name: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Name(me.name, style: text.titleSmall),
                Text(
                  me.place == null
                      ? 'Pray today to get on the list'
                      : atRisk
                      ? 'Pray today to keep your place'
                      : 'Your place',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
