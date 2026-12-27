import 'package:flutter/material.dart' hide Text;
import 'l10n.dart';

import 'app_icon.dart';
import 'app_icons.dart';
import 'theme.dart';

/// Large serif page heading with an optional right-hand widget.
class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.arabic, this.trailing});
  final String title;
  final String? arabic;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: kSerif,
              fontSize: 34,
              fontWeight: FontWeight.w700,
              height: 1.1,
              color: p.ink,
            ),
          ),
          if (arabic != null) ...[
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                arabic!,
                style: TextStyle(
                  fontFamily: kArabicFont,
                  fontSize: 22,
                  color: p.gold,
                ),
              ),
            ),
          ],
          const Spacer(),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Small letter-spaced label that introduces a section.
class SectionLabel extends StatelessWidget {
  const SectionLabel(
    this.text, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(24, 28, 24, 8),
  });
  final String text;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Text(
      trUpper(text),
      style: TextStyle(
        fontSize: 11.5,
        letterSpacing: 1.6,
        fontWeight: FontWeight.w700,
        color: context.pal.muted,
      ),
    ),
  );
}

/// A line, a small diamond, a line — used in place of boxes to separate big areas.
class Ornament extends StatelessWidget {
  const Ornament({
    super.key,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
  });
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final g = context.pal.gold;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Container(height: 1, color: g.withValues(alpha: 0.5)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Transform.rotate(
              angle: 0.785,
              child: Container(width: 6, height: 6, color: g),
            ),
          ),
          Expanded(
            child: Container(height: 1, color: g.withValues(alpha: 0.5)),
          ),
        ],
      ),
    );
  }
}

/// Plain list row with a hairline under it (no card, no tile background).
class Row1 extends StatelessWidget {
  const Row1({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.last = false,
  });
  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          border: last ? null : Border(bottom: BorderSide(color: p.line)),
        ),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 16)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title,
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    subtitle!,
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          ],
        ),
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
    this.padding = const EdgeInsets.symmetric(horizontal: 24),
  });
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.line)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 26),
              child: InkWell(
                onTap: () => onChanged(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: i == index ? p.accent : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                  ),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: i == index
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: i == index ? p.ink : p.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Small outlined ayah/surah number.
class NumberMark extends StatelessWidget {
  const NumberMark(this.n, {super.key, this.size = 36});
  final int n;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: 0.785,
            child: Container(
              width: size * 0.68,
              height: size * 0.68,
              decoration: BoxDecoration(
                border: Border.all(color: p.gold, width: 1.2),
              ),
            ),
          ),
          Container(
            width: size * 0.68,
            height: size * 0.68,
            decoration: BoxDecoration(
              border: Border.all(color: p.gold, width: 1.2),
            ),
          ),
          Text(
            '$n',
            style: TextStyle(
              fontSize: size * (n > 99 ? 0.28 : 0.34),
              fontWeight: FontWeight.w700,
              color: p.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Icon pointing toward the start of the line (back) / end (forward), following the text direction.
String chevStart(BuildContext c) => Directionality.of(c) == TextDirection.rtl ? AppIcons.chevronRight : AppIcons.chevronLeft;
String chevEnd(BuildContext c) => Directionality.of(c) == TextDirection.rtl ? AppIcons.chevronLeft : AppIcons.chevronRight;

class Chev extends StatelessWidget {
  const Chev({super.key});
  @override
  Widget build(BuildContext context) => AppIcon(
    Directionality.of(context) == TextDirection.rtl ? AppIcons.chevronLeft : AppIcons.chevronRight,
    size: 20,
    color: context.pal.muted,
  );
}

/// Rounded, softly-bordered container used for cards across the app.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.symmetric(horizontal: 20),
    this.highlight = false,
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final r = BorderRadius.circular(20);
    return Padding(
      padding: margin,
      child: Material(
        color: highlight
            ? p.accent.withValues(alpha: p.dark ? 0.14 : 0.07)
            : p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: BorderSide(
            color: highlight ? p.accent.withValues(alpha: 0.5) : p.line,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Fades and slides its child up on first build; [index] staggers siblings.
class FadeIn extends StatelessWidget {
  const FadeIn({super.key, required this.child, this.index = 0});
  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + index * 70),
      curve: Curves.easeOutCubic,
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, (1 - v) * 18), child: c),
      ),
      child: child,
    );
  }
}
