import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Texts of Flutter's own widgets, such as the date picker, for every language
/// of the app. Flutter has none for Hausa, and no Cupertino ones for Pashto:
/// those fall back to English instead of failing.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  ...GlobalMaterialLocalizations.delegates,
  _EnglishFallback<MaterialLocalizations>(GlobalMaterialLocalizations.delegate),
  _EnglishFallback<CupertinoLocalizations>(
    GlobalCupertinoLocalizations.delegate,
  ),
  _EnglishFallback<WidgetsLocalizations>(GlobalWidgetsLocalizations.delegate),
];

class _EnglishFallback<T> extends LocalizationsDelegate<T> {
  const _EnglishFallback(this.base);

  final LocalizationsDelegate<T> base;

  @override
  bool isSupported(Locale locale) => !base.isSupported(locale);

  @override
  Future<T> load(Locale locale) => base.load(const Locale('en'));

  @override
  bool shouldReload(_EnglishFallback<T> old) => false;
}
