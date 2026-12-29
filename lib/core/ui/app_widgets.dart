import 'package:flutter/material.dart' hide Text;
import 'package:flutter/widgets.dart' as w show Text;
import 'package:flutter_svg/flutter_svg.dart';

import '../app_icon.dart';
import '../app_icons.dart';
import '../l10n.dart';
import 'app_buttons.dart';
import 'app_theme.dart';
import 'quran_text.dart';

export 'app_buttons.dart';

/// The only widget that should draw Arabic text.
class ArabicText extends StatelessWidget {
  const ArabicText(
    this.text, {
    super.key,
    this.size = 27,
    this.color,
    this.textAlign = TextAlign.start,
    this.isQuran = false,
    this.height = quranLineHeight,
  });

  /// Leaves room for marks above and below the letters.
  static const double quranLineHeight = 2.3;

  final String text;
  final double size;
  final Color? color;
  final TextAlign textAlign;

  /// True for ayahs from alquran.cloud. Fixes open tanween and waqf signs.
  final bool isQuran;
  final double height;

  static TextStyle style(
    BuildContext context, {
    required double size,
    Color? color,
    double height = quranLineHeight,
  }) => TextStyle(
    fontFamily: AppTheme.displayFont,
    fontSize: size,
    height: height,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0, // letter spacing breaks Arabic joining
    fontWeight: FontWeight.w400,
    color: color ?? Theme.of(context).colorScheme.onSurface,
  );

  @override
  Widget build(BuildContext context) {
    // The framework Text on purpose: Arabic must never go through tr().
    return w.Text(
      isQuran ? QuranText.forDisplay(text) : text,
      textDirection: TextDirection.rtl,
      textAlign: textAlign,
      locale: const Locale('ar'),
      style: style(context, size: size, color: color, height: height),
    );
  }
}

/// Arabic at the end of a row. Shrinks instead of pushing the row off screen.
class RowArabic extends StatelessWidget {
  const RowArabic(this.text, {super.key, this.size = 22});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.38,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: ArabicText(
          text,
          size: size,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

/// Urdu translation in Nastaliq.
class UrduText extends StatelessWidget {
  const UrduText(
    this.text, {
    super.key,
    this.size = 16,
    this.color,
    this.maxLines,
  });

  final String text;
  final double size;
  final Color? color;
  final int? maxLines;

  /// So tall in the Nastaliq font that it runs into the lines around it.
  static const _salawat = 'ﷺ';

  @override
  Widget build(BuildContext context) {
    return w.Text.rich(
      TextSpan(
        children: [
          for (final (i, part) in text.split(_salawat).indexed) ...[
            if (i > 0)
              const TextSpan(
                text: _salawat,
                style: TextStyle(fontFamily: AppTheme.displayFont),
              ),
            TextSpan(text: part),
          ],
        ],
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.start,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      locale: const Locale('ur'),
      style: TextStyle(
        fontFamily: AppTheme.urduFont,
        fontSize: size,
        height: 2.3,
        letterSpacing: 0,
        color: color ?? Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}

/// Room that a scrolling screen leaves below its content. On the tab screens
/// this covers the floating tab bar and player, which lie over the content.
double bottomInset(BuildContext context) =>
    MediaQuery.paddingOf(context).bottom;

/// Title of every bottom sheet.
class SheetHeader extends StatelessWidget {
  const SheetHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.md),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
      ),
    );
  }
}

/// Title row for Home, Prayer, Qibla and Masjid. Cannot overflow.
class TabHeader extends StatelessWidget {
  const TabHeader({
    super.key,
    required this.title,
    this.locationName,
    this.onLocationTap,
    this.action,
  });

  final String title;

  /// Takes the place of the location button.
  final Widget? action;
  final String? locationName;
  final VoidCallback? onLocationTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        Gap.page,
        Gap.sm,
        Gap.page,
        Gap.sm,
      ),
      child: Row(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              // The rest is enough for a city name at a large font size.
              maxWidth: MediaQuery.sizeOf(context).width * 0.42,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(title, style: theme.textTheme.headlineMedium),
            ),
          ),
          const SizedBox(width: Gap.md),
          Expanded(
            child: action != null
                ? Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: action,
                  )
                : locationName == null
                ? const SizedBox(height: 48)
                : Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: SmallButton(
                      icon: AppIcons.place,
                      label: locationName!,
                      maxLines: 1,
                      onPressed: onLocationTap,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Title in the app bar of a pushed screen. Shrinks instead of being cut.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    // Amiri sits high in its line; this levels it with the back arrow.
    padding: const EdgeInsetsDirectional.only(top: Gap.xs, end: Gap.md),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(text),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.first = false});

  final String text;

  /// True at the top of a screen, where the app bar already leaves room.
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: first ? Gap.sm : Gap.xl, bottom: Gap.sm),
      child: Semantics(
        header: true,
        child: Text(text, style: Theme.of(context).textTheme.titleSmall),
      ),
    );
  }
}

