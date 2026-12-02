// The gallery's own figures and day words, in English and US dollars: the
// copy of its demo apps (Home's greeting, a bill's "In 4 days", "Add $110 to
// Lisbon") where no BuildContext is at hand. A part's own figures come from
// LedgerFormat, in the reader's language and the host's currency.

import 'package:ledger_ui/ledger_ui.dart' show LedgerFormat;

/// The gallery's English figures: an amount in US dollars, a day, a due
/// date's distance, a greeting, the masthead's date.
abstract final class KitFormat {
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

  /// An amount in US dollars: "$6,248.30", "−$1,326.44", "+$3,412.50" with
  /// `showSign: true`; `showCents: false` rounds to whole dollars: "$2,700".
  static String money(
    num amount, {
    bool showCents = true,
    bool showSign = false,
  }) {
    final cents = (amount.abs() * 100).round();
    final lead = cents == 0
        ? ''
        : amount < 0
        ? LedgerFormat.minus
        : showSign
        ? '+'
        : '';
    if (!showCents) {
      return '$lead\$${_grouped(LedgerFormat.wholeDollars(amount))}';
    }
    return '$lead\$${_grouped(cents ~/ 100)}.${(cents % 100).toString().padLeft(2, '0')}';
  }

  /// A day as a date: "Nov 1"; with [showWeekday], "Sun, Nov 1"; with
  /// [showYear], "Nov 1, 2026".
  static String date(
    DateTime d, {
    bool showWeekday = false,
    bool showYear = false,
  }) {
    var s = '${month(d, short: true)} ${d.day}';
    if (showWeekday) {
      s = '${weekday(d)}, $s';
    }
    return showYear ? '$s, ${d.year}' : s;
  }

  /// "Wed", or "Wednesday" with `short: false`.
  static String weekday(DateTime d, {bool short = true}) {
    final name = _weekdays[d.weekday - 1];
    return short ? name.substring(0, 3) : name;
  }

  /// "October", or "Oct" with `short: true`.
  static String month(DateTime d, {bool short = false}) {
    final name = _monthNames[d.month - 1];
    return short ? name.substring(0, 3) : name;
  }

  /// The clock on its twelve-hour face: "8:12 AM", no leading zero.
  static String time(DateTime d) {
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${d.hour < 12 ? 'AM' : 'PM'}';
  }

  /// A record's day against [now]: "Today", "Yesterday", else "Mon, Oct 26"
  /// (with its year when it is not [now]'s).
  static String day(DateTime d, {required DateTime now}) {
    final days = daysUntil(d, now: now);
    if (days == 0) return 'Today';
    if (days == -1) return 'Yesterday';
    final s = '${weekday(d)}, ${month(d, short: true)} ${d.day}';
    return d.year == now.year ? s : '$s, ${d.year}';
  }

  /// Whole calendar days from [now] to [d], counted on UTC dates: two local
  /// midnights across a daylight-saving change are 23 or 25 hours apart.
  static int daysUntil(DateTime d, {required DateTime now}) => DateTime.utc(
    d.year,
    d.month,
    d.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  /// When [d] comes against [now]: "Today", "Tomorrow", "In 4 days".
  static String inDays(DateTime d, {required DateTime now}) {
    final n = daysUntil(d, now: now);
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

  /// The masthead's date over a tab's title: "Wednesday, October 28".
  static String today(DateTime now) =>
      '${weekday(now, short: false)}, ${month(now)} ${now.day}';

  /// The moment over Home's greeting: "Wednesday, October 28 · 7:40 PM".
  static String nowLabel(DateTime now) => '${today(now)} · ${time(now)}';

  /// A count with its noun: `1 bill`, `3 bills`, with [many] for an
  /// irregular plural; the count grouped in English ("14,880").
  static String plural(int n, String one, [String? many]) =>
      '${_grouped(n)} ${n == 1 ? one : (many ?? '${one}s')}';

  static String _grouped(int value) {
    final digits = value.abs().toString();
    final buffer = StringBuffer(value < 0 ? '-' : '');
    for (var index = 0; index < digits.length; index += 1) {
      final fromEnd = digits.length - index;
      if (index > 0 && fromEnd % 3 == 0) buffer.write(',');
      buffer.write(digits[index]);
    }
    return buffer.toString();
  }
}
