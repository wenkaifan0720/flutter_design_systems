# Date range picker in Retro Desktop

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/retro_desktop.md) for a single day.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/retro_desktop.md) for a lowest and a highest number.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Book a date range

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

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
              value: stay,
              onChanged: (next) => setState(() => stay = next),
            ),
            const SizedBox(height: 16),
            RetroDesktopDateRangePicker(
              labelText: 'Stay',
              firstDate: DateTime(2026, 11),
              lastDate: DateTime(2026, 12, 31),
              initialMonth: DateTime(2026, 11, 12),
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

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: BookDates()),
  ),
);
```

## Choose a period by its name

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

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

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: NamedRanges()),
  ),
);
```

## Parameters

- `value`: Selected arrival and departure dates.
- `firstDate`: First available day.
- `lastDate`: Last available day.
- `onChanged`: Receives the chosen interval.
- `namedRanges`: Ranges to choose by their names, such as “Last 7 days”.

API: [RetroDesktopDateRangePicker](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopDateRangePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the calendar or its opener. Use the day controls to choose both endpoints, confirming the choice when the look offers a confirmation action.
- **Screen readers.** Inspect the day labels and the selected range. The booking summary prints both ends once the selection is complete.
- **Direction and type.** Try the month controls in RTL. At phone width and larger text, scroll within the example to reach the whole grid.
