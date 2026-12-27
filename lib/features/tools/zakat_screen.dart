import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';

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

  double _v(String k) =>
      double.tryParse(_c[k]!.text.replaceAll(',', '').trim()) ?? 0;

  Widget _field(String k, String label, {String? hint, String? suffix}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: _c[k],
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            suffixText: suffix,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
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
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text(
            'Enter today\'s market prices yourself so the nisab is always current. All amounts in your own currency.',
            style: TextStyle(
              color: cs.onSurface.withValues(alpha: 0.65),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: true,
                label: Text('Silver nisab (612.36 g)'),
              ),
              ButtonSegment(value: false, label: Text('Gold nisab (87.48 g)')),
            ],
            selected: {_silverBasis},
            onSelectionChanged: (v) => setState(() => _silverBasis = v.first),
          ),
          const SizedBox(height: 16),
          _field('silverPrice', 'Silver price per gram', suffix: 'per g'),
          _field('goldPrice', 'Gold price per gram', suffix: 'per g'),
          const Divider(height: 28),
          _field('cash', 'Cash in hand and bank'),
          _field('goldG', 'Gold you own', suffix: 'grams'),
          _field('silverG', 'Silver you own', suffix: 'grams'),
          _field('stock', 'Business stock (market value)'),
          _field('owed', 'Money others owe you (sure to be returned)'),
          _field('debts', 'Debts you owe (due now)'),
          const SizedBox(height: 8),
          Card(
            color: due ? cs.primary.withValues(alpha: 0.12) : null,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row('Total zakatable wealth', assets),
                  _row('Less: debts', -_v('debts')),
                  const Divider(),
                  _row('Net wealth', net),
                  _row('Nisab threshold', nisab),
                  const SizedBox(height: 12),
                  Text(
                    !ready
                        ? 'Enter the ${_silverBasis ? 'silver' : 'gold'} price to see the nisab.'
                        : due
                        ? 'Zakat due (2.5%)'
                        : 'Below nisab — zakat is not obligatory.',
                    style: TextStyle(
                      color: cs.onSurface.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (due)
                    Text(
                      zakat.toStringAsFixed(2),
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: cs.primary,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Zakat is due on wealth held for a full lunar year. This is a guide only; please consult a trusted scholar for your situation.',
            style: TextStyle(
              color: cs.onSurface.withValues(alpha: 0.55),
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String l, double v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(child: Text(l)),
        Text(
          v.toStringAsFixed(2),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}
