import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/app_icons.dart';
import '../../core/hadith_repo.dart';
import '../../core/l10n.dart';
import '../../core/settings.dart';
import '../../core/ui/app_widgets.dart';

/// Loads the hadiths in the language of the app and shows a spinner or an error
/// until [builder] can use them.
class HadithLoader extends StatefulWidget {
  const HadithLoader({super.key, required this.builder, this.waitingTitle});

  /// Set when [builder] makes a whole screen: the spinner and the error then get
  /// an app bar with this title.
  final String? waitingTitle;
  final Widget Function(BuildContext, List<Hadith>) builder;

  @override
  State<HadithLoader> createState() => _HadithLoaderState();
}

class _HadithLoaderState extends State<HadithLoader> {
  AppLang? _lang;
  late Future<List<Hadith>> _hadiths;

  void _load() {
    _hadiths = context.read<HadithRepo>().load(_lang!.code);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.select<AppSettings, AppLang>((s) => s.lang);
    if (lang != _lang) {
      _lang = lang;
      _load();
    }
    return FutureBuilder(
      key: ValueKey(lang), // never shows the language that was left
      future: _hadiths,
      builder: (context, snapshot) {
        if (snapshot.data case final hadiths?) {
          return widget.builder(context, hadiths);
        }
        // hasError stays true while a new try is running.
        if (snapshot.hasError &&
            snapshot.connectionState == ConnectionState.done) {
          return _waiting(
            StateMessage(
              icon: AppIcons.autoStories,
              title: 'Could not load the hadiths',
              message: 'Close the app, open it again and try once more.',
              primaryLabel: 'Try again',
              onPrimary: () => setState(_load),
            ),
          );
        }
        return _waiting(
          Center(
            child: CircularProgressIndicator(
              semanticsLabel: context.tr('Loading hadiths'),
            ),
          ),
        );
      },
    );
  }

  Widget _waiting(Widget child) => switch (widget.waitingTitle) {
    null => child,
    final title => Scaffold(
      appBar: AppBar(title: ScreenTitle(title)),
      body: child,
    ),
  };
}
