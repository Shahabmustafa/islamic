import 'package:flutter/material.dart' hide Text;

import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';

/// Switches for the sound and the vibration of the beads.
Future<void> showTasbihFeedback(
  BuildContext context, {
  required bool sound,
  required bool vibrate,
  required ValueChanged<bool> onSound,
  required ValueChanged<bool> onVibrate,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (ctx) => StatefulBuilder(
      builder: (_, setState) {
        void setSound(bool on) {
          setState(() => sound = on);
          onSound(on);
        }

        void setVibrate(bool on) {
          setState(() => vibrate = on);
          onVibrate(on);
        }

        return SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: Gap.lg + MediaQuery.viewPaddingOf(ctx).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetHeader('Sound and vibration'),
              MergeSemantics(
                child: AppRow(
                  horizontalPadding: Gap.page,
                  title: 'Bead sound',
                  subtitle: 'No sound while the phone is on silent',
                  trailing: Switch(value: sound, onChanged: setSound),
                  onTap: () => setSound(!sound),
                ),
              ),
              MergeSemantics(
                child: AppRow(
                  horizontalPadding: Gap.page,
                  title: 'Vibration',
                  trailing: Switch(value: vibrate, onChanged: setVibrate),
                  onTap: () => setVibrate(!vibrate),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}
