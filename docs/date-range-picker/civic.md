# Date range picker in Civic

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/civic.md) for a single day.
- [Month picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/civic.md) for a single month, quarter, year or week.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/civic.md) for a lowest and a highest number.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Book a date range

Each date is typed as day, month and year; Choose dates opens a calendar for both.

```dart
import 'package:civic_ui/civic_ui.dart';

const _months = [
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

String _date(DateTime day) =>
    '${day.day} ${_months[day.month - 1]} ${day.year}';

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  RawDateRange? stay;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicDateRangePicker(
        labelText: 'When is your stay?',
        value: stay,
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        currentDate: DateTime(2026, 11, 12),
        onChanged: (range) => setState(() => stay = range),
      ),
      Text(switch (stay) {
        null => 'No dates chosen',
        RawDateRange(:final start, end: null) => 'From ${_date(start)}',
        RawDateRange(:final start, :final end?) =>
          'From ${_date(start)} to ${_date(end)}',
      }),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: BookDates()),
  ),
);
```

## Choose a period by its name

Each date is typed as day, month and year; Choose dates opens a calendar for both.

```dart
import 'package:civic_ui/civic_ui.dart';

const _months = [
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

String _date(DateTime day) =>
    '${day.day} ${_months[day.month - 1]} ${day.year}';

class NamedRanges extends StatefulWidget {
  const NamedRanges({super.key});
  @override
  State<NamedRanges> createState() => _NamedRangesState();
}

class _NamedRangesState extends State<NamedRanges> {
  // A set day for this page; an app has DateTime.now().
  static final today = DateTime(2026, 11, 12);
  static final ranges = [
    const RawNamedDateRange.today('Today'),
    RawNamedDateRange.lastDays(7, 'Last 7 days'),
    RawNamedDateRange.lastDays(30, 'Last 30 days'),
    const RawNamedDateRange.thisMonth('This month'),
    const RawNamedDateRange.lastMonth('Last month'),
  ];

  RawDateRange? period;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicDateRangePicker(
        labelText: 'Which days should the report cover?',
        value: period,
        firstDate: DateTime(2025),
        lastDate: today,
        currentDate: today,
        namedRanges: ranges,
        onChanged: (range) => setState(() => period = range),
      ),
      Text(switch (period) {
        null => 'No dates chosen',
        RawDateRange(:final start, end: null) => 'From ${_date(start)}',
        RawDateRange(:final start, :final end?) =>
          'From ${_date(start)} to ${_date(end)}',
      }),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: NamedRanges()),
  ),
);
```

## Parameters

- `value`: The range; null for none.
- `onChanged`: Called with the range when both dates are complete, and with null when one of them is deleted.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `labelText`: The label.
- `startLabel`: The label of the first date; "From" in the app's language when null.
- `endLabel`: The label of the second date; "To" in the app's language when null.
- `namedRanges`: Ranges to choose by name, such as "Last 7 days", beside or above the calendar.

API: [CivicDateRangePicker](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicDateRangePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the days are one Tab stop. The arrow keys go by a day or a week, also over the end of a month, and Page Up and Page Down by a month. Enter chooses the first day, then the last.
- **Screen readers.** Each day is read as its whole date, with whether it is chosen.
- **Direction and type.** In right-to-left text the weeks run from the right, and the range with them.
