import 'package:flutter/widgets.dart' show BuildContext;
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

/// Display formatting in the reader's language: each member takes the
/// [BuildContext] it prints in and formats through ui_core's
/// `RawWidgetsLocalizations` (30 languages: their digits, separators, month
/// names and date orders), the formats Retro Desktop's own parts print in.
///
/// ```dart
/// Text(RetroDesktopFormat.number(context, 1200))
/// ```
abstract final class RetroDesktopFormat {
  /// A reading with the reader's digits and separators: "1,234.5" in English,
  /// "1.234,5" in German.
  static String number(BuildContext context, num value) =>
      RawWidgetsLocalizations.of(context).formatDecimal(value);

  /// Calendar or clock digits, ungrouped and zero-padded to [digits], in the
  /// reader's digits: `integer(context, 7, digits: 2)` is "07" (Arabic's
  /// "٠٧").
  static String integer(BuildContext context, int value, {int digits = 1}) {
    assert(digits > 0);
    final words = RawWidgetsLocalizations.of(context);
    final ascii = value.abs().toString().padLeft(digits, '0');
    final shown = StringBuffer(value < 0 ? '-' : '');
    for (final unit in ascii.codeUnits) {
      shown.write(words.formatDecimal(unit - 0x30));
    }
    return shown.toString();
  }

  /// A calendar month heading: "November 2026" ("März 2026" in German).
  static String monthYear(BuildContext context, DateTime value) =>
      RawWidgetsLocalizations.of(context).formatMonthYear(value);

  /// A complete date as a screen reader names a calendar's day, in the
  /// reader's language.
  static String date(BuildContext context, DateTime value) =>
      RawWidgetsLocalizations.of(context).formatFullDate(value);

  /// A chosen day as a field or a list shows it: its month short, the day and the year, in the device's language and
  /// its order ("Oct 2, 2026"; "2 oct. 2026" in French). The one day format the look shows a day in: the date field's
  /// value, a list's due date.
  ///
  /// ```dart
  /// Text(RetroDesktopFormat.mediumDate(context, DateTime(2026, 10, 2)))
  /// ```
  static String mediumDate(BuildContext context, DateTime value) =>
      RawWidgetsLocalizations.of(context).formatMediumDate(value);

  /// A ratio as a percent: "42%" ("42 %" in French).
  static String percent(BuildContext context, double value) =>
      RawWidgetsLocalizations.of(context).formatPercent(value);
}
