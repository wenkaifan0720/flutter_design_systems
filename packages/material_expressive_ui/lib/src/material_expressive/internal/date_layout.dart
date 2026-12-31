import 'package:ui_core/ui_core.dart';

/// The order and the signs in which a date is typed in a language, from
/// [RawWidgetsLocalizations.dateFieldPattern]: a day and a month with two digits,
/// a year with four.
class DateLayout {
  /// The layout for the language of [words].
  factory DateLayout(RawWidgetsLocalizations words) {
    final fields = <String>[], signs = <String>[];
    var end = 0;
    for (final part in RegExp('y+|M+|d+').allMatches(words.dateFieldPattern)) {
      if (fields.isNotEmpty) {
        signs.add(words.dateFieldPattern.substring(end, part.start));
      }
      fields.add(part[0]![0]);
      end = part.end;
    }
    return DateLayout._(words, fields, signs);
  }

  const DateLayout._(this._words, this._fields, this._signs);

  final RawWidgetsLocalizations _words;

  // 'd', 'M' and 'y' in the order they are typed, and what stands between them.
  final List<String> _fields, _signs;

  /// How many digits a whole date has.
  static const int digits = 8;

  static int _length(String field) => field == 'y' ? 4 : 2;

  /// What an empty field shows, such as "MM/DD/YYYY" or "TT.MM.JJJJ".
  String get hint => _join([
    for (final field in _fields)
      switch (field) {
        'y' => _words.dateFieldYearPlaceholder,
        'M' => _words.dateFieldMonthPlaceholder,
        _ => _words.dateFieldDayPlaceholder,
      }.toUpperCase(),
  ]);

  /// [date] as it is typed.
  String text(DateTime date) => _join([
    for (final field in _fields)
      switch (field) {
        'y' => date.year,
        'M' => date.month,
        _ => date.day,
      }.toString().padLeft(_length(field), '0'),
  ]);

  /// The first [typed] digits with the signs between them.
  String spaced(String typed) {
    final parts = <String>[];
    var at = 0;
    for (final field in _fields) {
      if (at >= typed.length) break;
      final end = at + _length(field);
      parts.add(typed.substring(at, end < typed.length ? end : typed.length));
      at = end;
    }
    return _join(parts);
  }

  /// The year, the month and the day in [typed], a whole date's digits.
  (int year, int month, int day) read(String typed) {
    final value = <String, int>{};
    var at = 0;
    for (final field in _fields) {
      value[field] = int.parse(typed.substring(at, at += _length(field)));
    }
    return (value['y']!, value['M']!, value['d']!);
  }

  String _join(List<String> parts) => [
    for (final (i, part) in parts.indexed) ...[if (i > 0) _signs[i - 1], part],
  ].join();
}
