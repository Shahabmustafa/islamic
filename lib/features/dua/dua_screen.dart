import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:flutter/services.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/duas.dart';

class DuaScreen extends StatefulWidget {
  const DuaScreen({super.key});

  @override
  State<DuaScreen> createState() => _DuaScreenState();
}

class _DuaScreenState extends State<DuaScreen> {
  final _search = GlobalKey<SearchFieldState>();
  String? _category;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final list = duas.where((d) {
      if (_category != null && d.category != _category) return false;
      if (q.isEmpty) return true;
      return d.title.toLowerCase().contains(q) ||
          tr(d.title).toLowerCase().contains(q) ||
          d.english.toLowerCase().contains(q) ||
          d.urduTitle.contains(q) ||
          d.urdu.contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const ScreenTitle('Masnoon Duas')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.sm),
            child: SearchField(
              key: _search,
              hint: 'Search duas',
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: kTouchTarget,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: Gap.page - Gap.xs,
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: _category == null,
                    onSelected: (_) => setState(() => _category = null),
                  ),
                ),
                for (final c in duaCategories)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: _category == c,
                      onSelected: (_) =>
                          setState(() => _category = _category == c ? null : c),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? StateMessage(
                    icon: AppIcons.search,
                    title: 'No dua found',
                    message: 'Try another word, or clear the search.',
                    secondaryLabel: 'Clear search',
                    onSecondary: () {
                      _search.currentState?.clear();
                      setState(() => _category = null);
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      Gap.page,
                      Gap.sm,
                      Gap.page,
                      Gap.xl,
                    ),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (_, i) => _DuaItem(dua: list[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _DuaItem extends StatelessWidget {
  const _DuaItem({required this.dua});
  final Dua dua;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final ur = L10n.isUr;
    return Padding(
      padding: const EdgeInsets.only(top: Gap.lg, bottom: Gap.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (ur)
            UrduText(dua.urduTitle, size: 18)
          else
            Text(
              dua.title,
              style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
          const SizedBox(height: Gap.sm),
          ArabicText(dua.arabic),
          const SizedBox(height: Gap.sm),
          if (ur)
            UrduText(dua.urdu)
          else if (L10n.lang != AppLang.ar)
            Text(
              dua.english,
              textDirection: TextDirection.ltr,
              style: text.bodyLarge,
            ),
          Row(
            children: [
              Expanded(
                child: Text(
                  dua.reference,
                  style: text.bodyMedium?.copyWith(
                    color: colors.gold,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              IconButton(
                tooltip: context.tr('Copy'),
                // The icon ends at the page margin, like the text above it.
                alignment: AlignmentDirectional.centerEnd,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: kTouchTarget,
                  height: kTouchTarget,
                ),
                icon: AppIcon(AppIcons.copy, size: 20, color: colors.muted),
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(
                      text: [
                        dua.arabic,
                        if (L10n.lang != AppLang.ar)
                          ur ? dua.urdu : dua.english,
                        '— ${dua.reference}',
                      ].join('\n\n'),
                    ),
                  );
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('Copied')));
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
