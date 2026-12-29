import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/settings.dart';
import '../../core/quran_repo.dart';
import '../../core/widget_service.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/countries.dart';
import '../../data/quran_editions.dart';
import '../../data/reciters.dart';
import '../../data/takbir_voices.dart';
import '../prayer/location_sheet.dart';
import '../prayer/masjid_times_screen.dart';

import '../quran/editions_screen.dart';
import '../quran/now_playing_screen.dart';
import '../account/account_screen.dart';
import 'alert_check_screen.dart';
import 'notification_toggle.dart';
import 'azan_screen.dart';
import 'privacy_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _themes = [ThemeMode.system, ThemeMode.light, ThemeMode.dark];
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
    final text = Theme.of(context).textTheme;
    final keys = _prayers.keys.toList();

    return Scaffold(
      appBar: AppBar(title: const ScreenTitle('Settings')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.xl),
          children: [
            const AccountRow(),
            const SectionTitle('Appearance'),
            ChoiceRow(
              labels: const ['System', 'Light', 'Dark'],
              selected: {_themes.indexOf(s.themeMode)},
              onTap: (i) => s.setThemeMode(_themes[i]),
            ),

            const SectionTitle('Language & region'),
            RowGroup(
              children: [
                AppRow(
                  icon: AppIcons.translate,
                  title: 'Language',
                  subtitle: s.lang.native,
                  onTap: () => _pickLanguage(context, s),
                ),
                AppRow(
                  icon: AppIcons.map,
                  title: 'Country',
                  subtitle: countryByCode(s.countryCode)?.name ?? 'Not set',
                  onTap: () => _pickCountry(context, s),
                ),
              ],
            ),

            const SectionTitle('Quran'),
            RowGroup(
              children: [
                AppRow(
                  icon: AppIcons.mic,
                  title: 'Reciter',
                  subtitle: reciterById(s.reciterId).label(L10n.lang),
                  onTap: () => showReciterPicker(context),
                ),
                _switchRow(
                  icon: AppIcons.translate,
                  title: 'Urdu translation',
                  subtitle: 'Fateh Muhammad Jalandhry',
                  value: s.showUrdu,
                  onChanged: s.setShowUrdu,
                ),
                _switchRow(
                  icon: AppIcons.translate,
                  title: 'English translation',
                  subtitle: 'Sahih International',
                  value: s.showEnglish,
                  onChanged: s.setShowEnglish,
                ),
                AppRow(
                  icon: AppIcons.autoStories,
                  title: 'More translations and tafseer',
                  subtitle: 'Pashto, Persian and others',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const EditionsScreen()),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Gap.lg,
                    Gap.sm,
                    Gap.lg,
                    Gap.xs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Live preview so the sliders have visible effect.
                      ArabicText(
                        context.read<QuranRepo>().bismillah,
                        size: s.arabicSize,
                        isQuran: true,
                      ),
                      if (s.showEnglish ||
                          editionForLanguage(s.lang.code) != null) ...[
                        const SizedBox(height: Gap.sm),
                        Text(
                          'In the name of Allah, the Entirely Merciful, the Especially Merciful.',
                          style: TextStyle(fontSize: s.transSize, height: 1.5),
                        ),
                      ],
                      const SizedBox(height: Gap.md),
                      FontSizeSlider(
                        label: 'Arabic size',
                        value: s.arabicSize,
                        min: 22,
                        max: 48,
                        onChanged: s.setArabicSize,
                      ),
                      FontSizeSlider(
                        label: 'Translation size',
                        value: s.transSize,
                        min: 13,
                        max: 26,
                        onChanged: s.setTransSize,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SectionTitle('Notifications'),
            RowGroup(
              children: [
                Column(
                  children: [
                    _switchRow(
                      icon: AppIcons.accessTime,
                      title: 'Prayer time alerts',
                      subtitle:
                          'Says “Allahu Akbar” when each prayer begins, even if the app is closed',
                      value: s.prayerAlerts,
                      onChanged: (v) =>
                          toggleNotification(context, v, s.setPrayerAlerts),
                    ),
                    if (s.prayerAlerts)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          Gap.lg,
                          Gap.xs,
                          Gap.lg,
                          Gap.md,
                        ),
                        child: ChoiceRow(
                          multiple: true,
                          labels: _prayers.values.toList(),
                          selected: {
                            for (var i = 0; i < keys.length; i++)
                              if (s.alertPrayers.contains(keys[i])) i,
                          },
                          onTap: (i) => s.toggleAlertPrayer(keys[i]),
                        ),
                      ),
                  ],
                ),
                if (s.prayerAlerts) ...[
                  AppRow(
                    icon: AppIcons.playCircleFill,
                    title: 'Azan for each prayer',
                    subtitle: 'Choose a voice for each prayer, or mute it',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AzanScreen()),
                    ),
                  ),
                  const AlertCheckRow(),
                ],
                const EventAlertsRow(icon: AppIcons.calendarMonth),
                _switchRow(
                  icon: AppIcons.menuBook,
                  title: 'Daily Quran reminder',
                  subtitle: 'A notification at your chosen time every day',
                  value: s.quranReminder,
                  onChanged: (v) =>
                      toggleNotification(context, v, s.setQuranReminder),
                ),
                if (s.quranReminder)
                  AppRow(
                    icon: AppIcons.accessTime,
                    title: 'Reminder time',
                    subtitle: TimeOfDay(
                      hour: s.quranHour,
                      minute: s.quranMinute,
                    ).format(context),
                    onTap: () => _pickReminderTime(context, s),
                  ),
              ],
            ),

            const SectionTitle('Prayer times'),
            RowGroup(
              children: [
                AppRow(
                  icon: AppIcons.place,
                  title: 'Location',
                  subtitle: s.location.name,
                  onTap: () => showLocationSheet(context),
                ),
                AppRow(
                  icon: AppIcons.mosque,
                  title: 'Match my masjid',
                  subtitle: 'Move prayer times, add jamaat and Jumu’ah',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const MasjidTimesScreen(),
                    ),
                  ),
                ),
                AppRow(
                  icon: AppIcons.calculate,
                  title: 'Calculation method',
                  subtitle: methodLabels[s.method] ?? '',
                  onTap: () => _pickMethod(context, s),
                ),
                _switchRow(
                  icon: AppIcons.wbSunny,
                  title: 'Hanafi Asr',
                  subtitle: s.hanafi
                      ? 'Shadow twice the object (Hanafi)'
                      : 'Shadow once the object (Shafi, Maliki, Hanbali)',
                  value: s.hanafi,
                  onChanged: s.setHanafi,
                ),
                AppRow(
                  icon: AppIcons.calendarMonth,
                  title: 'Hijri adjustment',
                  subtitle: 'Match your local moon sighting',
                  trailing: ValueStepper(
                    label: signed(s.hijriOffset),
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

            if (WidgetService.supported) ...[
              const SectionTitle('Home screen widget'),
              RowGroup(
                children: [
                  AppRow(
                    icon: AppIcons.gridViewRounded,
                    title: 'Home screen widget',
                    subtitle: 'Next prayer with live countdown',
                    trailing: SmallButton(
                      label: 'Add',
                      onPressed: () => _addWidget(context),
                    ),
                  ),
                ],
              ),
            ],

            const SectionTitle('About & sources'),
            RowGroup(
              children: [
                AppRow(
                  icon: AppIcons.verifiedOutlined,
                  title: 'Privacy policy',
                  subtitle: 'What the app saves and what it sends',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PrivacyScreen(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.lg),
            for (final e in const [
              (
                'Quran text',
                'Uthmani script and translations from the Tanzil project via alquran.cloud.',
              ),
              (
                'Mushaf pages',
                'Line breaks of the King Fahd Complex mushaf from quran-text by quran.ws (CC BY 4.0).',
              ),
              (
                'More translations and tafseer',
                'QuranEnc.com. The version is shown with each text.',
              ),
              (
                'Hadith',
                'Text, translations, grades and explanations from HadeethEnc.com, shown unchanged.',
              ),
              (
                'Recitation',
                'Streams from everyayah.com. Downloaded surahs play without internet.',
              ),
              (
                'Prayer & Qibla',
                'Calculated offline on your device with the Adhan library.',
              ),
              (
                'City locations',
                'From GeoNames (geonames.org), licensed under CC BY 4.0.',
              ),
              (
                'Duas',
                'Given with their hadith or Quran references; please verify with a qualified scholar.',
              ),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.$1, style: text.bodyLarge),
                    Text(e.$2, style: text.bodyMedium),
                  ],
                ),
              ),
            Text('Reciter photos', style: text.bodyLarge),
            Text('From Wikimedia Commons, cropped.', style: text.bodyMedium),
            for (final r in reciters)
              if (r.photoCredit case final credit?)
                Text(
                  '${r.name}: $credit',
                  textDirection: TextDirection.ltr,
                  style: text.bodySmall,
                ),
            const SizedBox(height: Gap.md),
            Text('Allahu Akbar voices', style: text.bodyLarge),
            Text(
              'Parts of longer recordings, with less noise and even loudness.',
              style: text.bodyMedium,
            ),
            for (final v in TakbirVoice.values)
              Text(
                '${v.title}: ${v.credit}',
                textDirection: TextDirection.ltr,
                style: text.bodySmall,
              ),
            const SizedBox(height: Gap.md),
            Text('Noorvia · Islamic Companion', style: text.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _switchRow({
    required String icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => MergeSemantics(
    child: AppRow(
      icon: icon,
      title: title,
      subtitle: subtitle,
      trailing: Switch(value: value, onChanged: onChanged),
      onTap: () => onChanged(!value),
    ),
  );

  Future<void> _pickReminderTime(BuildContext context, AppSettings s) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: s.quranHour, minute: s.quranMinute),
    );
    if (t != null) s.setQuranTime(t.hour, t.minute);
  }

  Future<void> _addWidget(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await WidgetService.requestPin();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Widget requested. Confirm it on your home screen.'
              : 'Touch and hold your home screen, choose Widgets, then Noorvia.',
        ),
      ),
    );
  }

  void _pickLanguage(BuildContext context, AppSettings s) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _PickerSheet(
        title: 'Language',
        children: [
          for (final l in AppLang.values)
            _Option(
              title: l.native,
              translateTitle: false,
              subtitle: l.subtitle,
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
      isScrollControlled: true,
      builder: (_) => _CountrySheet(settings: s),
    );
  }

  void _pickMethod(BuildContext context, AppSettings s) {
    showModalBottomSheet<void>(
      context: context,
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

class _PickerSheet extends StatelessWidget {
  const _PickerSheet({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeader(title),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: Gap.lg),
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Country list with search. A new country is followed by the choice of city.
class _CountrySheet extends StatefulWidget {
  const _CountrySheet({required this.settings});
  final AppSettings settings;

  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final list = searchCountries(_query);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      builder: (_, controller) => Column(
        children: [
          const SheetHeader('Country'),
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.sm),
            child: SearchField(
              hint: 'Search country',
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: ListView(
              controller: controller,
              padding: EdgeInsets.only(
                bottom:
                    Gap.lg +
                    MediaQuery.viewPaddingOf(context).bottom +
                    MediaQuery.viewInsetsOf(context).bottom,
              ),
              children: [
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(Gap.page),
                    child: Text(
                      'No country found',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                for (final c in list)
                  _Option(
                    leading: CountryFlag(c.flagAsset),
                    title: c.name,
                    selected: widget.settings.countryCode == c.code,
                    onTap: () {
                      final navigator = Navigator.of(context);
                      final isNew = widget.settings.countryCode != c.code;
                      if (isNew) widget.settings.setCountry(c);
                      navigator.pop();
                      if (isNew) showLocationSheet(navigator.context);
                    },
                  ),
              ],
            ),
          ),
        ],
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
    this.leading,
    this.translateTitle = true,
  });
  final bool translateTitle;
  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppRow(
    horizontalPadding: Gap.page,
    leading: leading,
    title: title,
    translateTitle: translateTitle,
    subtitle: subtitle,
    selected: selected,
    trailing: selected
        ? AppIcon(
            AppIcons.checkCircle,
            color: Theme.of(context).colorScheme.primary,
          )
        : const SizedBox.shrink(),
    onTap: onTap,
  );
}
