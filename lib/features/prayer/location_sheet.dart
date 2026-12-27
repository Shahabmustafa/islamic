import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/location_service.dart';
import '../../core/settings.dart';
import '../../core/ui/app_widgets.dart';
import 'city_picker.dart';

Future<void> showLocationSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _LocationSheet(),
  );
}

class _LocationSheet extends StatelessWidget {
  const _LocationSheet();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      builder: (_, controller) => CityPicker(
        controller: controller,
        header: const SheetHeader('Choose location'),
        countryCode: s.countryCode,
        selected: s.location,
        onCity: (c) {
          s.setLocation(c);
          Navigator.pop(context);
        },
        onGps: (at) {
          unawaited(saveGpsLocation(s, at));
          Navigator.pop(context);
        },
      ),
    );
  }
}
