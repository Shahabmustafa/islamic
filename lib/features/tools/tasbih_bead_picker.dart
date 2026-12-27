import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart' hide Text;

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/l10n.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import 'tasbih_bead_renderer.dart';
import 'tasbih_bead_styles.dart';

/// Lets the user choose a bead design. Returns null when nothing was picked.
Future<BeadStyle?> showBeadPicker(BuildContext context, BeadStyle current) {
  return showModalBottomSheet<BeadStyle>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.92,
      builder: (_, controller) => Column(
        children: [
          const SheetHeader('Choose beads'),
          Expanded(
            child: LayoutBuilder(
              builder: (_, box) =>
                  _grid(ctx, controller, box.maxWidth, current),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _grid(
  BuildContext context,
  ScrollController controller,
  double width,
  BeadStyle current,
) {
  // Fewer columns when large text needs wider cells.
  final cell = 92 * MediaQuery.textScalerOf(context).scale(14) / 14;
  final columns = ((width - 2 * Gap.page) / cell).floor().clamp(2, 8);
  final rows = <Widget Function()>[];
  for (final material in BeadMaterial.values) {
    final styles = [
      for (final s in beadStyles)
        if (s.material == material) s,
    ];
    rows.add(() => SectionTitle(material.label));
    for (var i = 0; i < styles.length; i += columns) {
      rows.add(
        () => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var c = i; c < i + columns; c++)
              Expanded(
                child: c < styles.length
                    ? _BeadChoice(
                        style: styles[c],
                        selected: styles[c].id == current.id,
                      )
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      );
    }
  }
  return ListView.builder(
    controller: controller,
    padding: EdgeInsets.fromLTRB(
      Gap.page,
      0,
      Gap.page,
      Gap.lg + MediaQuery.viewPaddingOf(context).bottom,
    ),
    itemCount: rows.length,
    itemBuilder: (_, i) => rows[i](),
  );
}

class _BeadChoice extends StatelessWidget {
  const _BeadChoice({required this.style, required this.selected});

  final BeadStyle style;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(Corner.control),
        onTap: () => Navigator.pop(context, style),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: Gap.sm,
            horizontal: Gap.xs,
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(Gap.xs),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    width: 2,
                    color: selected
                        ? cs.primary
                        : cs.primary.withValues(alpha: 0),
                  ),
                ),
                child: BeadThumb(style, size: kTouchTarget),
              ),
              const SizedBox(height: Gap.xs),
              Text(
                style.name,
                textAlign: TextAlign.center,
                style: text.bodySmall?.copyWith(
                  color: selected ? cs.primary : null,
                  fontWeight: selected ? FontWeight.w600 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows the current design under the string and opens the picker.
class BeadStyleButton extends StatelessWidget {
  const BeadStyleButton({
    super.key,
    required this.style,
    required this.onPressed,
  });

  final BeadStyle style;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.page),
      child: TextButton(
        onPressed: onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            BeadThumb(style, size: 24),
            const SizedBox(width: Gap.sm),
            Flexible(
              child: Text(
                style.name,
                semanticsLabel:
                    '${context.tr('Change beads')}, ${context.tr(style.name)}',
              ),
            ),
            const SizedBox(width: Gap.xs),
            const AppIcon(AppIcons.arrowDropDownRounded, size: 20),
          ],
        ),
      ),
    );
  }
}

/// One small bead.
class BeadThumb extends StatefulWidget {
  const BeadThumb(this.style, {super.key, required this.size});

  final BeadStyle style;
  final double size;

  @override
  State<BeadThumb> createState() => _BeadThumbState();
}

class _BeadThumbState extends State<BeadThumb> {
  ui.Image? _image;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(BeadThumb old) {
    super.didUpdateWidget(old);
    if (old.style.id != widget.style.id) _load();
  }

  void _load() {
    final style = widget.style;
    _image = BeadImages.ready(style, thumb: true)?.first;
    if (_image != null) return;
    unawaited(
      BeadImages.load(style, thumb: true).then((images) {
        if (!mounted || widget.style.id != style.id) return;
        setState(() => _image = images.first);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: _image == null
          ? DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF000000 | widget.style.base),
              ),
            )
          : RawImage(image: _image, filterQuality: FilterQuality.medium),
    );
  }
}