/// One outlined container for a group of rows, with hairlines between them.
class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Corner.group),
        side: BorderSide(color: AppColors.of(context).hairline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(indent: Gap.lg, endIndent: Gap.lg),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// A number and what it counts, for a [FigureRow].
typedef Figure = ({String title, String value});

/// Numbers side by side, as one row of a [RowGroup].
class FigureRow extends StatelessWidget {
  const FigureRow(this.figures, {super.key});

  final List<Figure> figures;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (:title, :value)) in figures.indexed) ...[
            if (i > 0)
              const VerticalDivider(
                width: 1,
                indent: Gap.md,
                endIndent: Gap.md,
              ),
            Expanded(
              child: MergeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Gap.lg,
                    vertical: Gap.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        value,
                        style: text.titleSmall?.copyWith(
                          fontSize: 22,
                          height: 1.4,
                        ),
                      ),
                      Text(title, style: text.bodyMedium),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Rows straight on the page, split by hairlines. No container around them.
class RowList extends StatelessWidget {
  const RowList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const Divider(),
          children[i],
        ],
      ],
    );
  }
}

/// A tool in a [ToolGrid].
@immutable
class ToolItem {
  const ToolItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  /// One of [AppIcons].
  final String icon;
  final String label;
  final VoidCallback onTap;
}

/// The tools of the app side by side in one group. Uses fewer columns when a
/// large font or a long word needs the room, so no word is ever broken.
class ToolGrid extends StatelessWidget {
  const ToolGrid({super.key, required this.items});

  final List<ToolItem> items;

  static const int _maxColumns = 4;
  static const double _inset = 2;

  /// The labels may shrink this much, to the size of the tab bar labels, when
  /// that keeps one more column.
  static const double _minScale = 12 / 13;

  /// Width of the longest single word of all labels.
  double _widestWord(BuildContext context, TextStyle? style) {
    var widest = 0.0;
    for (final item in items) {
      for (final word in context.tr(item.label).split(' ')) {
        final painter = TextPainter(
          text: TextSpan(text: word, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        if (painter.width > widest) widest = painter.width;
        painter.dispose();
      }
    }
    return widest;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurface,
    );
    return RowGroup(
      children: [
        Padding(
          padding: const EdgeInsets.all(Gap.xs),
          child: LayoutBuilder(
            builder: (context, box) {
              final word = _widestWord(context, style);
              // One pixel more keeps rounding from breaking the longest word.
              const around = 2 * _inset + 1;
              final columns = (box.maxWidth / (word * _minScale + around))
                  .floor()
                  .clamp(1, _maxColumns);
              final scale = ((box.maxWidth / columns - around) / word).clamp(
                _minScale,
                1.0,
              );
              final label = style?.apply(fontSizeFactor: scale);
              return Column(
                children: [
                  for (var i = 0; i < items.length; i += columns)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var j = i; j < i + columns; j++)
                          Expanded(
                            child: j < items.length
                                ? _cell(context, items[j], label)
                                : const SizedBox.shrink(),
                          ),
                      ],
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _cell(BuildContext context, ToolItem item, TextStyle? style) =>
      Semantics(
        button: true,
        child: InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(Corner.control),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: _inset,
              vertical: Gap.md,
            ),
            child: Column(
              children: [
                AppIcon(
                  item.icon,
                  size: 28,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: Gap.sm),
                Text(item.label, textAlign: TextAlign.center, style: style),
              ],
            ),
          ),
        ),
      );
}

/// Points toward the end of the line in both text directions.
class Chev extends StatelessWidget {
  const Chev({super.key});

  @override
  Widget build(BuildContext context) =>
      AppIcon(chevEnd(context), size: 20, color: AppColors.of(context).muted);
}

String chevStart(BuildContext c) => Directionality.of(c) == TextDirection.rtl
    ? AppIcons.chevronRight
    : AppIcons.chevronLeft;

String chevEnd(BuildContext c) => Directionality.of(c) == TextDirection.rtl
    ? AppIcons.chevronLeft
    : AppIcons.chevronRight;

/// Settings, tools and reciter rows.
class AppRow extends StatelessWidget {
  const AppRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.horizontalPadding = Gap.lg,
    this.translateTitle = true,
  });

  final String title;

  /// False for words the user wrote, which must be shown as they are.
  final bool translateTitle;
  final String? subtitle;

  /// One of [AppIcons].
  final String? icon;

  /// Replaces [icon] when the row starts with something else.
  final Widget? leading;
  final bool selected;

  /// Defaults to a chevron when [onTap] is set.
  final Widget? trailing;
  final VoidCallback? onTap;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = AppColors.of(context).muted;
    final end = trailing ?? (onTap == null ? null : const Chev());
    return InkWell(
      onTap: onTap,
      child: Container(
        color: selected ? AppColors.of(context).selectedRow : null,
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: Gap.sm,
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: Gap.md),
              ] else if (icon != null) ...[
                AppIcon(icon!, size: 22, color: muted),
                const SizedBox(width: Gap.md),
              ],
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    translateTitle
                        ? Text(title, style: text.bodyLarge)
                        : w.Text(title, style: text.bodyLarge),
                    if (subtitle != null)
                      Text(subtitle!, style: text.bodyMedium),
                  ],
                ),
              ),
              if (end != null) ...[const SizedBox(width: Gap.md), end],
            ],
          ),
        ),
      ),
    );
  }
}

