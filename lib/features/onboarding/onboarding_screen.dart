import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/l10n.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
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
    final p = context.pal;
    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (c, a) => FadeTransition(
            opacity: a,
            child: SlideTransition(position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(a), child: c),
          ),
          child: KeyedSubtree(key: ValueKey(_step), child: _step == 0 ? _language(p) : _countryStep(p)),
        ),
      ),
    );
  }

  // ── Step 1: language
  Widget _language(Pal p) {
    final s = context.watch<AppSettings>();
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
            children: [
              FadeIn(
                child: Column(children: [
                  Container(
                    width: 92,
                    height: 92,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: p.dark ? const [Color(0xFF1E4A3B), Color(0xFF0F2B22)] : const [Color(0xFF2A7059), Color(0xFF163F32)]),
                      boxShadow: [BoxShadow(color: p.accent.withValues(alpha: 0.3), blurRadius: 24, offset: const Offset(0, 10))],
                    ),
                    alignment: Alignment.center,
                    child: const AppIcon(AppIcons.mosqueDome, size: 48, color: Colors.white),
                  ),
                  const SizedBox(height: 18),
                  Text('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ', textDirection: TextDirection.rtl, style: TextStyle(fontFamily: kArabicFont, fontSize: 26, height: 1.8, color: p.gold)),
                  const SizedBox(height: 10),
                  Text('Welcome', style: TextStyle(fontFamily: kSerif, fontSize: 40, fontWeight: FontWeight.w700, height: 1.1, color: p.ink)),
                ]),
              ),
              const Ornament(padding: EdgeInsets.symmetric(vertical: 18)),
              FadeIn(
                index: 1,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Choose your language', style: TextStyle(fontFamily: kSerif, fontSize: 26, fontWeight: FontWeight.w700, color: p.ink)),
                  const SizedBox(height: 6),
                  Text('The whole app and the Quran translation will use it.', style: TextStyle(fontSize: 14.5, height: 1.45, color: p.muted)),
                ]),
              ),
              const SizedBox(height: 18),
              for (final l in AppLang.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ChoiceCard(
                    selected: s.lang == l,
                    onTap: () => s.setLang(l),
                    leading: Text(l.native, style: TextStyle(fontFamily: l == AppLang.ur ? kUrduFont : kSerif, fontSize: l == AppLang.ur ? 24 : 26, height: l == AppLang.ur ? 1.9 : 1.2, fontWeight: FontWeight.w700, color: p.ink)),
                    sub: l.english,
                  ),
                ),
            ],
          ),
        ),
        _BottomBar(primary: 'Continue', onPrimary: () => setState(() => _step = 1)),
      ],
    );
  }

  // ── Step 2: country
  Widget _countryStep(Pal p) {
    context.watch<AppSettings>();
    final q = _query.trim().toLowerCase();
    final list = [
      for (final c in countries)
        if (q.isEmpty || c.name.toLowerCase().contains(q) || tr(c.name).contains(q) || c.capital.toLowerCase().contains(q)) c,
    ];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 24, 0),
          child: Row(children: [
            IconButton(onPressed: () => setState(() => _step = 0), tooltip: tr('Back'), icon: AppIcon(chevStart(context), size: 28, color: p.ink)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 6),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Choose your country', style: TextStyle(fontFamily: kSerif, fontSize: 30, fontWeight: FontWeight.w700, color: p.ink)),
              const SizedBox(height: 6),
              Text('We use it to set prayer times, calculation method and your first city.', style: TextStyle(fontSize: 14.5, height: 1.45, color: p.muted)),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 6, 24, 8),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: tr('Search country'),
              prefixIcon: Padding(padding: const EdgeInsets.all(12), child: AppIcon(AppIcons.search, size: 20, color: p.muted)),
              prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            ),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? Center(child: Text('No country found', style: TextStyle(color: p.muted)))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final c = list[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ChoiceCard(
                        selected: _country?.code == c.code,
                        onTap: () => setState(() => _country = c),
                        compact: true,
                        flag: c.flag,
                        leading: Text(c.name, style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: p.ink)),
                        sub: c.capital,
                      ),
                    );
                  },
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

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({required this.selected, required this.onTap, required this.leading, required this.sub, this.flag, this.compact = false});
  final bool selected, compact;
  final VoidCallback onTap;
  final Widget leading;
  final String sub;
  final String? flag;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        color: selected ? p.accent.withValues(alpha: p.dark ? 0.16 : 0.08) : p.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: selected ? p.accent : p.line, width: selected ? 1.6 : 1),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: compact ? 12 : 16),
            child: Row(children: [
              if (flag != null) ...[Text(flag!, style: const TextStyle(fontSize: 28)), const SizedBox(width: 14)],
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  leading,
                  const SizedBox(height: 2),
                  Text(sub, style: TextStyle(fontSize: 13, color: p.muted)),
                ]),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: selected
                    ? AppIcon(AppIcons.checkCircle, key: const ValueKey('on'), size: 26, color: p.accent)
                    : Container(key: const ValueKey('off'), width: 22, height: 22, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: p.line, width: 1.6))),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.primary, required this.onPrimary, this.secondary, this.onSecondary, this.note});
  final String primary;
  final VoidCallback? onPrimary;
  final String? secondary;
  final VoidCallback? onSecondary;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 14),
      decoration: BoxDecoration(color: p.bg, border: Border(top: BorderSide(color: p.line))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(width: double.infinity, child: FilledButton(onPressed: onPrimary, child: Text(primary))),
        if (secondary != null) TextButton(onPressed: onSecondary, child: Text(secondary!, style: TextStyle(color: p.muted, fontWeight: FontWeight.w600))),
        if (note != null) Text(note!, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: p.muted)),
      ]),
    );
  }
}
