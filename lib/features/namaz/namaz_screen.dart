import 'package:flutter/material.dart' hide Text;

import '../../core/l10n.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/namaz_guide.dart';
import 'namaz_step_screen.dart';
import 'posture_figure.dart';
import 'rakats_view.dart';
import 'reference_rows.dart';

/// Teaches the prayer: the steps with their words, and the rakats of the day.
class NamazScreen extends StatefulWidget {
  const NamazScreen({super.key});

  @override
  State<NamazScreen> createState() => _NamazScreenState();
}

class _NamazScreenState extends State<NamazScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const ScreenTitle('Learn namaz')),
    body: Column(
      children: [
        TextTabs(
          labels: const ['Method', 'Rakats'],
          index: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        Expanded(
          child: IndexedStack(
            index: _tab,
            children: const [_Method(), RakatsView()],
          ),
        ),
      ],
    ),
  );
}

class _Method extends StatelessWidget {
  const _Method();

  @override
  Widget build(BuildContext context) {
    var number = 0;
    return ListView(
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.lg, Gap.page, Gap.xl),
      children: [
        Text(
          'The Hanafi method, step by step. Tap a step to see its words and what they mean.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        for (final (title, steps) in namazParts) ...[
          SectionTitle(title),
          RowGroup(
            children: [for (final step in steps) _row(context, step, number++)],
          ),
        ],
        const SectionTitle('Sources'),
        const ReferenceRows(methodSources),
      ],
    );
  }

  Widget _row(BuildContext context, NamazStep step, int index) => AppRow(
    leading: PostureFigure(
      step.posture,
      size: 48,
      background: Theme.of(context).colorScheme.surface,
    ),
    title: '${index + 1}. ${context.tr(step.title)}',
    translateTitle: false,
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => NamazStepScreen(index: index)),
    ),
  );
}
