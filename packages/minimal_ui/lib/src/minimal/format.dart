import 'package:flutter/widgets.dart' show BuildContext;

import 'localizations.dart';

/// Formats currency, dates and times for display, in the reader's language:
/// each member takes the [BuildContext] it prints in. Digits, separators,
/// month and weekday names and the day periods are ui_core's shared words
/// for the app's locale ([RawWidgetsLocalizations], 30 languages, through
/// [MinimalLocalizations.of]); the relative days are Minimal's own words,
/// English until an app adds its language ([MinimalLocalizations.delegateOf]).
/// The shapes stay Minimal's: day first, month as a word ("28 Aug 2026";
/// Arabic's ٢٨ أغسطس ٢٠٢٦).
/// [relative] accepts both timestamps so the caller controls the reference time.
///
/// ```dart
/// Text(MinimalFormat.money(context, 128400, symbol: '€', cents: false), style: t.giant)
/// ```
abstract final class MinimalFormat {
  /// Currency from MINOR units — cents, pence — so app data carries integers
  /// and never a float that drifts. `cents: false` rounds to whole units for
  /// the register where the decimals are noise (a headline total, a price
  /// chip). The currency is the app's: [symbol] ("€", "US$", "CHF ") leads
  /// the figure, and the sign leads the symbol: `-€12.50`. The digits and
  /// separators are the reader's ("€1,284.50"; German's "€1.284,50").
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

  /// The full day: "28 Aug 2026". Day first, month as a word — a numeric
  /// month is the one date shape that means two different days on two sides
  /// of the Atlantic. This is the app's own helper and keeps that order in
  /// every language; a [MinimalDatePicker]'s field follows the app's
  /// language instead ([RawWidgetsLocalizations.formatMediumDate]: "Aug 28, 2026"
  /// in English, "28 Aug 2026" in British English).
  static String date(BuildContext context, DateTime d) {
    final words = MinimalLocalizations.of(context);
    return '${words.digits(d.day)} ${words.monthsShort[d.month - 1]} '
        '${words.digits(d.year)}';
  }

  /// The day without the year: "28 Aug", for anything inside the current
  /// season of use, where the year is noise.
  static String dayMonth(BuildContext context, DateTime d) {
    final words = MinimalLocalizations.of(context);
    return '${words.digits(d.day)} ${words.monthsShort[d.month - 1]}';
  }

  /// "Fri", or "Friday" with `short: false`. Short is the name's first
  /// three letters in a Latin script, which abbreviates that way; a name in
  /// another script prints whole (Arabic's الجمعة, never الج).
  static String weekday(BuildContext context, DateTime d, {bool short = true}) {
    final words = MinimalLocalizations.of(context);
    final name = words.weekdays[d.weekday - 1];
    final latin = name.runes.every((r) => r < 0x0250);
    return short && latin && name.length > 3 ? name.substring(0, 3) : name;
  }

  /// Formats a time on the 24-hour [clock], for example `07:12`.
  /// Use [time12] for a 12-hour clock.
  static String time(BuildContext context, DateTime d) => clock(context, d);

  /// The 12-hour clock: "9:41 AM". No leading zero on the hour — a clock
  /// surface, not a timestamp. The marks and digits are the reader's (Arabic's
  /// "٩:٤١ ص").
  static String time12(BuildContext context, DateTime d) {
    final words = MinimalLocalizations.of(context);
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final mark = d.hour < 12 ? words.anteMeridiem : words.postMeridiem;
    return '${words.digits(hour)}:${words.digits(d.minute, width: 2)} $mark';
  }

  /// The 24-hour clock Minimal prints in mono: "07:00", "21:30", in
  /// the reader's digits (Arabic's "٢١:٣٠").
  static String clock(BuildContext context, DateTime d) {
    final words = MinimalLocalizations.of(context);
    return '${words.digits(d.hour, width: 2)}:${words.digits(d.minute, width: 2)}';
  }

  /// The sortable day an audit trail or a property prints: "2026-06-02".
  static String isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

  /// An activity row's timestamp: "28 Aug 07:12" — [dayMonth] with the day
  /// zero-padded so a mono column aligns, then the 24-hour [clock].
  static String stamp(BuildContext context, DateTime d) {
    final words = MinimalLocalizations.of(context);
    return '${words.digits(d.day, width: 2)} ${words.monthsShort[d.month - 1]} '
        '${clock(context, d)}';
  }

  /// The human answer to "when": "Today", "Yesterday", "Tomorrow", "3 days
  /// ago", "In 2 days", and past a week the plain [dayMonth].
  ///
  /// Measured in CALENDAR days, not elapsed hours: 11pm to 1am is one sleep
  /// and the reader calls it yesterday, however few hours it was. It gives up
  /// at a week because "In 23 days" is a worse answer than the date.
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
