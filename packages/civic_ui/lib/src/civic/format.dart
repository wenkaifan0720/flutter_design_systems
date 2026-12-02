/// Date, time, amount and count formats for public services, in the app's
/// language.
///
/// Dates use a written month, so a day never reads as another (3/4 is the
/// 3rd of April in one place and March the 4th in another), in the order
/// the app's locale writes a day, as a date field does (see
/// `CivicDatePicker`): [CivicFormat.dateOf] writes `November 14, 2026` in
/// American English and `14 November 2026` in British English. Sums and
/// counts are in the reader's digits and separators. Times follow the
/// device's clock setting: in English in Civic's own words ("9am to
/// 5:30pm", "midday"), in another language as that language writes a time.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Formats dates, times and numbers for Civic services, each through the
/// app's `RawWidgetsLocalizations`.
///
/// The dates ([dateOf], [dayMonthOf], [dateRangeOf], [relativeOf]) follow
/// the app's locale, as its date fields do, so one screen never writes a day
/// two ways: the locale's order, month words and digits. Under a default
/// `MaterialApp` that is American English ("November 14, 2026" beside a
/// field showing 11/14/2026); for day-first English give the app
/// `locale: Locale('en', 'GB')` ("14 November 2026" beside 14/11/2026).
/// Sums and counts ([money], [count], [plural]) are in the locale's digits
/// and separators ("1,240" in English, "1 240" in French, "١٬٢٤٠" in
/// Arabic). Times ([time], [clock], [clockRange]) are Civic's house style in
/// English ("5:30pm", "midday", "9am to 5pm") and the locale's own time in
/// another language.
abstract final class CivicFormat {
  /// [minorUnits] with [symbol], in the reader's digits and decimal mark:
  /// `€60` or `€62.50` in English, `€62,50` in French. The sign leads the
  /// symbol: `-€12.50`.
  ///
  /// Set [cents] to show two decimal places even for a whole amount.
  static String money(
    BuildContext context,
    int minorUnits, {
    required String symbol,
    bool cents = false,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    final absolute = minorUnits.abs();
    final body = cents || absolute % 100 != 0
        ? words.formatDecimal(absolute / 100, fractionDigits: 2)
        : words.formatDecimal(absolute ~/ 100);
    return '${minorUnits < 0 ? '-' : ''}$symbol$body';
  }

  /// A count in the reader's digits and separators: "1,240" in English.
  static String count(BuildContext context, int value) =>
      RawWidgetsLocalizations.of(context).formatDecimal(value);

  /// A count with its noun, [one] for 1 and [many] for any other count:
  /// "1 permit", "3 permits". The words are the app's, in its language.
  static String plural(BuildContext context, int n, String one, String many) =>
      '${count(context, n)} ${n == 1 ? one : many}';

  /// The day as the app's locale writes it, its month in words: "November
  /// 14, 2026" in American English, "14 November 2026" in British English,
  /// "١٤ نوفمبر ٢٠٢٦" in Arabic. With [weekday], the locale's full date
  /// ("Saturday, November 14, 2026"). The order is the one the app's date
  /// fields use, so a page never writes a day two ways.
  static String dateOf(
    BuildContext context,
    DateTime d, {
    bool weekday = false,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    return weekday
        ? words.formatFullDate(d)
        : _spelled(words, words.formatMediumDate(d), d);
  }

  /// The day without its year as the app's locale writes it, its month in
  /// words: "November 14" in American English, "14 November" in British
  /// English. For a day in the year the reader is in.
  static String dayMonthOf(BuildContext context, DateTime d) {
    final words = RawWidgetsLocalizations.of(context);
    return _spelled(words, words.formatShortMonthDay(d), d);
  }

  /// Two days as a range in the app's locale: "November 3 to November 14,
  /// 2026" in American English, "3 November to 14 November 2026" in British,
  /// the year once where both days share it, else both in full. English
  /// joins them with "to"; another language with a dash.
  static String dateRangeOf(
    BuildContext context,
    DateTime start,
    DateTime end,
  ) {
    final to = _to(context);
    return start.year == end.year
        ? '${dayMonthOf(context, start)}$to${dateOf(context, end)}'
        : '${dateOf(context, start)}$to${dateOf(context, end)}';
  }

  /// The answer to "when" against [now], in the app's locale: in English
  /// "today", "yesterday", "tomorrow", lower case as it stands in a sentence
  /// ("Sent today"; a sentence that starts with it raises its first letter);
  /// in another language the locale's word for today. Any other day by
  /// [dayMonthOf], with its year ([dateOf]) when it is not [now]'s. Counted
  /// in calendar days, so 11pm to 1am is a day.
  static String relativeOf(
    BuildContext context,
    DateTime d, {
    required DateTime now,
  }) {
    final days = _daysApart(d, now);
    final english = _english(context);
    if (days == 0) {
      return english
          ? 'today'
          : RawWidgetsLocalizations.of(context).currentDateLabel;
    }
    if (english && days == -1) return 'yesterday';
    if (english && days == 1) return 'tomorrow';
    return d.year == now.year ? dayMonthOf(context, d) : dateOf(context, d);
  }

  /// The month in full, as the app's locale names it on its own:
  /// "November".
  static String month(BuildContext context, DateTime d) =>
      RawWidgetsLocalizations.of(context).formatMonth(d);

  /// The time of day on the reader's device's clock: [clock] with the
  /// 24-hour clock where the device asks for it
  /// ([MediaQuery.alwaysUse24HourFormatOf]).
  static String time(BuildContext context, DateTime d) => clock(
    context,
    d,
    twentyFourHour: MediaQuery.alwaysUse24HourFormatOf(context),
  );

  /// [d]'s time of day. In English, Civic's own words: on the 24-hour clock
  /// "17:30", else "midday", "midnight", "9am" and "5:30pm". In another
  /// language, the locale's time (`RawWidgetsLocalizations.formatTimeOfDay`),
  /// on the 24-hour clock where [twentyFourHour] asks for it. Use [time] to
  /// follow the device's clock setting.
  static String clock(
    BuildContext context,
    DateTime d, {
    required bool twentyFourHour,
  }) {
    if (!_english(context)) {
      return RawWidgetsLocalizations.of(context).formatTimeOfDay(
        RawTimeOfDay.fromDateTime(d),
        alwaysUse24HourFormat: twentyFourHour,
      );
    }
    if (twentyFourHour) return '${_two(d.hour)}:${_two(d.minute)}';
    if (d.minute == 0 && d.hour == 0) return 'midnight';
    if (d.minute == 0 && d.hour == 12) return 'midday';
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute == 0 ? '' : ':${_two(d.minute)}';
    return '$hour$minute${d.hour < 12 ? 'am' : 'pm'}';
  }

  /// Two times as a range on the clock asked for: "9am to 5pm" in English,
  /// the locale's times joined with a dash in another language.
  static String clockRange(
    BuildContext context,
    DateTime start,
    DateTime end, {
    required bool twentyFourHour,
  }) =>
      '${clock(context, start, twentyFourHour: twentyFourHour)}'
      '${_to(context)}'
      '${clock(context, end, twentyFourHour: twentyFourHour)}';

  static bool _english(BuildContext context) =>
      (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en';

  static String _to(BuildContext context) => _english(context) ? ' to ' : ' – ';

  static String _two(int value) => value.toString().padLeft(2, '0');

  static int _daysApart(DateTime d, DateTime now) => DateTime.utc(
    d.year,
    d.month,
    d.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  // [text], a locale pattern's day with its month short, with the month in
  // full: the locale's month and year with the year taken away. A locale
  // whose pattern writes the month as a number keeps it.
  static String _spelled(
    RawWidgetsLocalizations words,
    String text,
    DateTime d,
  ) {
    final short = words.formatShortMonth(d);
    final full = words
        .formatMonthYear(d)
        .replaceFirst(words.formatYear(d), '')
        .trim();
    if (short.isEmpty || full.isEmpty || !text.contains(short)) return text;
    return text.replaceFirst(short, full);
  }
}
