# Date range picker in Mac OS 9

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/mac_os_9.md) for a single day.
- [Month picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/mac_os_9.md) for a single month, quarter, year or week.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/mac_os_9.md) for a lowest and a highest number.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Book a date range

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  MacOs9DateRange? stay;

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
          MacOs9DateRangePicker(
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
  const MacOs9App(
    home: Center(child: BookDates()),
  ),
);
```

## Choose a period by its name

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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

  MacOs9DateRange? period;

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
          MacOs9DateRangePicker(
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
  const MacOs9App(
    home: Center(child: NamedRanges()),
  ),
);
```

## Parameters

- `value`: The range; null for none.
- `onChanged`: Called with the new range once it has both dates; null disables the field.
- `firstDate`: The first date that can be chosen.
- `lastDate`: The last date that can be chosen.
- `namedRanges`: Ranges that the user chooses by their name, such as the last 7 days.
- `currentDate`: The day that is marked as today; null for the device's date.
- `selectableDayPredicate`: Whether a day can be chosen in the calendar; null for every day.
- `labelText`: The label before it.
- `helperText`: What helps to fill it in, in small letters under the field.
- `errorText`: What is wrong with the range, in red under the field.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.

API: [MacOs9DateRangePicker](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9DateRangePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the days are one Tab stop. The arrow keys go by a day or a week, also over the end of a month, and Page Up and Page Down by a month. Enter chooses the first day, then the last.
- **Screen readers.** Each day is read as its whole date, with whether it is chosen.
- **Direction and type.** In right-to-left text the weeks run from the right, and the range with them.
