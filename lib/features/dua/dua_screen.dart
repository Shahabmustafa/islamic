import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:flutter/services.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/theme.dart';
import '../../data/duas.dart';

class DuaScreen extends StatefulWidget {
  const DuaScreen({super.key});

  @override
  State<DuaScreen> createState() => _DuaScreenState();
}

class _DuaScreenState extends State<DuaScreen> {
  String? _category;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final q = _query.trim().toLowerCase();
    final list = duas.where((d) {
      if (_category != null && d.category != _category) return false;
      if (q.isEmpty) return true;
      return d.title.toLowerCase().contains(q) ||
          d.english.toLowerCase().contains(q) ||
          d.urduTitle.contains(q) ||
          d.urdu.contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Masnoon Duas')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: context.tr('Search duas'),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: AppIcon(AppIcons.search, size: 20, color: p.muted),
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 30),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: _category == null,
                    onSelected: (_) => setState(() => _category = null),
                  ),
                ),
                for (final c in duaCategories)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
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
                ? const Center(child: Text('No dua found'))
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 8, bottom: 24),
                    itemCount: list.length,
                    itemBuilder: (_, i) =>
                        _DuaCard(dua: list[i], accent: p.accent),
                  ),
          ),
        ],
      ),
    );
  }
}

class _DuaCard extends StatelessWidget {
  const _DuaCard({required this.dua, required this.accent});
  final Dua dua;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  L10n.isUr ? dua.urduTitle : dua.title,
                  style: TextStyle(
                    fontFamily: kSerif,
                    fontWeight: FontWeight.w700,
                    fontSize: 22,
                    color: p.ink,
                  ),
                ),
              ),
              if (!L10n.isUr)
              Text(
                dua.urduTitle,
                style: TextStyle(
                  fontFamily: kUrduFont,
                  color: p.gold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            dua.arabic,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: kArabicFont,
              fontSize: 27,
              height: 2.05,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 10),
          if (L10n.isUr)
          Text(
            dua.urdu,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: kUrduFont,
              fontSize: 15.5,
              height: 2.3,
              color: p.ink.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: 8),
          if (!L10n.isUr)
          Text(
            dua.english,
            style: TextStyle(
              fontFamily: kSerif,
              fontSize: 16.5,
              height: 1.4,
              fontStyle: FontStyle.italic,
              color: p.muted,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  dua.reference.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w700,
                    color: p.gold,
                  ),
                ),
              ),
              IconButton(
                tooltip: context.tr('Copy'),
                icon: AppIcon(AppIcons.copy, size: 20, color: p.muted),
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(
                      text:
                          '${dua.arabic}\n\n${L10n.isUr ? dua.urdu : dua.english}\n\n— ${dua.reference}',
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
