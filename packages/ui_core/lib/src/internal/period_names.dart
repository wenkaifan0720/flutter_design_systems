/// The names of periods in the app's language.
library;

import 'package:flutter/widgets.dart';

import '../localizations.dart';
import '../upper_case.dart';
import 'period_texts.dart';
import 'templates.dart';

/// Reads [rawPeriodTexts].
class PeriodNames {
  /// The names for the language at [context].
  PeriodNames.of(BuildContext context)
    : _locale = Localizations.maybeLocaleOf(context),
      _texts = RawTranslations.of(context, rawPeriodTexts),
      words = RawWidgetsLocalizations.of(context);

  /// The names for [locale].
  PeriodNames.forLocale(Locale locale)
    : _locale = locale,
      _texts = RawTranslations.forLocale(locale, rawPeriodTexts),
      words = RawWidgetsLocalizations.forLocale(locale);

  final Locale? _locale;
  final RawTranslations _texts;

  /// The numbers and dates.
  final RawWidgetsLocalizations words;

  /// The name called [name].
  String text(String name) =>
      _texts.text(name, rawPeriodTexts['en']![name] ?? '');

  /// The name called [name] as it stands on a button, with a capital letter.
  String titled(String name) => titleOf(_texts.text('$name.name', text(name)));

  /// The name called [name] with [values] in its places.
  String filled(String name, Map<String, String> values) =>
      fillTemplate(text(name), (place) => values[place]);

  /// The form of [name] for [count].
  String counted(String name, int count) {
    final form = '$name.${pluralCategory(text('plural'), count)}';
    final own = _texts.text(form, _texts.text(name, ''));
    return fillTemplate(
      own.isEmpty ? _englishOf(name, form) : own,
      (_) => words.formatDecimal(count),
    );
  }

  static String _englishOf(String name, String form) {
    final english = rawPeriodTexts['en']!;
    return english[form] ?? english[name] ?? '';
  }

  /// [name] with a capital letter, for a list of them.
  String titleOf(String name) {
    final letters = name.characters;
    return '${upperCaseFor(letters.take(1).string, _locale)}'
        '${letters.skip(1)}';
  }

  /// [year] in the digits of the language, without "年" or the like.
  String year(int year) => [
    for (final digit in '$year'.split(''))
      words.formatDecimal(int.parse(digit)),
  ].join();
}
