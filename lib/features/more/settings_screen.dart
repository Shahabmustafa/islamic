import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/notification_service.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/widget_service.dart';
import '../../core/ui.dart';
import '../../data/countries.dart';
import '../../data/reciters.dart';
import '../prayer/location_sheet.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final p = context.pal;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 36),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 24, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: AppIcon(chevStart(context), size: 28, color: p.ink),
                  ),
                  Text(
                    'Settings',
                    style: TextStyle(
                      fontFamily: kSerif,
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                      color: p.ink,
                    ),
                  ),
                ],
              ),
            ),

            // ── Appearance
            const _Group('Appearance'),
            FadeIn(
              child: Panel(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    for (final o in const [
                      (ThemeMode.system, 'System', AppIcons.brightnessAuto),
                      (ThemeMode.light, 'Light', AppIcons.lightMode),
                      (ThemeMode.dark, 'Dark', AppIcons.darkMode),
                    ])
                      Expanded(
                        child: _ThemeChoice(
                          label: o.$2,
                          icon: o.$3,
                          selected: s.themeMode == o.$1,
                          onTap: () => s.setThemeMode(o.$1),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // ── Language & region
            const _Group('Language & region'),
            Panel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _Tile(
                    icon: AppIcons.translate,
                    title: 'Language',
                    value: s.lang.native,
                    onTap: () => _pickLanguage(context, s),
                  ),
                  const _Sep(),
                  _Tile(
                    icon: AppIcons.map,
                    title: 'Country',
                    value: countryByCode(s.countryCode)?.name ?? 'Not set',
                    onTap: () => _pickCountry(context, s),
                  ),
                ],
              ),
            ),

            // ── Quran
            const _Group('Quran'),
            Panel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _Tile(
                    icon: AppIcons.volunteerActivism,
                    title: 'Reciter',
                    value: reciterById(s.reciterId).name,
                    onTap: () => _pickReciter(context, s),
                  ),
                  const _Sep(),
                  _SwitchTile(
                    icon: AppIcons.translate,
                    title: 'Urdu translation',
                    subtitle: 'Fateh Muhammad Jalandhry',
                    value: s.showUrdu,
                    onChanged: s.setShowUrdu,
                  ),
                  const _Sep(),
                  _SwitchTile(
                    icon: AppIcons.translate,
                    title: 'English translation',
                    subtitle: 'Sahih International',
                    value: s.showEnglish,
                    onChanged: s.setShowEnglish,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Panel(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Live preview so the sliders have visible effect.
                  Center(
                    child: Text(
                      'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: kArabicFont,
                        fontSize: s.arabicSize,
                        height: 1.8,
                        color: p.ink,
                      ),
                    ),
                  ),
                  if (s.showEnglish)
                    Center(
                      child: Text(
                        'In the name of Allah, the Entirely Merciful, the Especially Merciful.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: kSerif,
                          fontSize: s.transSize,
                          height: 1.35,
                          fontStyle: FontStyle.italic,
                          color: p.muted,
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  const Ornament(padding: EdgeInsets.symmetric(vertical: 4)),
                  _SliderRow(
                    label: 'Arabic size',
                    value: s.arabicSize,
                    min: 22,
                    max: 48,
                    divisions: 13,
                    onChanged: s.setArabicSize,
                  ),
                  _SliderRow(
                    label: 'Translation size',
                    value: s.transSize,
                    min: 13,
                    max: 26,
                    divisions: 13,
                    onChanged: s.setTransSize,
                  ),
                ],
              ),
            ),

            // ── Notifications
            const _Group('Notifications'),
            Panel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _SwitchTile(
                    icon: AppIcons.accessTime,
                    title: 'Prayer time alerts',
                    subtitle:
                        'Notify when each prayer begins, even if the app is closed',
                    value: s.prayerAlerts,
                    onChanged: (v) =>
                        _toggleNotif(context, v, s.setPrayerAlerts),
                  ),
                  if (s.prayerAlerts)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final k in const [
                            'fajr',
                            'dhuhr',
                            'asr',
                            'maghrib',
                            'isha',
                          ])
                            FilterChip(
                              label: Text(k[0].toUpperCase() + k.substring(1)),
                              selected: s.alertPrayers.contains(k),
                              onSelected: (_) => s.toggleAlertPrayer(k),
                            ),
                        ],
                      ),
                    ),
                  const _Sep(),
                  _SwitchTile(
                    icon: AppIcons.menuBook,
                    title: 'Daily Quran reminder',
                    subtitle: 'A notification at your chosen time every day',
                    value: s.quranReminder,
                    onChanged: (v) =>
                        _toggleNotif(context, v, s.setQuranReminder),
                  ),
                  if (s.quranReminder) ...[
                    const _Sep(),
                    _Tile(
                      icon: AppIcons.accessTime,
                      title: 'Reminder time',
                      value: TimeOfDay(
                        hour: s.quranHour,
                        minute: s.quranMinute,
                      ).format(context),
                      onTap: () async {
                        final t = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(
                            hour: s.quranHour,
                            minute: s.quranMinute,
                          ),
                        );
                        if (t != null) s.setQuranTime(t.hour, t.minute);
                      },
                    ),
                  ],
                ],
              ),
            ),

            // ── Prayer times
            // ── Home screen widget
            if (WidgetService.supported) ...[
              const _Group('Home screen widget'),
              Panel(
                padding: EdgeInsets.zero,
                child: _Tile(
                  icon: AppIcons.gridViewRounded,
                  title: 'Home screen widget',
                  value: 'Next prayer with a live countdown, right on your home screen',
                  trailing: FilledButton(
                    style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8), minimumSize: const Size(0, 36)),
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final ok = await WidgetService.requestPin();
                      messenger.showSnackBar(SnackBar(content: Text(ok ? 'Widget requested. Confirm it on your home screen.' : 'Touch and hold your home screen, choose Widgets, then Noor.')));
                    },
                    child: const Text('Add'),
                  ),
                ),
              ),
            ],

            const _Group('Prayer times'),
            Panel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _Tile(
                    icon: AppIcons.place,
                    title: 'Location',
                    value: s.location.name,
                    onTap: () => showLocationSheet(context),
                  ),
                  const _Sep(),
                  _Tile(
                    icon: AppIcons.calculate,
                    title: 'Calculation method',
                    value: methodLabels[s.method] ?? '',
                    onTap: () => _pickMethod(context, s),
                  ),
                  const _Sep(),
                  _SwitchTile(
                    icon: AppIcons.wbSunny,
                    title: 'Hanafi Asr',
                    subtitle: s.hanafi
                        ? 'Shadow twice the object (Hanafi)'
                        : 'Shadow once the object (Shafi, Maliki, Hanbali)',
                    value: s.hanafi,
                    onChanged: s.setHanafi,
                  ),
                  const _Sep(),
                  _Tile(
                    icon: AppIcons.calendarMonth,
                    title: 'Hijri date adjustment',
                    value: 'Match your local moon sighting',
                    trailing: _Stepper(
                      value: s.hijriOffset,
                      onMinus: s.hijriOffset > -2
                          ? () => s.setHijriOffset(s.hijriOffset - 1)
                          : null,
                      onPlus: s.hijriOffset < 2
                          ? () => s.setHijriOffset(s.hijriOffset + 1)
                          : null,
                    ),
                  ),
                ],
              ),
            ),

            // ── About
            const _Group('About & sources'),
            Panel(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final e in const [
                    (
                      'Quran text',
                      'Uthmani script and translations from the Tanzil project via alquran.cloud.',
                    ),
                    (
                      'Recitation',
                      'Streams from everyayah.com, so an internet connection is needed to listen.',
                    ),
                    (
                      'Prayer & Qibla',
                      'Calculated offline on your device with the Adhan library.',
                    ),
                    (
                      'Duas',
                      'Given with their hadith or Quran references; please verify with a qualified scholar.',
                    ),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.$1,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: p.accent,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            e.$2,
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.5,
                              color: p.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const Ornament(padding: EdgeInsets.symmetric(vertical: 4)),
                  Center(
                    child: Text(
                      'Noor · Islamic Companion',
                      style: TextStyle(
                        fontFamily: kSerif,
                        fontSize: 16,
                        color: p.gold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleNotif(
    BuildContext context,
    bool on,
    void Function(bool) set,
  ) async {
    if (on) {
      final ok = await NotificationService.instance.requestPermission();
      if (!ok) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Notifications are blocked. Allow them in system settings.',
              ),
            ),
          );
        }
        return;
      }
    }
    set(on);
  }

  void _pickReciter(BuildContext context, AppSettings s) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => _PickerSheet(
        title: 'Reciter',
        children: [
          for (final r in reciters)
            _Option(
              title: r.name,
              subtitle: r.arabic,
              rtlSubtitle: true,
              selected: s.reciterId == r.id,
              onTap: () {
                s.setReciter(r.id);
                Navigator.pop(ctx);
              },
            ),
        ],
      ),
    );
  }

  void _pickLanguage(BuildContext context, AppSettings s) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => _PickerSheet(
        title: 'Language',
        children: [
          for (final l in AppLang.values)
            _Option(
              title: l.native,
              subtitle: l.english,
              selected: s.lang == l,
              onTap: () {
                s.setLang(l);
                Navigator.pop(ctx);
              },
            ),
        ],
      ),
    );
  }

  void _pickCountry(BuildContext context, AppSettings s) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => _PickerSheet(
        title: 'Country',
        children: [
          for (final c in countries)
            _Option(
              title: '${c.flag}  ${tr(c.name)}',
              subtitle: c.capital,
              selected: s.countryCode == c.code,
              onTap: () {
                s.setCountry(c);
                Navigator.pop(ctx);
              },
            ),
        ],
      ),
    );
  }

  void _pickMethod(BuildContext context, AppSettings s) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => _PickerSheet(
        title: 'Calculation method',
        children: [
          for (final e in methodLabels.entries)
            _Option(
              title: e.value,
              selected: s.method == e.key,
              onTap: () {
                s.setMethod(e.key);
                Navigator.pop(ctx);
              },
            ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.text);
  final String text;
  @override
  Widget build(BuildContext context) =>
      SectionLabel(text, padding: const EdgeInsets.fromLTRB(28, 26, 24, 10));
}

class _Sep extends StatelessWidget {
  const _Sep();
  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, indent: 66, color: context.pal.line);
}

