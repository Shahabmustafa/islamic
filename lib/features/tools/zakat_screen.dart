import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';

import '../../core/l10n.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';

class ZakatScreen extends StatefulWidget {
  const ZakatScreen({super.key});

  @override
  State<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends State<ZakatScreen> {
  // Nisab: 52.5 tola silver (612.36 g) or 7.5 tola gold (87.48 g).
  static const _silverNisabG = 612.36;
  static const _goldNisabG = 87.48;

  final _c = <String, TextEditingController>{
    for (final k in [
      'silverPrice',
      'goldPrice',
      'cash',
      'goldG',
      'silverG',
      'stock',
      'owed',
      'debts',
    ])
      k: TextEditingController(),
  };
  bool _silverBasis = true;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// Null when the text is not a number of zero or more.
  static double? _parse(String raw) {
    final t = raw.replaceAll(',', '').trim();
    if (t.isEmpty) return 0;
    final v = double.tryParse(t);
    return v == null || !v.isFinite || v < 0 ? null : v;
  }

  double _v(String k) => _parse(_c[k]!.text) ?? 0;

  Widget _field(String k, String label, {String? suffix}) {
    final invalid = _parse(_c[k]!.text) == null;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: Gap.xs),
          Semantics(
            label: context.tr(label),
            child: TextField(
              controller: _c[k],
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                LengthLimitingTextInputFormatter(15),
              ],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                // Shows the unit before anything is typed.
                floatingLabelBehavior: FloatingLabelBehavior.always,
                suffixText: suffix == null ? null : context.tr(suffix),
                errorText: invalid
                    ? context.tr('Enter a number, for example 1500.50')
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final goldValue = _v('goldG') * _v('goldPrice');
    final silverValue = _v('silverG') * _v('silverPrice');
    final assets =
        _v('cash') + goldValue + silverValue + _v('stock') + _v('owed');
    final net = assets - _v('debts');
    final nisabPrice = _silverBasis ? _v('silverPrice') : _v('goldPrice');
    final nisab = (_silverBasis ? _silverNisabG : _goldNisabG) * nisabPrice;
    final ready = nisabPrice > 0;
    final due = ready && net >= nisab;
    final zakat = due ? net * 0.025 : 0.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Zakat Calculator')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.xl),
        children: [
          Text(
            'Enter today\'s market prices yourself so the nisab is always current. All amounts in your own currency.',
            style: text.bodyMedium,
          ),
          const SizedBox(height: Gap.lg),
          ChoiceRow(
            labels: const ['Silver nisab (612.36 g)', 'Gold nisab (87.48 g)'],
            selected: {_silverBasis ? 0 : 1},
            onTap: (i) => setState(() => _silverBasis = i == 0),
          ),
          const SizedBox(height: Gap.lg),
          _field('silverPrice', 'Silver price per gram', suffix: 'per g'),
          _field('goldPrice', 'Gold price per gram', suffix: 'per g'),
          const Divider(),
          const SizedBox(height: Gap.lg),
          _field('cash', 'Cash in hand and bank'),
          _field('goldG', 'Gold you own', suffix: 'grams'),
          _field('silverG', 'Silver you own', suffix: 'grams'),
          _field('stock', 'Business stock (market value)'),
          _field('owed', 'Money others owe you (sure to be returned)'),
          _field('debts', 'Debts you owe (due now)'),
          const SizedBox(height: Gap.sm),
          Material(
            color: due ? AppColors.of(context).selectedRow : cs.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Corner.group),
              side: BorderSide(color: AppColors.of(context).hairline),
            ),
            child: Padding(
              padding: const EdgeInsets.all(Gap.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row('Total zakatable wealth', assets),
                  _row('Less: debts', -_v('debts')),
                  const Divider(height: Gap.lg),
                  _row('Net wealth', net),
                  _row('Nisab threshold', nisab),
                  const SizedBox(height: Gap.md),
                  Text(
                    !ready
                        ? 'Enter the ${_silverBasis ? 'silver' : 'gold'} price to see the nisab.'
                        : due
                        ? 'Zakat due (2.5%)'
                        : 'Below nisab. Zakat is not obligatory.',
                    style: text.titleSmall,
                  ),
                  if (due)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _money(zakat),
                        style: TextStyle(
                          fontSize: 32,
                          height: 1.3,
                          fontWeight: FontWeight.w600,
                          color: cs.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Gap.md),
          Text(
            'Zakat is due on wealth held for a full lunar year. This is a guide only; please consult a trusted scholar for your situation.',
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }

  /// "1,250,000.00"
  static String _money(double v) => v
      .toStringAsFixed(2)
      .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+\.)'), (m) => '${m[1]},');

  Widget _row(String label, double v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Gap.xs),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: Gap.sm),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              _money(v == 0 ? 0 : v),
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    ),
  );
}
