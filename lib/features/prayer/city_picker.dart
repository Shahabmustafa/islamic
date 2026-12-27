import 'package:flutter/material.dart' hide Text;

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/l10n.dart';
import '../../core/location_service.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/cities.dart';

/// "Use my current location", a search box and the cities of a country.
/// Used at first launch and in the location sheet.
class CityPicker extends StatefulWidget {
  const CityPicker({
    super.key,
    required this.header,
    required this.countryCode,
    required this.selected,
    required this.onCity,
    required this.onGps,
    this.controller,
    this.locate = detectLocation,
  });

  /// Title widgets above the list. They scroll with it.
  final Widget header;

  /// Its cities are listed first. null shows a short list of large cities.
  final String? countryCode;
  final AppLocation? selected;
  final ValueChanged<AppLocation> onCity;
  final ValueChanged<AppLocation> onGps;
  final ScrollController? controller;

  /// Replaced in tests.
  final Future<LocationResult> Function() locate;

  @override
  State<CityPicker> createState() => _CityPickerState();
}

class _CityPickerState extends State<CityPicker> {
  bool _busy = false;
  LocationResult? _failed;
  String _query = '';

  Future<void> _gps() async {
    setState(() {
      _busy = true;
      _failed = null;
    });
    final r = await widget.locate();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failed = r.location == null ? r : null;
    });
    if (r.location case final found?) widget.onGps(found);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final failed = _failed;
    final selected = widget.selected;
    final home = citiesOf(widget.countryCode);
    final cities = _query.trim().isNotEmpty
        ? searchCities(_query, homeCountry: widget.countryCode)
        : home.isEmpty
        ? cityList
        : [for (final c in home) c.location];

    return CustomScrollView(
      controller: widget.controller,
      slivers: [
        SliverToBoxAdapter(child: widget.header),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.page),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: _busy ? null : _gps,
                  icon: _busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const AppIcon(AppIcons.myLocation, size: 20),
                  label: Text(
                    _busy ? 'Finding your location' : 'Use my current location',
                  ),
                ),
                if (failed != null) ...[
                  const SizedBox(height: Gap.md),
                  Text(
                    failed.error!,
                    style: text.bodyMedium?.copyWith(color: scheme.error),
                  ),
                  if (failed.openSettings != null) ...[
                    const SizedBox(height: Gap.sm),
                    OutlinedButton(
                      onPressed: failed.openSettings,
                      child: const Text('Open settings'),
                    ),
                  ],
                ],
                const SectionTitle('Or pick a city'),
                SearchField(
                  hint: 'Search city',
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: Gap.sm),
                if (cities.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Gap.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('No city found', style: text.bodyLarge),
                        Text(
                          'Try the nearest larger city, or use your current location.',
                          style: text.bodyMedium,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        SliverList.separated(
          itemCount: cities.length,
          separatorBuilder: (_, _) =>
              const Divider(indent: Gap.page, endIndent: Gap.page),
          itemBuilder: (_, i) {
            final c = cities[i];
            final on = selected?.name == c.name;
            return AppRow(
              horizontalPadding: Gap.page,
              title: c.name,
              selected: on,
              trailing: on
                  ? AppIcon(AppIcons.checkCircle, color: scheme.primary)
                  : const SizedBox.shrink(),
              onTap: () => widget.onCity(c),
            );
          },
        ),
        SliverPadding(
          padding: EdgeInsets.only(
            bottom:
                Gap.xl +
                MediaQuery.viewPaddingOf(context).bottom +
                MediaQuery.viewInsetsOf(context).bottom,
          ),
        ),
      ],
    );
  }
}
