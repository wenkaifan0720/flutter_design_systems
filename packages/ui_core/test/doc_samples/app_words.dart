// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The app's English dates: the day first, in every region.
class AppWords extends DefaultRawWidgetsLocalizations {
  const AppWords();

  @override
  String formatMediumDate(DateTime date) =>
      '${date.day} ${formatShortMonth(date)} ${date.year}';

  @override
  String get dateFieldPattern => 'dd/MM/y';
}

/// Loads [AppWords] for English; other languages fall to the next delegate.
class AppWordsDelegate extends LocalizationsDelegate<RawWidgetsLocalizations> {
  const AppWordsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'en';

  @override
  Future<RawWidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<RawWidgetsLocalizations>(const AppWords());

  @override
  bool shouldReload(AppWordsDelegate old) => false;
}

const appDelegates = [AppWordsDelegate(), RawWidgetsLocalizations.delegate];