/// A country flag from assets/flags. The country name next to it is what
/// screen readers announce, and the artwork is never mirrored for Urdu.
class CountryFlag extends StatelessWidget {
  const CountryFlag(this.asset, {super.key});

  final String asset;

  // 4:3, the ratio of the flag files.
  static const double width = 32;
  static const double height = 24;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      // Keeps white flag areas visible on the page background.
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: AppColors.of(context).controlBorder),
      ),
      child: SvgPicture.asset(
        asset,
        width: width,
        height: height,
        excludeFromSemantics: true,
      ),
    );
  }
}

/// Equal-width choices. One of them, such as the theme, is a [SegmentTrack];
/// with [multiple], such as the prayers, each choice is a button of its own.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.labels,
    required this.selected,
    required this.onTap,
    this.multiple = false,
  });

  final List<String> labels;
  final Set<int> selected;
  final ValueChanged<int> onTap;
  final bool multiple;

  static const double _space = 6;
  static const double _inset = Gap.xs;

  /// One size for all labels: the largest one at which the longest still fits.
  double _fontSize(BuildContext context, double cellWidth) {
    const size = 14.0;
    var widest = 0.0;
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(text: context.tr(label), style: _style(context, size)),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      if (painter.width > widest) widest = painter.width;
      painter.dispose();
    }
    // One pixel less keeps rounding from cutting the longest label.
    final room = cellWidth - 2 * _inset - 1;
    return widest <= room || room <= 0 ? size : size * room / widest;
  }

  TextStyle _style(BuildContext context, double size) => DefaultTextStyle.of(
    context,
  ).style.copyWith(fontSize: size, fontWeight: FontWeight.w500);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (!multiple) return _track(context, box.maxWidth / labels.length);
      final gaps = _space * (labels.length - 1);
      final cell = (box.maxWidth - gaps) / labels.length;
      return _row(context, _fontSize(context, cell));
    },
  );

  Widget _track(BuildContext context, double cell) => SizedBox(
    height: kTouchTarget,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(
          child: SegmentTrack(
            labels: labels,
            index: selected.firstOrNull ?? -1,
            style: _style(context, _fontSize(context, cell - 2 * _inset)),
          ),
        ),
        Material(
          type: MaterialType.transparency,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, label) in labels.indexed)
                Expanded(
                  child: Semantics(
                    container: true,
                    button: true,
                    inMutuallyExclusiveGroup: true,
                    selected: selected.contains(i),
                    label: context.tr(label),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(Corner.control),
                      onTap: () => onTap(i),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _row(BuildContext context, double fontSize) {
    final scheme = Theme.of(context).colorScheme;
    final border = AppColors.of(context).controlBorder;
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: _space),
          Expanded(
            child: Semantics(
              button: true,
              selected: selected.contains(i),
              child: Material(
                color: selected.contains(i) ? scheme.primary : scheme.surface,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Corner.control),
                  side: BorderSide(
                    color: selected.contains(i) ? scheme.primary : border,
                  ),
                ),
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Container(
                    height: kTouchTarget,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: _inset),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        labels[i],
                        maxLines: 1,
                        style: _style(context, fontSize).copyWith(
                          color: selected.contains(i)
                              ? scheme.onPrimary
                              : scheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// One entry of the prayer list. Set [isPrayer] to false for sunrise.
@immutable
class PrayerRowData {
  const PrayerRowData({
    required this.name,
    required this.time,
    this.arabicName,
    this.isPrayer = true,
    this.isPast = false,
    this.isCurrent = false,
    this.isNext = false,
    this.ends,
    this.jamaat,
    this.jamaatFits = true,
  });

  final String name;
  final String time;

  /// "Ends 5:10 PM".
  final String? ends;

  /// "Jamaat 1:30 PM".
  final String? jamaat;

  /// False marks a jamaat time that is outside the time of the prayer.
  final bool jamaatFits;
  final String? arabicName;
  final bool isPrayer;
  final bool isPast;

  /// Its time is running now. Never true for sunrise.
  final bool isCurrent;
  final bool isNext;
}

class PrayerTimesList extends StatelessWidget {
  const PrayerTimesList({super.key, required this.entries});

  final List<PrayerRowData> entries;

  @override
  Widget build(BuildContext context) {
    // After Isha the next prayer is on the next day, so the current one stands
    // out instead.
    final hasNext = entries.any((e) => e.isNext);
    return RowGroup(
      children: [
        for (final e in entries)
          _PrayerRow(entry: e, highlighted: hasNext ? e.isNext : e.isCurrent),
      ],
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({required this.entry, required this.highlighted});

  final PrayerRowData entry;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final color = highlighted
        ? theme.colorScheme.primary
        : entry.isPast || !entry.isPrayer
        ? colors.muted
        : theme.colorScheme.onSurface;
    final style = TextStyle(
      fontSize: entry.isPrayer ? 17 : 14,
      height: 1.4,
      fontWeight: highlighted
          ? FontWeight.w600
          : entry.isPrayer
          ? FontWeight.w500
          : FontWeight.w400,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final small = theme.textTheme.bodySmall;
    return ColoredBox(
      color: highlighted ? colors.selectedRow : Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: entry.isPrayer ? 62 : 40),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Gap.lg,
            vertical: Gap.xs,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The time moves below the name when large fonts leave no room.
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: Gap.sm,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: context.tr(entry.name),
                        style: style,
                        children: [
                          if (entry.arabicName != null)
                            TextSpan(
                              text: '   ${entry.arabicName}',
                              style: TextStyle(
                                fontFamily: AppTheme.displayFont,
                                fontSize: 18,
                                height: 1.3,
                                fontWeight: FontWeight.w400,
                                color: colors.muted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Text(entry.time, style: style),
                  ],
                ),
              ),
              Wrap(
                spacing: Gap.md,
                children: [
                  if (entry.isNext || entry.isCurrent)
                    Text(
                      entry.isNext ? 'Next' : 'Now',
                      style: small?.copyWith(color: theme.colorScheme.primary),
                    ),
                  if (entry.ends case final ends?) Text(ends, style: small),
                  if (entry.jamaat case final jamaat?)
                    Text(
                      jamaat,
                      style: small?.copyWith(
                        color: entry.jamaatFits
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.error,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "+5", "0" or "-5".
String signed(int n) => n > 0 ? '+$n' : '$n';

/// Asks for honest ticks, wherever prayers are marked. The app's own words, not
/// a verse or a hadith.
class HonestyNote extends StatelessWidget {
  const HonestyNote({super.key});

  @override
  Widget build(BuildContext context) => Text(
    'Mark only the prayers you have prayed. Allah sees everything.',
    style: Theme.of(context).textTheme.bodySmall,
  );
}

/// Prayed / not prayed mark with an outline that is visible (3:1) on cream.
class PrayerCheck extends StatelessWidget {
  const PrayerCheck({super.key, required this.value});

  final bool value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: value ? scheme.primary : Colors.transparent,
        border: Border.all(
          width: 2,
          color: value ? scheme.primary : AppColors.of(context).controlBorder,
        ),
      ),
      child: value
          ? Icon(Icons.check, size: 16, color: scheme.onPrimary)
          : null,
    );
  }
}

/// Eight-point star around a surah, juz or ayah number, as in a mushaf.
class NumberMark extends StatelessWidget {
  const NumberMark(this.n, {super.key, this.size = 36});

  final int n;
  final double size;

  @override
  Widget build(BuildContext context) {
    final gold = AppColors.of(context).gold;
    final square = Container(
      width: size * 0.68,
      height: size * 0.68,
      decoration: BoxDecoration(border: Border.all(color: gold, width: 1.2)),
    );
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(angle: 0.785, child: square),
          square,
          w.Text(
            '$n',
            textScaler: TextScaler.noScaling, // must stay inside the star
            style: TextStyle(
              fontSize: size * (n > 99 ? 0.3 : 0.36),
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

/// Text tabs with an underline on the active one.
class TextTabs extends StatelessWidget {
  const TextTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.hairline)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Gap.page),
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: Gap.xl),
                child: Semantics(
                  selected: i == index,
                  button: true,
                  child: InkWell(
                    onTap: () => onChanged(i),
                    child: Container(
                      height: kTouchTarget,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: i == index
                                ? scheme.primary
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Text(
                        labels[i],
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: i == index
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: i == index ? scheme.onSurface : colors.muted,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Previous and next at the bottom of a screen, with the place between them.
class StepBar extends StatelessWidget {
  const StepBar({
    super.key,
    required this.label,
    required this.previousLabel,
    required this.nextLabel,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
  final String previousLabel;
  final String nextLabel;

  /// null disables the button.
  final VoidCallback? onPrevious, onNext;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.of(context).hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Gap.lg,
            vertical: Gap.xs,
          ),
          child: Row(
            children: [
              AppIconButton(
                tooltip: previousLabel,
                icon: chevStart(context),
                onPressed: onPrevious,
              ),
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              AppIconButton(
                tooltip: nextLabel,
                icon: chevEnd(context),
                onPressed: onNext,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Search box with a clear button as soon as there is text.
class SearchField extends StatefulWidget {
  const SearchField({super.key, required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  State<SearchField> createState() => SearchFieldState();
}

class SearchFieldState extends State<SearchField> {
  final _text = TextEditingController();

  void clear() {
    _text.clear();
    setState(() {});
    widget.onChanged('');
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.of(context).muted;
    return TextField(
      controller: _text,
      textInputAction: TextInputAction.search,
      onChanged: (v) {
        setState(() {});
        widget.onChanged(v);
      },
      decoration: InputDecoration(
        isDense: true,
        hintText: context.tr(widget.hint),
        prefixIcon: Padding(
          padding: const EdgeInsets.all(Gap.md),
          child: AppIcon(AppIcons.search, size: 20, color: muted),
        ),
        suffixIcon: _text.text.isEmpty
            ? null
            : IconButton(
                tooltip: context.tr('Clear search'),
                onPressed: clear,
                icon: AppIcon(AppIcons.close, size: 20, color: muted),
              ),
      ),
    );
  }
}

/// Label, current number and slider. Used in Settings and in the reader sheet.
class FontSizeSlider extends StatelessWidget {
  const FontSizeSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: text.bodyLarge)),
            w.Text('${value.round()}', style: text.bodyMedium),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: 13,
          semanticFormatterCallback: (v) => '${v.round()}',
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class SurahRow extends StatelessWidget {
  const SurahRow({
    super.key,
    required this.numberBadge,
    required this.name,
    required this.meaning,
    required this.ayahCount,
    required this.arabicName,
    required this.onTap,
  });

  /// Pass your existing eight-point star widget.
  final Widget numberBadge;
  final String name;
  final String meaning;
  final int ayahCount;
  final String arabicName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showMeaning = meaning.isNotEmpty && meaning != name;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.page, vertical: 6),
        child: Row(
          children: [
            numberBadge,
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  // The count comes first, so it is never the part cut off.
                  Text(
                    showMeaning
                        ? '$ayahCount ayahs, ${context.tr(meaning)}'
                        : '$ayahCount ayahs',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(width: Gap.md),
            // Arabic, Persian and Pashto already have the name in these letters.
            if (context.tr(name) == name) RowArabic(arabicName),
          ],
        ),
      ),
    );
  }
}

/// One of the 99 names. Height follows the content, so nothing overflows.
class NameRow extends StatelessWidget {
  const NameRow({
    super.key,
    required this.number,
    required this.transliteration,
    required this.meaning,
    required this.arabic,
  });

  final int number;
  final String transliteration;
  final String meaning;
  final String arabic;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.page, vertical: 4),
      child: Row(
        children: [
          NumberMark(number),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transliteration,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(meaning, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(width: Gap.md),
          RowArabic(arabic, size: 25),
        ],
      ),
    );
  }
}

/// Works as bottomNavigationBar on the Surah screen and above the tab bar.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({
    super.key,
    required this.title,
    required this.reciter,
    required this.isPlaying,
    required this.isLoading,
    required this.onPrevious,
    required this.onPlayPause,
    required this.onNext,
    required this.onClose,
    this.onTap,
    this.error,
    this.addBottomInset = false,
    this.floating = false,
  });

  final String title;
  final String reciter;
  final bool isPlaying;
  final bool isLoading;
  final VoidCallback? onPrevious;
  final VoidCallback onPlayPause;
  final VoidCallback? onNext;
  final VoidCallback onClose;

  /// Opens the full player.
  final VoidCallback? onTap;

  /// Shown in place of the reciter when the recitation could not load.
  final String? error;

  /// True on the Surah screen, where no tab bar sits below the player.
  final bool addBottomInset;

  /// True above the floating tab bar: rounded, and inside the page margins.
  final bool floating;

  /// Narrowest title, before the system font scale, that is still readable.
  static const double _minTitle = 110;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    // On a small phone or with a large font "previous" gives its place to the
    // title. The full player always has it.
    const buttons = kTouchTarget * 4;
    final start = floating ? Gap.md : Gap.page;
    final titleRoom =
        MediaQuery.sizeOf(context).width -
        (floating ? Gap.page * 2 : 0) -
        start -
        Gap.xs -
        buttons;
    final showPrevious =
        titleRoom >= MediaQuery.textScalerOf(context).scale(_minTitle);
    return Material(
      color: colors.brandCard,
      elevation: floating ? kFloatingElevation : 0,
      shadowColor: Colors.black54,
      borderRadius: floating ? BorderRadius.circular(Corner.sheet) : null,
      clipBehavior: floating ? Clip.antiAlias : Clip.none,
      child: InkWell(
        onTap: onTap,
        child: SafeArea(
          top: false,
          bottom: addBottomInset,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(start, 10, Gap.xs, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    // Without this the player fills the whole screen when it is
                    // used directly as Scaffold.bottomNavigationBar.
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        error ?? reciter,
                        maxLines: error == null ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: colors.onBrandCardMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  // Transport buttons keep their order in every language.
                  textDirection: TextDirection.ltr,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showPrevious)
                      _PlayerButton(
                        icon: AppIcons.skipPreviousRounded,
                        label: 'Previous ayah',
                        onPressed: onPrevious,
                      ),
                    if (isLoading)
                      const SizedBox.square(
                        dimension: 48,
                        child: Center(
                          child: SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                              semanticsLabel: 'Loading recitation',
                            ),
                          ),
                        ),
                      )
                    else
                      _PlayerButton(
                        icon: isPlaying
                            ? AppIcons.pauseCircleFilled
                            : AppIcons.playCircleFill,
                        label: isPlaying ? 'Pause' : 'Play',
                        size: 30,
                        onPressed: onPlayPause,
                      ),
                    _PlayerButton(
                      icon: AppIcons.skipNextRounded,
                      label: 'Next ayah',
                      onPressed: onNext,
                    ),
                  ],
                ),
                _PlayerButton(
                  icon: AppIcons.close,
                  label: 'Stop recitation',
                  onPressed: onClose,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayerButton extends StatelessWidget {
  const _PlayerButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.size = 24,
  });

  final String icon;
  final String label;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: context.tr(label),
      iconSize: size,
      color: Colors.white,
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      icon: AppIcon(
        icon,
        size: size,
        color: onPressed == null ? Colors.white38 : Colors.white,
      ),
    );
  }
}

/// Empty, error and permission states all use this one layout.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.picture,
    this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String icon;
  final String title;
  final String message;

  /// Drawn over the full width in place of [icon].
  final Widget? picture;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(
          Gap.page,
        ).copyWith(bottom: Gap.page + bottomInset(context)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            picture ??
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppIcon(
                    icon,
                    size: 32,
                    color: AppColors.of(context).muted,
                  ),
                ),
            SizedBox(height: picture == null ? Gap.lg : Gap.xl),
            Text(
              title,
              style: text.bodyLarge?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: Gap.xs),
            Text(message, style: text.bodyMedium?.copyWith(fontSize: 16)),
            if (primaryLabel != null) ...[
              const SizedBox(height: Gap.page),
              FilledButton(onPressed: onPrimary, child: Text(primaryLabel!)),
            ],
            if (secondaryLabel != null) ...[
              SizedBox(height: primaryLabel == null ? Gap.page : Gap.sm),
              OutlinedButton(
                onPressed: onSecondary,
                child: Text(secondaryLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
