# Date range picker in Neumorphism

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/neumorphism.md) for a single day.
- [Month picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/neumorphism.md) for a single month, quarter, year or week.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/neumorphism.md) for a lowest and a highest number.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Book a date range

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  final stay = RawCalendarController(
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2026, 12, 31),
    currentDate: DateTime(2026, 11, 12),
    mode: RawCalendarMode.range,
  );
  @override
  void dispose() {
    stay.dispose();
    super.dispose();
  }

  String bookingSummary(BuildContext context) {
    final start = stay.selectedRange?.start;
    final end = stay.selectedRange?.end;
    if (start == null) return 'Choose an arrival date';
    final dates = RawWidgetsLocalizations.of(context);
    if (end == null) return 'Arrival: ${dates.formatMediumDate(start)}';
    return 'Stay: ${dates.formatMediumDate(start)} – ${dates.formatMediumDate(end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NeumorphicDateRangePicker(controller: stay),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: stay,
            builder: (context, _) => Text(bookingSummary(context)),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: BookDates()),
  ),
);
```

## Choose a period by its name

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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

  final period = RawCalendarController(
    firstDate: DateTime(2025),
    lastDate: today,
    currentDate: today,
    mode: RawCalendarMode.range,
  );
  @override
  void dispose() {
    period.dispose();
    super.dispose();
  }

  String shown(BuildContext context) {
    final start = period.selectedRange?.start;
    final end = period.selectedRange?.end;
    if (start == null || end == null) return 'Choose a period';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Shown: ${dates.formatMediumDate(start)} – ${dates.formatMediumDate(end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 720),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NeumorphicDateRangePicker(controller: period, namedRanges: ranges),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: period,
            builder: (context, _) => Text(shown(context)),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: NamedRanges()),
  ),
);
```

## Parameters

- `controller`: Holds the chosen range, the month and the limits.
- `namedRanges`: Ranges to choose by name, such as "Last 7 days", beside the calendar or in a row above it.

API: [NeumorphicDateRangePicker](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicDateRangePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the days are one Tab stop. The arrow keys go by a day or a week, also over the end of a month, and Page Up and Page Down by a month. Enter chooses the first day, then the last.
- **Screen readers.** Each day is read as its whole date, with whether it is chosen.
- **Direction and type.** In right-to-left text the weeks run from the right, and the range with them.
