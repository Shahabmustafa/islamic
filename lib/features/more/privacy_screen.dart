import 'package:flutter/material.dart' hide Text;
import 'package:flutter/widgets.dart' as w show Text;

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/privacy_policy.dart';

/// The privacy policy. It is part of the app, so it also opens offline.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context); // rebuild when the language changes
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const ScreenTitle('Privacy policy')),
      body: SafeArea(
        top: false,
        child: SelectionArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.xl),
            children: [
              Text(
                'Last updated ${fmtDate(privacyUpdated)}',
                style: text.bodyMedium,
              ),
              for (final section in privacyPolicy(urdu: L10n.isUr)) ...[
                SectionTitle(section.title),
                for (final (i, paragraph) in section.body.indexed) ...[
                  if (i > 0) const SizedBox(height: Gap.sm),
                  // Already in the right language, so not through tr().
                  w.Text(paragraph, style: text.bodyLarge),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
