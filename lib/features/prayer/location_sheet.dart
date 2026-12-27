import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:provider/provider.dart';

import '../../core/location_service.dart';
import '../../core/settings.dart';
import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';

Future<void> showLocationSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _LocationSheet(),
  );
}

class _LocationSheet extends StatefulWidget {
  const _LocationSheet();

  @override
  State<_LocationSheet> createState() => _LocationSheetState();
}

class _LocationSheetState extends State<_LocationSheet> {
  bool _busy = false;
  LocationResult? _failed;
  String _query = '';

  Future<void> _gps() async {
    setState(() {
      _busy = true;
      _failed = null;
    });
    final r = await detectLocation();
    if (!mounted) return;
    if (r.location != null) {
      unawaited(saveGpsLocation(context.read<AppSettings>(), r.location!));
      Navigator.pop(context);
    } else {
      setState(() {
        _busy = false;
        _failed = r;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final scheme = Theme.of(context).colorScheme;
    final q = _query.trim().toLowerCase();
    final cities = [
      for (final c in cityList)
        if (c.name.toLowerCase().contains(q)) c,
    ];
    final failed = _failed;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      builder: (_, controller) => ListView(
        controller: controller,
        padding: EdgeInsets.only(
          bottom:
              Gap.xl +
              MediaQuery.viewPaddingOf(context).bottom +
              MediaQuery.viewInsetsOf(context).bottom,
        ),
        children: [
          const SheetHeader('Choose location'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.page),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  onPressed: _busy ? null : _gps,
                  icon: _busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const AppIcon(AppIcons.myLocation, size: 20),
                  label: const Text('Use my current location'),
                ),
                if (failed != null) ...[
                  const SizedBox(height: Gap.md),
                  Text(
                    failed.error!,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: scheme.error),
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
                    child: Text(
                      'No city found',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
              ],
            ),
          ),
          for (final c in cities)
            AppRow(
              horizontalPadding: Gap.page,
              title: c.name,
              selected: s.location.name == c.name,
              trailing: s.location.name == c.name
                  ? AppIcon(AppIcons.checkCircle, color: scheme.primary)
                  : const SizedBox.shrink(),
              onTap: () {
                s.setLocation(c);
                Navigator.pop(context);
              },
            ),
        ],
      ),
    );
  }
}
