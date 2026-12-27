import 'package:flutter/material.dart' hide Text;

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';

/// Explains the end of each prayer time and where the rule comes from.
Future<void> showPrayerEndsSheet(BuildContext context, DateTime midnight) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _PrayerEndsSheet(midnight),
  );
}

class _PrayerEndsSheet extends StatelessWidget {
  const _PrayerEndsSheet(this.midnight);
  final DateTime midnight;

  static const _rules = [
    ('Fajr', 'Ends at sunrise.'),
    ('Dhuhr', 'Ends when Asr begins. This follows your Hanafi Asr setting.'),
    (
      'Asr',
      'Ends at sunset. Delaying it until the sun turns pale is disliked.',
    ),
    (
      'Maghrib',
      'Ends when twilight is over and Isha begins. Many scholars count from the red twilight, which ends a little earlier.',
    ),
    (
      'Isha',
      'Ends when Fajr begins, in the Hanafi school. Delaying it past the middle of the night without a reason is disliked.',
    ),
    (
      'Sehri and iftar',
      'Sehri ends when Fajr begins. Iftar is at sunset. Moving a prayer to match your masjid never makes sehri later or iftar earlier.',
    ),
  ];

  // Checked on 27 Dec 2026 against sunnah.com and seekersguidance.org.
  static const _sources = [
    'Prayer times: Sahih Muslim 612. It gives the time of Isha as up to the middle of the night.',
    'Isha until Fajr: al-Shurunbulali, Maraqi al-Falah; Durr al-Mukhtar with Radd al-Muhtar 1/361.',
    'Sehri: Quran 2:187. Iftar: Sahih al-Bukhari 1954.',
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      builder: (_, controller) => ListView(
        controller: controller,
        padding: EdgeInsets.only(
          bottom: Gap.xl + MediaQuery.viewPaddingOf(context).bottom,
        ),
        children: [
          const SheetHeader('When each prayer ends'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.page),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (name, rule) in _rules) ...[
                  Text(name, style: text.bodyLarge),
                  Text(rule, style: text.bodyMedium),
                  if (name == 'Isha')
                    Text(
                      'Middle of this night: ${fmtTime(midnight)}',
                      style: text.bodyMedium,
                    ),
                  const SizedBox(height: Gap.md),
                ],
                const SectionTitle('Sources'),
                for (final s in _sources) ...[
                  Text(s, style: text.bodyMedium),
                  const SizedBox(height: Gap.sm),
                ],
                const SizedBox(height: Gap.sm),
                Text(
                  'Times are calculated and can be off by a minute or two, so stop eating a few minutes early and do not leave a prayer to its last minutes. For your own case, ask a scholar you trust.',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
