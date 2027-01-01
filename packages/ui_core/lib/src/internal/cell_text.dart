/// What people type into a cell or paste from a spreadsheet, read in the
/// language of the app. Inside ui_core; not exported.
library;

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../localizations.dart';
import '../money.dart';
import 'decimal.dart';
import 'typed_money.dart';

final _quoted = RegExp('"([^"]*(?:""[^"]*)*)"(?=[\t\r\n]|\$)');
final _end = RegExp('[\t\r\n]');

/// The cells of [text] as spreadsheets copy them: a tab between two, each row in
/// a line of its own, and quotes round one that holds either.
List<List<String>> readCells(String text) {
  final rows = [<String>[]];
  for (var at = 0; ;) {
    final quoted = _quoted.matchAsPrefix(text, at);
    if (quoted != null) {
      rows.last.add(quoted[1]!.replaceAll('""', '"'));
      at = quoted.end;
    } else {
      final end = text.indexOf(_end, at), until = end < 0 ? text.length : end;
      rows.last.add(text.substring(at, until));
      at = until;
    }
    if (at == text.length) return rows;
    if (text[at] == '\t') {
      at++;
      continue;
    }
    at += text.startsWith('\r\n', at) ? 2 : 1;
    // The line break after the last row isn't another row.
    if (at == text.length) return rows;
    rows.add([]);
  }
}

/// The day that [text] names, in the order of day, month and year that [words]
/// has, or beginning with the year. The month can be a name. Null if it is none.
DateTime? readDate(
  String text,
  RawWidgetsLocalizations words, {
  @visibleForTesting DateTime? today,
}) {
  final numbers = [
    for (final match in RegExp('[0-9]+').allMatches(asciiDigits(text)))
      match[0]!,
  ];
  final int day, month;
  final String year;
  switch (numbers) {
    case [final first, final second, final third] when first.length == 4:
      (year, month, day) = (first, int.parse(second), int.parse(third));
    case [_, _, _]:
      final pattern = words.dateFieldPattern;
      final order = ['d', 'M', 'y']
        ..sort((a, b) => pattern.indexOf(a) - pattern.indexOf(b));
      String of(String letter) => numbers[order.indexOf(letter)];
      (year, month, day) = (of('y'), int.parse(of('M')), int.parse(of('d')));
    case [final first, final second]:
      final named = _monthIn(text, words);
      if (named == null) return null;
      month = named;
      (year, day) = first.length > 2
          ? (first, int.parse(second))
          : (second, int.parse(first));
    default:
      return null;
  }
  if (year.length > 4 || year.length == 3) return null;
  final date = DateTime(
    year.length == 4
        ? int.parse(year)
        : _yearOf(int.parse(year), today ?? DateTime.now()),
    month,
    day,
  );
  // The 31st of June would be the 1st of July.
  return date.month == month && date.day == day ? date : null;
}

// ICU's window for a year of two digits: 80 years back to 19 ahead.
int _yearOf(int digits, DateTime today) {
  final first = today.year - 80;
  return first + (digits - first) % 100;
}

// A full stop inside belongs to the word, as in the months of Thai.
final _letters = RegExp(
  r'\p{L}[\p{L}\p{M}]*(?:\.\p{L}[\p{L}\p{M}]*)*',
  unicode: true,
);

int? _monthIn(String text, RawWidgetsLocalizations words) {
  Set<String> wordsOf(String text) => {
    for (final word in _letters.allMatches(text.toLowerCase())) word[0]!,
  };
  final names = [
    for (var month = 1; month <= 12; month++)
      wordsOf(words.formatMediumDate(DateTime(2000, month))),
  ];
  // Without what every date has, such as "de" in Spanish.
  final common = names.reduce((a, b) => a.intersection(b));
  for (final word in wordsOf(text).difference(common)) {
    for (final (i, name) in names.indexed) {
      if (name
          .difference(common)
          .any(
            (own) =>
                word.startsWith(own) || word.length > 2 && own.startsWith(word),
          )) {
        return i + 1;
      }
    }
  }
  return null;
}

/// The number that [text] says, below zero also in brackets, as in accounts.
/// Null if it is none.
num? readNumber(String text, RawWidgetsLocalizations words) {
  final inBrackets = RegExp(r'^\s*\((.*)\)\s*$').firstMatch(text)?[1];
  final read = words.parseDecimal(inBrackets ?? text);
  if (read == null || inBrackets != null && read < 0) return null;
  final value = inBrackets == null ? read : -read;
  return value == value.truncateToDouble() && value.abs() < 1e15
      ? value.toInt()
      : value;
}

/// [value] to be typed over: with all its decimals, and not in groups.
String writeNumberPlain(num value, RawWidgetsLocalizations words) =>
    formatDecimal(
      value,
      decimalSymbolsOf(words),
      fractionDigits: decimalsOf(value.toDouble()),
      pattern: '0',
    );

/// The amount that [text] says in [currency], with its sign, its code or
/// neither. Null if it is none, or one in another currency.
RawMoney? readMoney(
  String text,
  String currency,
  RawWidgetsLocalizations words,
) {
  final amount = TypedMoney(
    currency: currency,
    symbols: decimalSymbolsOf(words),
    signed: true,
    currencyOf: (sign) => currencyMeant(sign, [currency], words),
  ).readAmount(text);
  if (amount == null) return null;
  final digits = amount.$1.replaceFirst('-', '').split('.');
  final decimals = RawMoney(0, currency).fractionDigits;
  final units = int.parse(
    digits.first +
        (digits.length > 1 ? digits.last : '').padRight(decimals, '0'),
  );
  return RawMoney(amount.$1.startsWith('-') ? -units : units, currency);
}

/// [money] to be typed over: without the sign of its currency, and not in groups.
String writeMoneyPlain(RawMoney money, RawWidgetsLocalizations words) {
  final digits = '${money.minorUnits.abs()}'.padLeft(
        money.fractionDigits + 1,
        '0',
      ),
      whole = digits.length - money.fractionDigits,
      symbols = decimalSymbolsOf(words);
  return '${money.minorUnits < 0 ? symbols.minusSign : ''}'
      '${writeDigits(digits.substring(0, whole), digits.substring(whole), symbols, pattern: '0')}';
}

/// Whether [text] says yes or no: as a spreadsheet does, or with one of the words
/// [yes] and [no].
bool? readYesNo(String text, {required String yes, required String no}) {
  final said = text.trim().toLowerCase();
  if ({'true', '1', yes.toLowerCase()}.contains(said)) return true;
  if ({'false', '0', no.toLowerCase()}.contains(said)) return false;
  return null;
}
