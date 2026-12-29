import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n.dart';
import '../../core/quran_repo.dart';
import '../../core/ui/app_widgets.dart';
import '../../data/namaz_guide.dart';
import '../hadith/hadith_list.dart';
import '../hadith/hadith_loader.dart';
import '../hadith/hadith_screen.dart';

/// The sources of a step. Hadiths open in the app, pages in the browser.
class ReferenceRows extends StatelessWidget {
  const ReferenceRows(this.references, {super.key});

  final List<Reference> references;

  @override
  Widget build(BuildContext context) =>
      RowGroup(children: [for (final r in references) _row(context, r)]);

  Widget _row(BuildContext context, Reference reference) => switch (reference) {
    HadithReference(:final books) => AppRow(
      title: bookNames(context, books),
      translateTitle: false,
      onTap: () => _open(context, reference),
    ),
    MusannafReference(:final number) => AppRow(
      title: '${context.tr('Musannaf Ibn Abi Shaybah')} \u2066$number\u2069',
      translateTitle: false,
    ),
    QuranReference(:final surah, :final ayah) => AppRow(
      title: ayahsName(context, surah, ayah, ayah),
      translateTitle: false,
    ),
    PageReference(:final title, :final url) => AppRow(
      title: title,
      subtitle: Uri.parse(url).host,
      onTap: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
    ),
  };

  void _open(BuildContext context, HadithReference reference) {
    final ids = [
      for (final r in references)
        if (r is HadithReference) r.id,
    ];
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HadithLoader(
          waitingTitle: 'Hadith',
          builder: (_, all) => HadithScreen(
            hadiths: [for (final id in ids) all.firstWhere((h) => h.id == id)],
            index: ids.indexOf(reference.id),
          ),
        ),
      ),
    );
  }
}

/// "Ibrahim 14:40-41", in the language of the app.
String ayahsName(BuildContext context, int surah, int from, int to) {
  final name = context.read<QuranRepo>().surah(surah).englishName;
  final ayahs = from == to ? '$from' : '$from-$to';
  return '${context.tr(name)} \u2066$surah:$ayahs\u2069';
}
