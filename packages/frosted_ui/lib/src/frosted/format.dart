import 'dart:ui' show Locale;

import 'package:ui_core/ui_core.dart' show upperCaseFor;

/// The look's own English display formats: the money, days, clock times and
/// counts its parts print, in the shapes the look writes them
/// ("−$1,326.44", "Mon, Oct 26", "8:12 AM", "In 4 days"). Their words and
/// digits are English only, so since 1.0.0 the main library leaves them out:
/// the parts library carries them for a copied part that prints through them,
/// and an app formats through `RawWidgetsLocalizations` (`formatMediumDate`,
/// `formatDecimal`, `formatTimeOfDay` and the rest).
///
/// Amounts use US dollars and comma grouping. Relative dates use the
/// reference day supplied by the caller.
abstract final class FrostedFormat {
  /// The true minus (U+2212) every negative amount carries.
  static const String minus = '−';

  static const List<String> _monthNames = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  /// An amount in the three parts a hung figure prints: its [sign] (the
  /// true minus for a negative; "+" for a positive only with `sign: true`;
  /// else none), its whole dollars with thousands commas and its two cents:
  /// `moneyParts(-1326.44)` is `(sign: '−', whole: '1,326', cents: '44')`.
  static ({String sign, String whole, String cents}) moneyParts(
    num amount, {
    bool sign = false,
  }) {
    final cents = (amount.abs() * 100).round();
    return (
      sign: _signOf(amount, sign),
      whole: _grouped(cents ~/ 100),
      cents: (cents % 100).toString().padLeft(2, '0'),
    );
  }

  /// An amount as a line of words prints it: "$6,248.30", "−$1,326.44",
  /// "+$3,412.50" with `sign: true`; `cents: false` rounds to whole dollars
  /// (rounding a half dollar to the nearest even dollar): "$2,700".
  static String money(num amount, {bool cents = true, bool sign = false}) {
    final lead = _signOf(amount, sign);
    if (!cents) return '$lead\$${_grouped(wholeDollars(amount))}';
    final parts = moneyParts(amount);
    return '$lead\$${parts.whole}.${parts.cents}';
  }

  /// The whole dollars of [amount]'s size, rounded half to even: 2.50 is 2,
  /// 3.50 is 4.
  static int wholeDollars(num amount) {
    final cents = (amount.abs() * 100).round();
    final dollars = cents ~/ 100;
    final rest = cents % 100;
    return rest > 50 || (rest == 50 && dollars.isOdd) ? dollars + 1 : dollars;
  }

  static String _signOf(num amount, bool sign) {
    if ((amount.abs() * 100).round() == 0) return '';
    if (amount < 0) return minus;
    return sign ? '+' : '';
  }

  /// A record's day against [now]: "Today", "Yesterday", else "Mon, Oct 26"
  /// (with its year when it is not [now]'s).
  static String day(DateTime d, {required DateTime now}) {
    final days = _days(d, now);
    if (days == 0) return 'Today';
    if (days == -1) return 'Yesterday';
    final s = '${weekday(d)}, ${month(d, short: true)} ${d.day}';
    return d.year == now.year ? s : '$s, ${d.year}';
  }

  /// A day as a date: "Nov 1"; with [weekday], "Sun, Nov 1"; with [year],
  /// "Nov 1, 2026".
  static String date(DateTime d, {bool weekday = false, bool year = false}) {
    var s = '${month(d, short: true)} ${d.day}';
    if (weekday) s = '${FrostedFormat.weekday(d)}, $s';
    return year ? '$s, ${d.year}' : s;
  }

  /// A day in full: "Wednesday, October 28, 2026".
  static String longDate(DateTime d) =>
      '${weekday(d, short: false)}, ${month(d)} ${d.day}, ${d.year}';

  /// The month: "October", or "Oct" with `short: true`; with [year],
  /// "October 2026".
  static String month(DateTime d, {bool short = false, bool year = false}) {
    final name = _monthNames[d.month - 1];
    final word = short ? name.substring(0, 3) : name;
    return year ? '$word ${d.year}' : word;
  }

