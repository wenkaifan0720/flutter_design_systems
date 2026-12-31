// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The app's own search text. All others are in the user's language.
class AppTexts extends DefaultRawWidgetsLocalizations {
  AppTexts(this.locale) : super.forLocale(locale);

  final Locale locale;

  @override
  String get searchFieldLabel => switch (locale.languageCode) {
    'en' => 'Find',
    'de' => 'Finden',
    _ => super.searchFieldLabel,
  };
}

class AppTextsDelegate extends LocalizationsDelegate<RawWidgetsLocalizations> {
  const AppTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<RawWidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<RawWidgetsLocalizations>(AppTexts(locale));

  @override
  bool shouldReload(AppTextsDelegate old) => false;
}

const appTextDelegates = [
  AppTextsDelegate(),
  RawWidgetsLocalizations.widgetsDelegate,
];
