/// The names of countries and currencies.
library;

import 'package:flutter/widgets.dart';

import 'internal/names_english.dart';

/// The names of countries in the app's language, for a list of them.
///
/// They are English unless the app's `localizationsDelegates` have a
/// `RawCountryNamesDelegate`, from `package:ui_core/names.dart`, or a delegate of
/// its own for this type.
///
/// {@category Forms & fields}
class RawCountryNames {
  /// The [names] in a language.
  const RawCountryNames(this.names);

  /// The names by the countries' ISO 3166 codes, such as 'GB', in the
  /// alphabetical order of the language.
  final Map<String, String> names;

  /// The names in English.
  static final RawCountryNames english = RawCountryNames(
    namesIn(countriesInEnglish),
  );

  /// The names for [context].
  static RawCountryNames of(BuildContext context) =>
      Localizations.of(context, RawCountryNames) ?? english;
}

/// The names of currencies in the app's language, for a list of them.
///
/// They are English unless the app's `localizationsDelegates` have a
/// `RawCurrencyNamesDelegate`, from `package:ui_core/names.dart`, or a delegate of
/// its own for this type.
///
/// {@category Forms & fields}
class RawCurrencyNames {
  /// The [names] in a language.
  const RawCurrencyNames(this.names);

  /// The names by the currencies' ISO 4217 codes, such as 'EUR', in the
  /// alphabetical order of the language.
  final Map<String, String> names;

  /// The names in English.
  static final RawCurrencyNames english = RawCurrencyNames(
    namesIn(currenciesInEnglish),
  );

  /// The names for [context].
  static RawCurrencyNames of(BuildContext context) =>
      Localizations.of(context, RawCurrencyNames) ?? english;
}

/// The names in [lines], each with its code before it.
Map<String, String> namesIn(String lines) => {
  for (final line in lines.split('\n'))
    line.substring(0, line.indexOf(' ')): line.substring(line.indexOf(' ') + 1),
};