  /// "Wed", or "Wednesday" with `short: false`.
  static String weekday(DateTime d, {bool short = true}) {
    final name = _weekdays[d.weekday - 1];
    return short ? name.substring(0, 3) : name;
  }

  /// The clock on its twelve-hour surface: "8:12 AM", no leading zero.
  ///
  /// English words in Western digits, as all of [FrostedFormat]; a time in
  /// the app's language and digits is `RawWidgetsLocalizations`'
  /// `formatTimeOfDay`, or `formatHour` and `formatMinute` for its parts.
  static String time(DateTime d) {
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${d.hour < 12 ? 'AM' : 'PM'}';
  }

  /// Whole calendar days from [now] to [d]: 4 for a bill due on the 1st when
  /// it is the 28th.
  static int daysUntil(DateTime d, {required DateTime now}) => _days(d, now);

  /// When [d] comes against [now]: "Today", "Tomorrow", "In 4 days".
  static String inDays(DateTime d, {required DateTime now}) {
    final n = _days(d, now);
    if (n == 0) return 'Today';
    if (n == 1) return 'Tomorrow';
    return 'In $n days';
  }

  /// Home's greeting for [first] at [now]: "Good morning, Maren" before
  /// noon, "Good afternoon" before five, "Good evening" after.
  static String greeting(String first, {required DateTime now}) {
    final part = now.hour < 12
        ? 'morning'
        : now.hour < 17
        ? 'afternoon'
        : 'evening';
    return 'Good $part, $first';
  }

  /// The moment under Home's greeting: "Wed, Oct 28 · 7:42 PM".
  static String nowLabel(DateTime now) =>
      '${date(now, weekday: true)} · ${time(now)}';

  /// A monogram's letters: the first letters of a name's first two words,
  /// or the first two of a one-word name: "Blue Fern Café" is "BF",
  /// "Cloudbox" is "CL".
  ///
  /// Capitals are [locale]'s ([upperCaseFor]).
  static String initials(String name, {Locale? locale}) {
    final words = name
        .replaceAll('&', ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && _alnum.hasMatch(w[0]))
        .toList();
    if (words.isEmpty) return '';
    if (words.length > 1) {
      return upperCaseFor(words[0][0], locale) +
          upperCaseFor(words[1][0], locale);
    }
    final w = words.first;
    return upperCaseFor(w.substring(0, w.length < 2 ? w.length : 2), locale);
  }

  static final RegExp _alnum = RegExp(r'[\p{L}\p{N}]', unicode: true);

  /// A share as a whole percent, rounded half to even: `percent(2840, 4000)`
  /// is 71.
  static int percent(num part, num whole) {
    final v = 100 * part / whole;
    final floor = v.floor();
    final rest = v - floor;
    if (rest > 0.5 || (rest == 0.5 && floor.isOdd)) return floor + 1;
    return floor;
  }

  /// A count with thousands separators: `14880` is "14,880".
  static String count(int value) =>
      '${value < 0 ? '-' : ''}${_grouped(value.abs())}';

  /// A count with its noun: `1 bill`, `3 bills`, with [many] for an
  /// irregular plural.
  static String plural(int n, String one, [String? many]) =>
      '${count(n)} ${n == 1 ? one : (many ?? '${one}s')}';

  /// Calendar days between [now] and [d], counted on UTC dates: two local
  /// midnights across a daylight-saving change are 23 or 25 hours apart.
  static int _days(DateTime d, DateTime now) => DateTime.utc(
    d.year,
    d.month,
    d.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  /// Thousands separators, built by hand because frosted_ui doesn't
  /// depend on intl.
  static String _grouped(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var index = 0; index < digits.length; index += 1) {
      final fromEnd = digits.length - index;
      if (index > 0 && fromEnd % 3 == 0) buffer.write(',');
      buffer.write(digits[index]);
    }
    return buffer.toString();
  }
}
