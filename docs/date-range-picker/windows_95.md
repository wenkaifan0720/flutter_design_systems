# Date range picker in Windows 95

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/windows_95.md) for a single day.
- [Month picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/windows_95.md) for a single month, quarter, year or week.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/windows_95.md) for a lowest and a highest number.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Book a date range

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  Win95DateRange? stay;

  String bookingSummary(BuildContext context) {
    final range = stay;
    if (range == null) return 'Choose an arrival date';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Stay: ${dates.formatMediumDate(range.start)} – ${dates.formatMediumDate(range.end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Win95DateRangePicker(
            labelText: 'Stay',
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            value: stay,
            onChanged: (next) => setState(() => stay = next),
          ),
          const SizedBox(height: 12),
          Text(bookingSummary(context)),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: BookDates()),
  ),
);
```

## Choose a period by its name

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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

  Win95DateRange? period;

  String shown(BuildContext context) {
    final range = period;
    if (range == null) return 'Choose a period';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Shown: ${dates.formatMediumDate(range.start)} – ${dates.formatMediumDate(range.end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Win95DateRangePicker(
            labelText: 'Period',
            firstDate: DateTime(2025),
            lastDate: today,
            currentDate: today,
            value: period,
            namedRanges: ranges,
            onChanged: (next) => setState(() => period = next),
          ),
          const SizedBox(height: 12),
          Text(shown(context)),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: NamedRanges()),
  ),
);
```

## Parameters

- `value`: The days; null for none.
- `onChanged`: Called with the new days; null disables the field.
- `unit`: As `Win95Calendar.unit`.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `namedRanges`: As `Win95Calendar.namedRanges`.
- `currentDate`: The day with a red ring in the calendar; null for the device's date.
- `firstWeekday`: As `Win95Calendar.firstWeekday`.
- `showWeekNumbers`: As `Win95Calendar.showWeekNumbers`.
- `selectableDayPredicate`: Whether a day can be chosen in the calendar; null allows all.
- `labelText`: The label above it.
- `helperText`: A hint below it.
- `errorText`: What is wrong, below it in the place of `helperText`.
- `semanticLabel`: The name for a screen reader, if it has no label.

API: [Win95DateRangePicker](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95DateRangePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the days are one Tab stop. The arrow keys go by a day or a week, also over the end of a month, and Page Up and Page Down by a month. Enter chooses the first day, then the last.
- **Screen readers.** Each day is read as its whole date, with whether it is chosen.
- **Direction and type.** In right-to-left text the weeks run from the right, and the range with them.
