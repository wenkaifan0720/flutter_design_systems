# Date range picker in Civic

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/civic.md) for a single day.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/civic.md) for a lowest and a highest number.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Book a date range

Each date is typed as day, month and year; Choose dates opens a calendar to pick both ends.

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

Each date is typed as day, month and year; Choose dates opens a calendar to pick both ends.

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

- `value`: The range chosen, from and to.
- `onChanged`: Receives the range typed or chosen.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `labelText`: Asks for the range.
- `startLabel`: Names the first date’s boxes.
- `endLabel`: Names the last date’s boxes.
- `namedRanges`: Ranges to choose by their names, such as “Last 7 days”.

API: [CivicDateRangePicker](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicDateRangePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the calendar or its opener. Use the day controls to choose both endpoints, confirming the choice when the look offers a confirmation action.
- **Screen readers.** Inspect the day labels and the selected range. The booking summary prints both ends once the selection is complete.
- **Direction and type.** Try the month controls in RTL. At phone width and larger text, scroll within the example to reach the whole grid.
