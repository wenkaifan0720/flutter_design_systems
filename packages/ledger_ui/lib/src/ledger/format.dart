import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawTimeOfDay;
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:ui_core/ui_core.dart' show upperCaseFor;
import 'package:intl/intl.dart' show Intl, NumberFormat;

import 'components/host.dart' show LedgerHost;

/// Ledger's display formatting: the money, days, clock times and counts a
/// finance screen prints, in the shapes a bank statement writes them, in the
/// reader's language. Each member that writes text or figures takes the
/// [BuildContext] it prints in: days, months, clock times and counts come
/// from ui_core's `RawWidgetsLocalizations` (30 languages), and money is in
/// the app's currency ([LedgerHost.currency]) with the reader's symbol
/// placement, digits and separators ("−$1,326.44" in American English,
/// "−1.326,44 €" in German), through intl.
///
/// Nothing here touches [DateTime.now]: the caller passes the moment, because
/// a formatter that reads the clock cannot be tested.
///
/// ```dart
/// Text(LedgerFormat.money(context, -1326.44), style: t.amount)
/// ```
abstract final class LedgerFormat {
  /// The true minus (U+2212) every negative amount carries.
  static const String minus = '−';

  /// An amount in the parts a hung figure prints: its sign (the true minus
  /// for a negative; "+" for a positive only with [showSign]; else none),
  /// the currency's symbol, its whole units with the reader's grouping, the
  /// reader's decimal mark and its minor units (both "" for a currency with
  /// none, the yen): `moneyParts(context, -1326.44)` is
  /// `(sign: '−', symbol: '$', whole: '1,326', decimalSeparator: '.', cents: '44')`
  /// in dollars in American English. Ledger's figures (a register's amounts,
  /// [LedgerAmount]) hang the symbol before the whole in every language, so a
  /// column of amounts aligns on its figures; [money] places it as the
  /// reader's locale does. [currency] overrides the host's ISO 4217 code.
  static ({
    String sign,
    String symbol,
    String whole,
    String decimalSeparator,
    String cents,
  })
  moneyParts(
    BuildContext context,
    num amount, {
    bool showSign = false,
    String? currency,
  }) {
    final format = _currencyFormat(context, currency);
    final digits = format.decimalDigits ?? 2;
    var unit = 1;
    for (var i = 0; i < digits; i++) {
      unit *= 10;
    }
    final minor = (amount.abs() * unit).round();
    final locale = format.locale;
    return (
      sign: _signOf(amount, showSign, unit),
      symbol: format.currencySymbol,
      whole: NumberFormat.decimalPattern(locale).format(minor ~/ unit),
      decimalSeparator: digits == 0 ? '' : format.symbols.DECIMAL_SEP,
      cents: digits == 0
          ? ''
          : NumberFormat('0' * digits, locale).format(minor % unit),
    );
  }

  /// An amount as a line of text prints it, in the app's currency and the
  /// reader's shape: "$6,248.30", "−$1,326.44", "+$3,412.50" with
  /// `showSign: true` in dollars in American English; "1.326,44 €" in euros
  /// in German; "¥1,326" in yen. `showCents: false` rounds to whole units
  /// (half to even): "$2,700". [currency] overrides the host's ISO 4217
  /// code.
  static String money(
    BuildContext context,
    num amount, {
    bool showCents = true,
    bool showSign = false,
    String? currency,
  }) {
    final format = _currencyFormat(
      context,
      currency,
      decimalDigits: showCents ? null : 0,
    );
    final digits = format.decimalDigits ?? 2;
    var unit = 1;
    for (var i = 0; i < digits; i++) {
      unit *= 10;
    }
    final size = digits == 0
        ? wholeDollars(amount)
        : (amount.abs() * unit).round() / unit;
    final lead = _signOf(amount, showSign, unit);
    return '$lead${format.format(size)}';
  }

  /// The currency format at [context]: the reader's locale, the host's
  /// currency (or [currency]).
  static NumberFormat _currencyFormat(
    BuildContext context,
    String? currency, {
    int? decimalDigits,
  }) {
    final code = currency ?? LedgerHost.currencyOf(context);
    final tag = Localizations.maybeLocaleOf(context)?.toString() ?? 'en';
    final locale = Intl.verifiedLocale(
      tag,
      NumberFormat.localeExists,
      onFailure: (_) => 'en',
    );
    final natural = NumberFormat.simpleCurrency(locale: locale, name: code);
    if (decimalDigits == null || (natural.decimalDigits ?? 2) == 0) {
      return natural;
    }
    return NumberFormat.simpleCurrency(
      locale: locale,
      name: code,
      decimalDigits: decimalDigits,
    );
  }

  /// [words] kept on one line wherever they fall in a paragraph, as the
  /// source's `.nowrap` keeps a figure in a sentence: a word joiner (U+2060)
  /// between each two characters and no-break spaces for spaces, so
  /// "−$1,326.44" never breaks after its sign. Readers pass the joiners over.
  ///
  /// ```dart
  /// Text('The Wren Card balance of ${LedgerFormat.unbroken(LedgerFormat.money(context, -1326.44))} is netted out.')
  /// ```
  static String unbroken(String words) => words
      .replaceAll(' ', '\u00A0')
      .runes
      .map(String.fromCharCode)
      .join('\u2060');

