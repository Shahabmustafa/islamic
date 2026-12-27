import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:provider/provider.dart';

import '../../core/location_service.dart';
import '../../core/settings.dart';
import '../../core/app_icon.dart';
import '../../core/app_icons.dart';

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
  String? _error;

  Future<void> _gps() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await detectLocation();
    if (!mounted) return;
    if (r.location != null) {
      context.read<AppSettings>().setLocation(r.location!);
      Navigator.pop(context);
    } else {
      setState(() {
        _busy = false;
        _error = r.error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      builder: (_, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const Text(
            'Choose location',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _busy ? null : _gps,
            icon: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const AppIcon(AppIcons.myLocation),
            label: const Text('Use my current location'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 16),
          const Text(
            'Or pick a city',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          for (final c in cityList)
            ListTile(
              leading: const AppIcon(AppIcons.locationCity),
              title: Text(c.name),
              trailing: s.location.name == c.name
                  ? const AppIcon(AppIcons.checkCircle)
                  : null,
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
