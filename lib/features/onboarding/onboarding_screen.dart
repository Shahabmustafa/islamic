import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/l10n.dart';
import '../../core/settings.dart';
import '../../core/quran_repo.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/countries.dart';

/// First-launch flow: pick a language, then a country.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  Country? _country;
  String _query = '';

  void _finish({required bool skip}) {
    final s = context.read<AppSettings>();
    if (!skip && _country != null) s.setCountry(_country!);
    s.completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
            child: _step == 0 ? _language() : _countryStep(),
          ),
        ),
      ),
    );
  }

  // ── Step 1: language
  Widget _language() {
    final s = context.watch<AppSettings>();
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(Gap.page),
            children: [
              ArabicText(
                context.read<QuranRepo>().bismillah,
                size: 26,
                isQuran: true,
              ),
              const SizedBox(height: Gap.xl),
              Text('Welcome', style: text.headlineMedium),
              const SizedBox(height: Gap.sm),
              Text('Choose your language', style: text.bodyLarge),
              Text(
                'The whole app and the Quran translation will use it.',
                style: text.bodyMedium,
              ),
              const SizedBox(height: Gap.lg),
              RowGroup(
                children: [
                  for (final l in AppLang.values)
                    _Choice(
                      title: l.native,
                      subtitle: l.english,
                      selected: s.lang == l,
                      onTap: () => s.setLang(l),
                    ),
                ],
              ),
            ],
          ),
        ),
        _BottomBar(
          primary: 'Continue',
          onPrimary: () => setState(() => _step = 1),
        ),
      ],
    );
  }

  // ── Step 2: country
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
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: BackButton(onPressed: () => setState(() => _step = 0)),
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
                      'We use it to set prayer times, calculation method and your first city.',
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
                  leading: Text(c.flag, style: const TextStyle(fontSize: 24)),
                  title: c.name,
                  subtitle: c.capital,
                  selected: _country?.code == c.code,
                  onTap: () => setState(() => _country = c),
                ),
            ],
          ),
        ),
        _BottomBar(
          primary: 'Get started',
          onPrimary: _country == null ? null : () => _finish(skip: false),
          secondary: 'Skip for now',
          onSecondary: () => _finish(skip: true),
          note: 'You can change these any time in Settings.',
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.leading,
  });
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) => AppRow(
    horizontalPadding: Gap.page,
    leading: leading,
    title: title,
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
