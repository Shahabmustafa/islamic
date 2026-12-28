import 'package:flutter/material.dart' hide Text;

import '../../core/l10n.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/names.dart';

class NamesScreen extends StatelessWidget {
  const NamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('99 Names of Allah')),
      body: SafeArea(
        top: false,
        child: ListView.separated(
          padding: const EdgeInsets.only(bottom: Gap.xl),
          itemCount: divineNames.length,
          separatorBuilder: (_, _) =>
              const Divider(indent: Gap.page, endIndent: Gap.page),
          itemBuilder: (_, i) {
            final n = divineNames[i];
            return NameRow(
              number: i + 1,
              transliteration: n.transliteration,
              meaning: n.meaning,
              arabic: n.arabic,
            );
          },
        ),
      ),
    );
  }
}
