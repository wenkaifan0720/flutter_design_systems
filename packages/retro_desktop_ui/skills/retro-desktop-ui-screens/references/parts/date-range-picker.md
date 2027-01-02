# Date range picker: `RetroDesktopDateRangePicker`

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [`RetroDesktopDatePicker`](date-picker.md) for a single day.
- [`RetroDesktopDateField`](month-picker.md) for a single month, quarter, year or week.
- [`RetroDesktopRangeSlider`](range-slider.md) for a lowest and a highest number.

## How it is made

`RetroDesktopDateRangePicker(…)`

- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `RawDateRange? value`: The days that are chosen at first.
- `ValueChanged<RawDateRange?>? onChanged`: Called when the chosen days change; null disables it.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `DateTime? initialMonth`: The month that is shown first.
- `DateTime? currentDate`: The day that is marked as today; null takes the device's date.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen: days, or whole weeks, months, quarters or years.
- `int? firstWeekday`: The first day of the week, such as `DateTime.monday`; null follows the language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges with a name, such as "Last 7 days", to choose beside the calendar.
- `String? errorText`: The error text under it.

## Its pieces

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

`RawDateRange(start, end)`: A range of days from `start` to `end`, both included.

- `DateTime start`: The first day.
- `DateTime? end`: The last day; null while only the start is selected.

`RawNamedDateRange(label, rangeOf)`: A range of days with a name, such as "Last 7 days", for `RawNamedDateRanges`.

- `String label`: The name.
- `RawDateRange Function(DateTime, int) rangeOf`: Returns the days, from today and the first day of the week (`DateTime.monday` to `DateTime.sunday`).

`RawNamedDateRange.today(…)`: Today. Without `rangeOf`.

`RawNamedDateRange.yesterday(…)`: Yesterday. Without `rangeOf`.

`RawNamedDateRange.lastDays(…)`: The last `days` days, including today. Also takes `int days`. Without `rangeOf`. Has to be true: `days > 0`.

`RawNamedDateRange.thisWeek(…)`: This whole week. Without `rangeOf`.

`RawNamedDateRange.lastWeek(…)`: The whole week before this one. Without `rangeOf`.

`RawNamedDateRange.thisMonth(…)`: This whole month. Without `rangeOf`.

`RawNamedDateRange.lastMonth(…)`: The whole month before this one. Without `rangeOf`.

`RawNamedDateRange.thisQuarter(…)`: This whole quarter, such as January to March. Without `rangeOf`.

`RawNamedDateRange.lastQuarter(…)`: The whole quarter before this one. Without `rangeOf`.

`RawNamedDateRange.thisYear(…)`: This whole year. Without `rangeOf`.

`RawNamedDateRange.lastYear(…)`: The whole year before this one. Without `rangeOf`.

`RetroDesktopDateRangeField(…)`: A field for a first and a last day.

- `required RawDateRange? value`: The chosen days; null or a range without an end shows `hintText`.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `ValueChanged<RawDateRange>? onChanged`: Called with the chosen days; null disables it.
- `DateTime? currentDate`: The day that is marked as today; null takes the device's date.
- `RawCalendarUnit unit = RawCalendarUnit.day`: What is chosen: days, or whole weeks, months, quarters or years.
- `int? firstWeekday`: The first day of the week, such as `DateTime.monday`; null follows the language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it in the calendar.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges with a name, such as "Last 7 days", to choose beside the calendar.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? hintText`: Shown while no days are chosen; null says "Select range" in the app's language.
- `Widget? hint`: A widget in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it, in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `String? semanticLabel`: The name for a screen reader, for a field without a `labelText`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`RetroDesktopSurface`](page.md).

## Book a date range

Choose the first and last days of a stay. Try another pair to replace the original booking.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class BookDates extends StatefulWidget {
  const BookDates({super.key});
  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  RawDateRange? stay;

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The same span in a field: a press opens the range picker in
            // a dialog.
            RetroDesktopDateRangeField(
              labelText: 'Dates of stay',
              firstDate: DateTime(2026, 11),
              lastDate: DateTime(2026, 12, 31),
              currentDate: DateTime(2026, 11, 12),
              value: stay,
              onChanged: (next) => setState(() => stay = next),
            ),
            const SizedBox(height: 16),
            RetroDesktopDateRangePicker(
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
    ),
  );
}
```

## Choose a period by its name

A report asks for the same few periods again and again. Press Last 7 days: both days are chosen at once. Choose other days by hand, and no name is marked. In a narrow window the names stand in a row over the days.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RetroDesktopDateRangePicker(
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
    ),
  );
}
```
