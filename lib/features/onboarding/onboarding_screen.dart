import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/l10n.dart';
import '../../core/location_service.dart';
import '../../core/settings.dart';
import '../../core/quran_repo.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/countries.dart';
import '../prayer/city_picker.dart';

const _skipNote =
    'If you skip, the app will be in English. You can change it in Settings.';

/// First-launch flow: a country, a language, then a city. The first two are only
/// passed by choosing one or by skipping, which leaves the app in English.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.locate = detectLocation});

  /// Replaced in tests.
  final Future<LocationResult> Function() locate;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  Country? _country;

  /// Null until the user chooses one, so that English is not taken for a choice.
  AppLang? _lang;
  AppLocation? _city;
  String _query = '';

  /// [city] is null when the user keeps the capital of their country.
  void _finish({AppLocation? city, bool fromGps = false}) {
    final s = context.read<AppSettings>();
    if (_country case final country?) s.setCountry(country, city: city);
    if (fromGps) unawaited(nameCurrentPlace(s));
    s.completeOnboarding();
  }

  void _skipCountry() => context.read<AppSettings>()
    ..setLang(AppLang.en)
    ..completeOnboarding();

  void _skipLanguage() {
    context.read<AppSettings>().setLang(AppLang.en);
    setState(() {
      _lang = AppLang.en;
      _step = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (c, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0.06, 0),
                  end: Offset.zero,
                ).animate(a),
                child: c,
              ),
            ),
            child: KeyedSubtree(
              key: ValueKey(_step),
              child: switch (_step) {
                0 => _countryStep(),
                1 => _languageStep(_country!),
                _ => _cityStep(_country!),
              },
            ),
          ),
        ),
      ),
    );
  }

  // ── Step 1: country
  Widget _countryStep() {
    context.watch<AppSettings>();
    final text = Theme.of(context).textTheme;
    final list = searchCountries(_query);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Gap.page,
                  Gap.page,
                  Gap.page,
                  Gap.lg,
                ),
                child: ArabicText(
                  context.read<QuranRepo>().bismillah,
                  size: 26,
                  isQuran: true,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Gap.page,
                  0,
                  Gap.page,
                  Gap.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Choose your country', style: text.headlineMedium),
                    Text(
                      'It sets how prayer times are calculated.',
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: Gap.lg),
                    SearchField(
                      hint: 'Search country',
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ],
                ),
              ),
              if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(Gap.page),
                  child: Text('No country found', style: text.bodyMedium),
                ),
              for (final c in list)
                _Choice(
                  leading: CountryFlag(c.flagAsset),
                  title: c.name,
                  selected: _country?.code == c.code,
                  onTap: () => setState(() {
                    if (_country?.code != c.code) _city = null;
                    _country = c;
                  }),
                ),
            ],
          ),
        ),
        _BottomBar(
          primary: 'Continue',
          onPrimary: _country == null ? null : () => setState(() => _step = 1),
          secondary: 'Skip for now',
          onSecondary: _skipCountry,
          note: _skipNote,
        ),
      ],
    );
  }

  // ── Step 2: language
  Widget _languageStep(Country country) {
    final s = context.watch<AppSettings>();
    final text = Theme.of(context).textTheme;
    // The language of the country is the likeliest choice.
    final languages = {country.lang, ...AppLang.values};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: BackButton(onPressed: () => setState(() => _step = 0)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Gap.page,
                  0,
                  Gap.page,
                  Gap.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Choose your language', style: text.headlineMedium),
                    Text(
                      'The whole app and the Quran translation will use it.',
                      style: text.bodyMedium,
                    ),
                  ],
                ),
              ),
              for (final l in languages)
                _Choice(
                  title: l.native,
                  translateTitle: false,
                  subtitle: l.subtitle,
                  selected: _lang == l,
                  onTap: () {
                    _lang = l;
                    s.setLang(l);
                  },
                ),
            ],
          ),
        ),
        _BottomBar(
          primary: 'Continue',
          onPrimary: _lang == null ? null : () => setState(() => _step = 2),
          secondary: 'Skip for now',
          onSecondary: _skipLanguage,
          note: _skipNote,
        ),
      ],
    );
  }

  // ── Step 3: city
  Widget _cityStep(Country country) {
    context.watch<AppSettings>();
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: CityPicker(
            locate: widget.locate,
            header: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BackButton(onPressed: () => setState(() => _step = 1)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Gap.page,
                    0,
                    Gap.page,
                    Gap.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Choose your city', style: text.headlineMedium),
                      Text(
                        'Prayer times change by several minutes from one city to the next.',
                        style: text.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            countryCode: country.code,
            selected: _city,
            onCity: (c) => setState(() => _city = c),
            onGps: (at) => _finish(city: at, fromGps: true),
          ),
        ),
        _BottomBar(
          primary: 'Get started',
          onPrimary: _city == null ? null : () => _finish(city: _city),
          secondary: 'Use ${country.capital} for now',
          onSecondary: _finish,
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
    this.leading,
    this.translateTitle = true,
  });
  final bool translateTitle;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) => AppRow(
    horizontalPadding: Gap.page,
    leading: leading,
    title: title,
    translateTitle: translateTitle,
    subtitle: subtitle,
    selected: selected,
    trailing: PrayerCheck(value: selected),
    onTap: onTap,
  );
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.primary,
    required this.onPrimary,
    this.secondary,
    this.onSecondary,
    this.note,
  });
  final String primary;
  final VoidCallback? onPrimary;
  final String? secondary;
  final VoidCallback? onSecondary;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.md, Gap.page, Gap.md),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.of(context).hairline)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(onPressed: onPrimary, child: Text(primary)),
          if (secondary != null)
            TextButton(onPressed: onSecondary, child: Text(secondary!)),
          if (note != null)
            Text(
              note!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}
