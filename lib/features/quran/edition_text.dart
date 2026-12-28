import 'package:flutter/material.dart' hide Text;
import 'package:flutter/widgets.dart' as w show Text;

import '../../core/l10n.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/quran_editions.dart';

/// Text of a translation or tafseer, unchanged, in the font and direction of its
/// language.
class EditionText extends StatelessWidget {
  const EditionText(
    this.text, {
    super.key,
    required this.code,
    this.size = 17,
    this.color,
    this.maxLines,
  });

  final String text;

  /// Language code, such as "ps".
  final String code;
  final double size;
  final Color? color;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? Theme.of(context).colorScheme.onSurface;
    final overflow = maxLines == null ? null : TextOverflow.ellipsis;
    return switch (code) {
      'ur' => UrduText(
        text,
        size: size,
        color: color,
        maxLines: maxLines,
      ),
      _ when !isRtlCode(code) => w.Text(
        text,
        textDirection: TextDirection.ltr,
        maxLines: maxLines,
        overflow: overflow,
        locale: Locale(code),
        style: TextStyle(fontSize: size, height: 1.5, color: color),
      ),
      // Amiri has every Pashto and Persian letter; Nastaliq is not used there.
      _ => w.Text(
        text,
        textDirection: TextDirection.rtl,
        maxLines: maxLines,
        overflow: overflow,
        locale: Locale(code),
        style: TextStyle(
          fontFamily: AppTheme.displayFont,
          fontSize: size + 2,
          height: 1.9,
          letterSpacing: 0,
          color: color,
        ),
      ),
    };
  }
}

/// Source line that the QuranEnc.com terms ask for.
class EditionSource extends StatelessWidget {
  const EditionSource(this.edition, {super.key, required this.version});

  final QuranEdition edition;
  final String version;

  @override
  Widget build(BuildContext context) => Text(
    '${context.tr(edition.author)}. ${context.tr('Source')}: QuranEnc.com, ${context.tr('version')} $version',
    style: Theme.of(context).textTheme.bodySmall,
  );
}