  /// [figure] held left to right inside text of either direction: wrapped
  /// in a left-to-right isolate (U+2066 to U+2069), so a line that reads
  /// right to left prints "+$73.42" and "··4821" as written, never
  /// "$73.42+" and "4821··". Readers pass the marks over.
  ///
  /// ```dart
  /// Text('${LedgerFormat.isolated('+3.86%')} since September')
  /// ```
  static String isolated(String figure) => '\u2066$figure\u2069';

  /// The whole dollars of [amount]'s size, rounded half to even: 2.50 is 2,
  /// 3.50 is 4.
  static int wholeDollars(num amount) {
    final cents = (amount.abs() * 100).round();
    final dollars = cents ~/ 100;
    final rest = cents % 100;
    return rest > 50 || (rest == 50 && dollars.isOdd) ? dollars + 1 : dollars;
  }

  static String _signOf(num amount, bool sign, int unit) {
    if ((amount.abs() * unit).round() == 0) return '';
    if (amount < 0) return minus;
    return sign ? '+' : '';
  }

  /// A day as a date, in the reader's language: "Nov 1"; with [showWeekday],
  /// "Sun, Nov 1"; with [showYear], "Nov 1, 2026" (American English).
  static String date(
    BuildContext context,
    DateTime d, {
    bool showWeekday = false,
    bool showYear = false,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    final day = showYear
        ? words.formatMediumDate(d)
        : words.formatShortMonthDay(d);
    if (!showWeekday) return day;
    // ui_core names a weekday only as a calendar's head ("Su"); in English
    // Ledger writes the statement's three letters.
    final weekday = _inEnglish(context)
        ? _englishWeekdays[d.weekday - 1]
        : words.formatShortWeekday(d.weekday);
    return '$weekday${words.listSeparator}$day';
  }

  /// A day in full: "Wednesday, October 28, 2026" in American English.
  static String longDate(BuildContext context, DateTime d) =>
      RawWidgetsLocalizations.of(context).formatFullDate(d);

  /// The month: "October", or "Oct" with `short: true`; with [showYear],
  /// "October 2026" (American English).
  static String month(
    BuildContext context,
    DateTime d, {
    bool short = false,
    bool showYear = false,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    if (showYear && !short) return words.formatMonthYear(d);
    final name = short ? words.formatShortMonth(d) : words.formatMonth(d);
    return showYear ? '$name ${words.formatYear(d)}' : name;
  }

  /// The clock time on the reader's clock: "8:12 AM" in English, "08:12" in
  /// German; on a twenty-four-hour clock where [alwaysUse24HourFormat] asks,
  /// or, left null, where the device does
  /// ([MediaQuery.alwaysUse24HourFormatOf]).
  static String time(
    BuildContext context,
    DateTime d, {
    bool? alwaysUse24HourFormat,
  }) {
    final h24 =
        alwaysUse24HourFormat ??
        MediaQuery.maybeAlwaysUse24HourFormatOf(context) ??
        false;
    if (!h24 && _inEnglish(context)) {
      // The statement's clock: a plain space before the AM or PM.
      final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
      final minute = d.minute.toString().padLeft(2, '0');
      return '$hour:$minute ${d.hour < 12 ? 'AM' : 'PM'}';
    }
    return RawWidgetsLocalizations.of(context).formatTimeOfDay(
      RawTimeOfDay(hour: d.hour, minute: d.minute),
      alwaysUse24HourFormat: h24,
    );
  }

  static bool _inEnglish(BuildContext context) =>
      (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en';

  static const List<String> _englishWeekdays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  /// A monogram's letters: the first letters of a name's first and last
  /// text, or the first two of a one-word name: "Blue Fern Café" is "BC",
  /// "Ursula K. Le Guin" is "UG", "Cloudbox" is "CL". Capitals are [locale]'s
  /// ([upperCaseFor]).
  static String initials(String name, {Locale? locale}) {
    final words = name
        .replaceAll('&', ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && _alnum.hasMatch(w[0]))
        .toList();
    if (words.isEmpty) return '';
    if (words.length > 1) {
      return upperCaseFor(words.first[0], locale) +
          upperCaseFor(words.last[0], locale);
    }
    final w = words.first;
    return upperCaseFor(w.substring(0, w.length < 2 ? w.length : 2), locale);
  }

  static final RegExp _alnum = RegExp(r'[\p{L}\p{N}]', unicode: true);

  /// A share as a whole percent, rounded half to even: `percent(2840, 4000)`
  /// is 71. A [whole] of 0 is no share yet, and neither is a part or
  /// whole that is no number: 0 (the new goal's preview reads "0%" before
  /// its target is set).
  static int percent(num part, num whole) {
    if (whole == 0 || !part.isFinite || !whole.isFinite) return 0;
    final v = 100 * part / whole;
    final floor = v.floor();
    final rest = v - floor;
    if (rest > 0.5 || (rest == 0.5 && floor.isOdd)) return floor + 1;
    return floor;
  }

  /// A count with the reader's grouping: `14880` is "14,880" in English,
  /// "14.880" in German.
  static String count(BuildContext context, int value) =>
      RawWidgetsLocalizations.of(context).formatDecimal(value);
}
