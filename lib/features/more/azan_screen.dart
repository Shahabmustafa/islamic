import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/l10n.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import 'takbir_sheet.dart';

/// What the alert of each prayer plays: its own voice, or nothing.
class AzanScreen extends StatelessWidget {
  const AzanScreen({super.key});

  static const _prayers = {
    'fajr': 'Fajr',
    'dhuhr': 'Dhuhr',
    'asr': 'Asr',
    'maghrib': 'Maghrib',
    'isha': 'Isha',
  };

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    return Scaffold(
      appBar: AppBar(title: const ScreenTitle('Azan for each prayer')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            Gap.page,
            Gap.md,
            Gap.page,
            Gap.xl,
          ),
          children: [
            RowGroup(
              children: [
                AppRow(
                  title: 'One voice for all prayers',
                  subtitle: s.oneVoice
                      ? s.voiceFor(fardKeys.first).title
                      : 'Different voices',
                  onTap: () => showTakbirPicker(context),
                ),
              ],
            ),
            const SectionTitle('Each prayer'),
            RowGroup(
              children: [
                for (final MapEntry(:key, value: name) in _prayers.entries)
                  _prayerRow(context, s, key, name),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _prayerRow(
    BuildContext context,
    AppSettings s,
    String key,
    String name,
  ) {
    final off = !s.alertPrayers.contains(key);
    final muted = s.mutedPrayers.contains(key);
    return AppRow(
      title: name,
      subtitle: off
          ? 'Alert off'
          : muted
          ? 'Muted'
          : s.voiceFor(key).title,
      trailing: off
          ? const Chev()
          : IconButton(
              tooltip: context.tr(muted ? 'Unmute' : 'Mute'),
              constraints: const BoxConstraints.tightFor(
                width: kTouchTarget,
                height: kTouchTarget,
              ),
              onPressed: () => s.setPrayerMuted(key, !muted),
              icon: AppIcon(
                muted ? AppIcons.volumeOff : AppIcons.volumeUp,
                color: muted
                    ? AppColors.of(context).muted
                    : Theme.of(context).colorScheme.primary,
              ),
            ),
      onTap: () => showTakbirPicker(context, prayer: (key: key, name: name)),
    );
  }
}
