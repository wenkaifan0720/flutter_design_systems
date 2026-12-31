import 'package:flutter/widgets.dart' show BuildContext;

import 'localizations.dart';

/// Formats money, dates and times in the app's language and digits.
///
/// Dates put the day first and the month as a word, in every language: "28 Aug
/// 2026".
///
/// ```dart
/// Text(MinimalFormat.money(context, 128400, symbol: '€', cents: false), style: t.giant)
/// ```
abstract final class MinimalFormat {
  /// An amount in [minorUnits], such as cents or pence: `-€12.50` for -1250.
  ///
  /// [symbol] stands before the number, after a minus sign. Without [cents] the
  /// amount is rounded to whole units.
  static String money(
    BuildContext context,
    int minorUnits, {
    required String symbol,
    bool cents = true,
  }) {
    final negative = minorUnits < 0;
    final absolute = minorUnits.abs();
    final whole = absolute ~/ 100;
    final remainder = absolute % 100;
    final shared = RawWidgetsLocalizations.of(context);
    final body = cents
        ? shared.formatDecimal(whole + remainder / 100, fractionDigits: 2)
        : shared.formatDecimal(remainder >= 50 ? whole + 1 : whole);
    return '${negative ? '-' : ''}$symbol$body';
  }

  /// A date with its year: "28 Aug 2026". The day comes first in every
  /// language; for the app's own order, as in a date picker, use
  /// [RawWidgetsLocalizations.formatMediumDate].
  static String date(BuildContext context, DateTime d) {
    final words = MinimalLocalizations.of(context);
    return '${words.digits(d.day)} ${words.monthsShort[d.month - 1]} '
        '${words.digits(d.year)}';
  }

  /// A date without its year: "28 Aug".
  static String dayMonth(BuildContext context, DateTime d) {
    final words = MinimalLocalizations.of(context);
    return '${words.digits(d.day)} ${words.monthsShort[d.month - 1]}';
  }

  /// The weekday: "Fri", or "Friday" when [short] is false. Only names in Latin
  /// letters are shortened, to three letters.
  static String weekday(BuildContext context, DateTime d, {bool short = true}) {
    final words = MinimalLocalizations.of(context);
    final name = words.weekdays[d.weekday - 1];
    final latin = name.runes.every((r) => r < 0x0250);
    return short && latin && name.length > 3 ? name.substring(0, 3) : name;
  }

  /// The time on a 24-hour clock: "07:12". The same as [clock].
  static String time(BuildContext context, DateTime d) => clock(context, d);

  /// The time on a 12-hour clock: "9:41 AM".
  static String time12(BuildContext context, DateTime d) {
    final words = MinimalLocalizations.of(context);
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final mark = d.hour < 12 ? words.anteMeridiem : words.postMeridiem;
    return '${words.digits(hour)}:${words.digits(d.minute, width: 2)} $mark';
  }

  /// The time on a 24-hour clock: "07:12".
  static String clock(BuildContext context, DateTime d) {
    final words = MinimalLocalizations.of(context);
    return '${words.digits(d.hour, width: 2)}:${words.digits(d.minute, width: 2)}';
  }

  /// A date that sorts as text: "2026-06-02".
  static String isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

  /// A date and a 24-hour time: "28 Aug 07:12". The day always has two digits.
  static String stamp(BuildContext context, DateTime d) {
    final words = MinimalLocalizations.of(context);
    return '${words.digits(d.day, width: 2)} ${words.monthsShort[d.month - 1]} '
        '${clock(context, d)}';
  }

  /// A day in relation to [now]: "Today", "Yesterday", "In 2 days", and from a
  /// week on the date ([dayMonth]). It counts calendar days, not hours.
  static String relative(
    BuildContext context,
    DateTime d, {
    required DateTime now,
  }) {
    // Calendar days compared in UTC: two local midnights across a
    // daylight-saving change are 23 or 25 hours apart, and `inDays` would
    // call tomorrow today.
    final days = DateTime.utc(
      d.year,
      d.month,
      d.day,
    ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
    final said = MinimalLocalizations.of(context).relativeDay(days);
    return said.isEmpty ? dayMonth(context, d) : said;
  }

  static String _two(int value) => value.toString().padLeft(2, '0');
}
