import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/quran_repo.dart';
import '../core/theme.dart';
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
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  final Set<int> _visited = {0};

  void goTo(int i) => setState(() {
    _index = i;
    _visited.add(i);
  });

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(onNavigate: goTo),
      const QuranScreen(),
      const PrayerScreen(),
      const QiblaScreen(),
      const MasjidScreen(),
    ];
    return Scaffold(
      body: SafeArea(
        bottom: false,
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
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AudioBar(),
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: context.pal.line.withValues(alpha: 0.6)),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: goTo,
              destinations: [
                NavigationDestination(
                  icon: const AppIcon(AppIcons.homeOutlined),
                  selectedIcon: const AppIcon(AppIcons.home),
                  label: context.tr('Home'),
                ),
                NavigationDestination(
                  icon: const AppIcon(AppIcons.menuBookOutlined),
                  selectedIcon: const AppIcon(AppIcons.menuBook),
                  label: context.tr('Quran'),
                ),
                NavigationDestination(
                  icon: const AppIcon(AppIcons.prayerMat),
                  selectedIcon: const AppIcon(AppIcons.prayerMatFilled),
                  label: context.tr('Prayer'),
                ),
                NavigationDestination(
                  icon: const AppIcon(AppIcons.kaaba),
                  selectedIcon: const AppIcon(AppIcons.kaabaFilled),
                  label: context.tr('Qibla'),
                ),
                NavigationDestination(
                  icon: const AppIcon(AppIcons.mosque),
                  selectedIcon: const AppIcon(AppIcons.mosqueFilled),
                  label: context.tr('Masjid'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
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