class _IconBox extends StatelessWidget {
  const _IconBox(this.icon);
  final String icon;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: p.accent.withValues(alpha: p.dark ? 0.18 : 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: AppIcon(icon, size: 20, color: p.accent),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.value,
    this.onTap,
    this.trailing,
  });
  final String icon, title, value;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            _IconBox(icon),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: p.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ??
                (onTap != null ? const Chev() : const SizedBox.shrink()),
          ],
        ),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });
  final String icon, title, subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 9, 10, 9),
        child: Row(
          children: [
            _IconBox(icon),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: p.muted),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeTrackColor: p.accent,
              activeThumbColor: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String label, icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: selected
              ? p.accent.withValues(alpha: p.dark ? 0.2 : 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? p.accent : p.line,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                AppIcon(icon, size: 26, color: selected ? p.accent : p.muted),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? p.accent : p.ink,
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

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });
  final String label;
  final double value, min, max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Row(
      children: [
        SizedBox(
          width: 108,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: p.ink,
            ),
          ),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 26,
          child: Text(
            '${value.round()}',
            textAlign: TextAlign.end,
            style: TextStyle(fontWeight: FontWeight.w700, color: p.muted),
          ),
        ),
      ],
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.value, this.onMinus, this.onPlus});
  final int value;
  final VoidCallback? onMinus, onPlus;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    Widget btn(String icon, VoidCallback? f) => InkResponse(
      onTap: f,
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: AppIcon(icon, size: 22, color: f == null ? p.line : p.accent),
      ),
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: p.line),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            btn(AppIcons.removeCircleOutline, onMinus),
            SizedBox(
              width: 26,
              child: Text(
                value > 0 ? '+$value' : '$value',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: p.ink,
                ),
              ),
            ),
            btn(AppIcons.addCircleOutline, onPlus),
          ],
        ),
      ),
    );
  }
}

class _PickerSheet extends StatelessWidget {
  const _PickerSheet({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: kSerif,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
            ),
            Flexible(child: ListView(shrinkWrap: true, children: children)),
          ],
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.rtlSubtitle = false,
  });
  final String title;
  final String? subtitle;
  final bool rtlSubtitle, selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return InkWell(
      onTap: onTap,
      child: Container(
        color: selected
            ? p.accent.withValues(alpha: p.dark ? 0.14 : 0.07)
            : null,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? p.accent : p.ink,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      textDirection: rtlSubtitle ? TextDirection.rtl : null,
                      style: TextStyle(
                        fontFamily: rtlSubtitle ? kArabicFont : null,
                        fontSize: rtlSubtitle ? 17 : 13,
                        color: p.muted,
                      ),
                    ),
                ],
              ),
            ),
            if (selected)
              AppIcon(AppIcons.checkCircle, size: 22, color: p.accent),
          ],
        ),
      ),
    );
  }
}
