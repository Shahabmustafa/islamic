import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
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

  Widget _amount(
    String k,
    String label, {
    String? unit,
    String? note,
    bool last = false,
  }) => _AmountRow(
    label: label,
    controller: _c[k]!,
    unit: unit,
    note: note,
    invalid: _parse(_c[k]!.text) == null,
    last: last,
    onChanged: () => setState(() {}),
  );

  /// Gold and silver are entered by weight, so the row says what they are
  /// worth, or that the price is still missing.
  String? _metalNote(double grams, double price, String missing) {
    if (grams == 0) return null;
    // The mark keeps the sign in front of the number in Urdu and Arabic too.
    return price == 0 ? missing : '\u200E= ${_money(grams * price)}';
  }

  Widget _nisabRow(String label, double value, {required bool silver}) {
    final on = _silverBasis == silver;
    final cs = Theme.of(context).colorScheme;
    final (title, weight) = _splitNote(context.tr(label));
    return Semantics(
      button: true,
      selected: on,
      child: AppRow(
        title: title,
        translateTitle: false,
        subtitle: weight,
        selected: on,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (value > 0)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.3,
                ),
                child: _Money(value),
              ),
            const SizedBox(width: Gap.md),
            // Keeps its place, so both amounts end at the same line.
            SizedBox.square(
              dimension: 24,
              child: on
                  ? AppIcon(AppIcons.checkCircle, color: cs.primary)
                  : null,
            ),
          ],
        ),
        onTap: () => setState(() => _silverBasis = silver),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final goldPrice = _v('goldPrice');
    final silverPrice = _v('silverPrice');
    final goldValue = _v('goldG') * goldPrice;
    final silverValue = _v('silverG') * silverPrice;
    final assets =
        _v('cash') + goldValue + silverValue + _v('stock') + _v('owed');
    final net = assets - _v('debts');
    final nisabPrice = _silverBasis ? silverPrice : goldPrice;
    final nisab = (_silverBasis ? _silverNisabG : _goldNisabG) * nisabPrice;
    final ready = nisabPrice > 0;
    final due = ready && net >= nisab;
    final zakat = due ? net * 0.025 : 0.0;

    final result = _ResultBar(
      message: !ready
          ? 'Enter the ${_silverBasis ? 'silver' : 'gold'} price to see the nisab.'
          : due
          ? 'Zakat due (2.5%)'
          : 'Below nisab. Zakat is not obligatory.',
      amount: due ? zakat : null,
    );

    final form = SingleChildScrollView(
      // Number keyboards on iPhones have no key that closes them.
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Enter today\'s market prices yourself so the nisab is always current. All amounts in your own currency.',
            style: text.bodyMedium,
          ),
          const SectionTitle('Today\'s prices'),
          RowGroup(
            children: [
              _amount('silverPrice', 'Silver price per gram'),
              _amount('goldPrice', 'Gold price per gram'),
            ],
          ),
          const SectionTitle('Nisab threshold'),
          RowGroup(
            children: [
              _nisabRow(
                'Silver nisab (612.36 g)',
                _silverNisabG * silverPrice,
                silver: true,
              ),
              _nisabRow(
                'Gold nisab (87.48 g)',
                _goldNisabG * goldPrice,
                silver: false,
              ),
            ],
          ),
          const SectionTitle('What you own'),
          RowGroup(
            children: [
              _amount('cash', 'Cash in hand and bank'),
              _amount(
                'goldG',
                'Gold you own',
                unit: 'grams',
                note: _metalNote(
                  _v('goldG'),
                  goldPrice,
                  'Add the gold price above to count this.',
                ),
              ),
              _amount(
                'silverG',
                'Silver you own',
                unit: 'grams',
                note: _metalNote(
                  _v('silverG'),
                  silverPrice,
                  'Add the silver price above to count this.',
                ),
              ),
              _amount('stock', 'Business stock (market value)'),
              _amount('owed', 'Money others owe you (sure to be returned)'),
            ],
          ),
          const SectionTitle('What you owe'),
          RowGroup(
            children: [_amount('debts', 'Debts you owe (due now)', last: true)],
          ),
          const SectionTitle('Summary'),
          RowGroup(
            children: [
              _SummaryRow('Total zakatable wealth', assets),
              _SummaryRow('Less: debts', -_v('debts')),
              _SummaryRow('Net wealth', net, strong: true),
              _SummaryRow('Nisab threshold', nisab),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Text(
            'Zakat is due on wealth held for a full lunar year. This is a guide only; please consult a trusted scholar for your situation.',
            style: text.bodySmall,
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const ScreenTitle('Zakat Calculator')),
      // Part of the body, not a bottom bar, so that it stays above the
      // keyboard and the result changes in view while typing.
      body: Column(
        children: [
          Expanded(child: form),
          result,
        ],
      ),
    );
  }
}

/// "1,250,000.00"
String _money(double v) => v
    .toStringAsFixed(2)
    .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+\.)'), (m) => '${m[1]},');

/// Splits "Business stock (market value)" into the name and the note, so the
/// note can stand below in smaller text. Every translation has the same form.
(String, String?) _splitNote(String s) {
  final m = RegExp(r'^(.+) \(([^()]+)\)$').firstMatch(s);
  return m == null ? (s, null) : (m[1]!, m[2]);
}

