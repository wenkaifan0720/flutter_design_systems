import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'internal/names_data.dart';
import 'localizations.dart';
import 'names.dart';

/// The names of countries in the app's language, for its `localizationsDelegates`.
/// Without a translation they are English.
///
/// {@category Forms & fields}
class RawCountryNamesDelegate extends LocalizationsDelegate<RawCountryNames> {
  /// The names in all languages of [RawWidgetsLocalizations].
  const RawCountryNamesDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<RawCountryNames> load(Locale locale) =>
      SynchronousFuture(switch (countriesByLanguage[languageKeyOf(locale)]) {
        null => RawCountryNames.english,
        final lines => RawCountryNames(namesIn(lines)),
      });

  @override
  bool shouldReload(RawCountryNamesDelegate old) => false;
}

/// The names of currencies in the app's language, for its
/// `localizationsDelegates`. Without a translation they are English.
///
/// {@category Forms & fields}
class RawCurrencyNamesDelegate extends LocalizationsDelegate<RawCurrencyNames> {
  /// The names in all languages of [RawWidgetsLocalizations].
  const RawCurrencyNamesDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<RawCurrencyNames> load(Locale locale) =>
      SynchronousFuture(switch (currenciesByLanguage[languageKeyOf(locale)]) {
        null => RawCurrencyNames.english,
        final lines => RawCurrencyNames(namesIn(lines)),
      });

  @override
  bool shouldReload(RawCurrencyNamesDelegate old) => false;
}
