# Date range picker in Ledger

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/ledger.md) for a single day.
- [Month picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/month-picker/ledger.md) for a single month, quarter, year or week.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/ledger.md) for a lowest and a highest number.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Book a date range

The Stay row opens a month in a sheet; the month below it is always open.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  LedgerDateRange? stay;

  String bookingSummary(BuildContext context) {
    final start = stay?.start;
    final end = stay?.end;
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
          // The same span on a form's line: a press raises the month in a
          // sheet.
          LedgerDateRangeField(
            labelText: 'Stay',
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            value: stay,
            onChanged: (next) => setState(() => stay = next),
          ),
          const SizedBox(height: 16),
          LedgerDateRangePicker(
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
  const LedgerApp(
    currency: 'USD',
    home: Center(child: BookDates()),
  ),
);
```

## Choose a period by its name

```dart
import 'package:ledger_ui/ledger_ui.dart';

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

  LedgerDateRange? period;

  String shown(BuildContext context) {
    final start = period?.start;
    final end = period?.end;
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
          LedgerDateRangePicker(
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
  const LedgerApp(
    currency: 'USD',
    home: Center(child: NamedRanges()),
  ),
);
```

## Parameters

- `value`: The range; its end is null while only its first day is chosen.
- `firstDate`: The first day that can be chosen.
- `lastDate`: The last day that can be chosen.
- `onChanged`: Called with the range as each of its days is chosen; null disables it.
- `namedRanges`: Ranges to choose by name, such as "Last 7 days".

API: [LedgerDateRangePicker](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerDateRangePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the days are one Tab stop. The arrow keys go by a day or a week, also over the end of a month, and Page Up and Page Down by a month. Enter chooses the first day, then the last.
- **Screen readers.** Each day is read as its whole date, with whether it is chosen.
- **Direction and type.** In right-to-left text the weeks run from the right, and the range with them.