/// An amount that shrinks instead of leaving its row.
class _Money extends StatelessWidget {
  const _Money(this.value, {this.style});

  final double value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerEnd,
    child: Text(
      _money(value == 0 ? 0 : value),
      textDirection: TextDirection.ltr,
      style: TextStyle(
        color: Theme.of(context).colorScheme.onSurface,
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
      ).merge(style),
    ),
  );
}

/// The name of an amount with its field at the end of the row, or below the
/// name where the row is too narrow for both.
class _AmountRow extends StatefulWidget {
  const _AmountRow({
    required this.label,
    required this.controller,
    required this.invalid,
    required this.last,
    required this.onChanged,
    this.unit,
    this.note,
  });

  final String label;
  final TextEditingController controller;
  final String? unit;

  /// Takes the place of the note in the label.
  final String? note;
  final bool invalid;

  /// The last field closes the keyboard, the others go to the next field.
  final bool last;
  final VoidCallback onChanged;

  @override
  State<_AmountRow> createState() => _AmountRowState();
}

class _AmountRowState extends State<_AmountRow> {
  static const double _fieldWidth = 148;

  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final label = context.tr(widget.label);
    final (title, hint) = _splitNote(label);
    final note = widget.note ?? hint;

    final name = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The field announces the whole label.
        ExcludeSemantics(child: Text(title, style: text.bodyLarge)),
        if (widget.invalid)
          Text(
            'Enter a number, for example 1500.50',
            style: text.bodySmall?.copyWith(color: theme.colorScheme.error),
          )
        else if (note != null)
          ExcludeSemantics(
            excluding: widget.note == null,
            child: Text(note, style: text.bodySmall),
          ),
      ],
    );

    final field = Semantics(
      label: label,
      child: TextField(
        controller: widget.controller,
        focusNode: _focus,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: widget.last
            ? TextInputAction.done
            : TextInputAction.next,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          const _GroupDigits(),
        ],
        // Numbers read from left to right in every language, and line up at
        // the end of the row.
        textDirection: TextDirection.ltr,
        textAlign: rtl ? TextAlign.left : TextAlign.right,
        style: text.bodyLarge?.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        onChanged: (_) => widget.onChanged(),
        decoration: InputDecoration(
          hintText: '0',
          // Shows the unit before anything is typed.
          floatingLabelBehavior: FloatingLabelBehavior.always,
          suffix: widget.unit == null
              ? null
              : Padding(
                  padding: const EdgeInsetsDirectional.only(start: Gap.xs),
                  child: Text(widget.unit!),
                ),
          // Red border only: the message stands under the name, where it has
          // room.
          enabledBorder: widget.invalid
              ? theme.inputDecorationTheme.errorBorder
              : null,
          focusedBorder: widget.invalid
              ? theme.inputDecorationTheme.focusedErrorBorder
              : null,
        ),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _focus.requestFocus,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.lg,
          vertical: Gap.md,
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final width = MediaQuery.textScalerOf(context).scale(_fieldWidth);
            if (box.maxWidth - width < width * 0.75) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  name,
                  const SizedBox(height: Gap.sm),
                  field,
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: name),
                const SizedBox(width: Gap.md),
                SizedBox(width: width, child: field),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Writes 1250000 as 1,250,000 while it is typed.
class _GroupDigits extends TextInputFormatter {
  const _GroupDigits();

  /// Digits and point, without the commas.
  static const _maxLength = 15;

  static final _number = RegExp(r'^(\d*)(\.\d*)?$');
  static final _thousands = RegExp(r'(\d)(?=(\d{3})+$)');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final plain = newValue.text.replaceAll(',', '');
    if (plain.length > _maxLength) return oldValue;
    final m = _number.firstMatch(plain);
    // Not a number: left as typed, and the row says so.
    if (m == null) return newValue;
    final text =
        m[1]!.replaceAllMapped(_thousands, (d) => '${d[1]},') + (m[2] ?? '');

    // The cursor stays behind the same digit.
    final end = newValue.selection.end;
    final before = end < 0
        ? plain.length
        : newValue.text.substring(0, end).replaceAll(',', '').length;
    var offset = 0;
    for (var seen = 0; seen < before; offset++) {
      if (text[offset] != ',') seen++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.strong = false});

  final String label;
  final double value;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: Gap.md),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: strong ? FontWeight.w600 : null,
            ),
          ),
        ),
        const SizedBox(width: Gap.sm),
        Expanded(child: _Money(value, style: const TextStyle(fontSize: 16))),
      ],
    ),
  );
}

/// The answer, always in view below the form.
class _ResultBar extends StatelessWidget {
  const _ResultBar({required this.message, required this.amount});

  final String message;

  /// Null when no zakat is due.
  final double? amount;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);
    final due = amount != null;
    return Material(
      color: due ? colors.brandCard : cs.surface,
      shape: due ? null : Border(top: BorderSide(color: colors.hairline)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Gap.page,
            vertical: Gap.md,
          ),
          child: SizedBox(
            width: double.infinity,
            // The amount moves below the words when there is no room.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: Gap.md,
              children: [
                Text(
                  message,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: due ? colors.onBrandCardMuted : null,
                  ),
                ),
                if (amount case final value?)
                  _Money(
                    value,
                    style: const TextStyle(
                      fontSize: 28,
                      height: 1.3,
                      // The brand card is dark in both themes.
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
