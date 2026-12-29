import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../core/l10n.dart';
import '../core/quran_repo.dart';
import '../core/ui/app_theme.dart';
import 'home/home_screen.dart';
import 'masjid/masjid_screen.dart';
import 'prayer/prayer_screen.dart';
import 'qibla/qibla_screen.dart';
import 'quran/audio_bar.dart';
import 'quran/quran_screen.dart';
import 'quran/reader_screen.dart';
import '../core/app_icon.dart';
import '../core/app_icons.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.masjid = const MasjidScreen()});

  /// Replaced in tests, which have no network.
  final Widget masjid;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  final Set<int> _visited = {0};

  /// False while the user scrolls down to read.
  bool _barShown = true;

  /// Size of the list on the Masjid tab, to tell which way it slides.
  double? _sheet;

  void goTo(int i) => setState(() {
    _index = i;
    _visited.add(i);
    _barShown = true;
  });

  void _showBar(bool show) {
    // Someone using a screen reader must always find the tabs.
    final shown = show || MediaQuery.accessibleNavigationOf(context);
    if (shown != _barShown) setState(() => _barShown = shown);
  }

  bool _onScroll(ScrollNotification n) {
    final m = n.metrics;
    if (m.axis != Axis.vertical) return false;
    if (n is UserScrollNotification) {
      switch (n.direction) {
        case ScrollDirection.reverse when m.maxScrollExtent > 0:
          _showBar(false);
        case ScrollDirection.forward:
          _showBar(true);
        default:
      }
    } else if (n is ScrollUpdateNotification && m.pixels <= 0) {
      _showBar(true);
    }
    return false;
  }

  /// A page that is new, or too short to scroll, could never bring the bar
  /// back. Runs during layout, so the change waits for the next frame.
  bool _onNewContent(ScrollMetricsNotification n) {
    final m = n.metrics;
    if (!_barShown && m.axis == Axis.vertical && m.pixels <= 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showBar(true);
      });
    }
    return false;
  }

  bool _onSheet(DraggableScrollableNotification n) {
    final before = _sheet ?? n.minExtent;
    _sheet = n.extent;
    if (n.extent != before) _showBar(n.extent < before);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(onNavigate: goTo),
      const QuranScreen(),
      const PrayerScreen(),
      const QiblaScreen(),
      widget.masjid,
    ];
    return Scaffold(
      // The pages run on below the bars and leave room with [bottomInset].
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: NotificationListener<DraggableScrollableNotification>(
          onNotification: _onSheet,
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: _onNewContent,
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: IndexedStack(
                index: _index,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    _visited.contains(i)
                        ? _TabFade(active: i == _index, child: pages[i])
                        : const SizedBox.shrink(),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: _FloatingBars(
        shown: _barShown,
        index: _index,
        onSelected: goTo,
      ),
    );
  }
}

/// The player and the tab bar, floating over the page. When the tab bar slides
/// away the player takes its place, so the recitation can always be paused.
///
/// The space they take up never changes, so nothing on the page jumps.
class _FloatingBars extends StatelessWidget {
  const _FloatingBars({
    required this.shown,
    required this.index,
    required this.onSelected,
  });

  final bool shown;
  final int index;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final below = MediaQuery.viewPaddingOf(context).bottom + Gap.md;
    final height = theme.navigationBarTheme.height!;
    return Padding(
      padding: EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, below),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: shown ? 0 : 1),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        builder: (context, away, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Transform.translate(
              offset: Offset(0, away * (height + Gap.sm)),
              child: const AudioBar(floating: true),
            ),
            const SizedBox(height: Gap.sm),
            Transform.translate(
              // A little further, to take the shadow along.
              offset: Offset(0, away * (height + below + Gap.sm)),
              child: IgnorePointer(
                ignoring: !shown,
                child: Material(
                  color: theme.colorScheme.surface,
                  elevation: kFloatingElevation,
                  shadowColor: Colors.black54,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Corner.sheet),
                    side: BorderSide(color: AppColors.of(context).hairline),
                  ),
                  child: MediaQuery.removePadding(
                    context: context,
                    removeBottom: true,
                    // Keeps the outer labels away from the rounded corners.
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
                      child: _tabs(context),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _items = [
    (AppIcons.homeOutlined, AppIcons.home, 'Home'),
    (AppIcons.menuBookOutlined, AppIcons.menuBook, 'Quran'),
    (AppIcons.prayerMat, AppIcons.prayerMatFilled, 'Prayer'),
    (AppIcons.kaaba, AppIcons.kaabaFilled, 'Qibla'),
    (AppIcons.mosque, AppIcons.mosqueFilled, 'Masjid'),
  ];

  /// At most this much of the system font size, as [NavigationBar] does it.
  static const double _maxTextScale = 1.3;

  Widget _tabs(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final style = NavigationBarTheme.of(context).labelTextStyle!;
      final scale = _labelScale(
        context,
        style.resolve({WidgetState.selected}),
        box.maxWidth / _items.length,
      );
      return NavigationBar(
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => style.resolve(s)?.apply(fontSizeFactor: scale),
        ),
        selectedIndex: index,
        onDestinationSelected: onSelected,
        destinations: [
          for (final (icon, selected, label) in _items)
            NavigationDestination(
              icon: AppIcon(icon),
              selectedIcon: AppIcon(selected),
              label: context.tr(label),
            ),
        ],
      );
    },
  );

  /// Shrinks all labels alike when the longest does not fit on one line.
  double _labelScale(BuildContext context, TextStyle? style, double width) {
    var widest = 0.0;
    for (final (_, _, label) in _items) {
      final painter = TextPainter(
        text: TextSpan(text: context.tr(label), style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(
          context,
        ).clamp(maxScaleFactor: _maxTextScale),
        maxLines: 1,
      )..layout();
      if (painter.width > widest) widest = painter.width;
      painter.dispose();
    }
    // One pixel less keeps rounding from breaking the longest label.
    return widest < width ? 1 : (width - 1) / widest;
  }
}

// Used by tests / other screens to open a surah.
void openSurah(BuildContext context, Surah s, {int? ayah}) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ReaderScreen(surah: s, startAyah: ayah),
    ),
  );
}

/// Fades a tab in each time it becomes the active one.
class _TabFade extends StatelessWidget {
  const _TabFade({required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: active ? 1 : 0,
    duration: const Duration(milliseconds: 220),
    curve: Curves.easeOut,
    child: child,
  );
}
