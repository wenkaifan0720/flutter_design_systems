# Date range picker in Hologram

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/hologram.md) for a single day.
- [Range slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/range-slider/hologram.md) for a lowest and a highest number.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Book a date range

Enter or Space opens the calendar with the keys on its days: the arrows move the day, Page Up and Page Down the month, and Enter picks the first day, then the last. Escape closes it and gives focus back to the field.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

class BookDates extends StatefulWidget {
  const BookDates({super.key});

  @override
  State<BookDates> createState() => _BookDatesState();
}

class _BookDatesState extends State<BookDates> {
  HologramDateRange? stay;

  String bookingSummary(BuildContext context) {
    final stay = this.stay;
    if (stay == null) return 'Choose your arrival and departure';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Stay: ${dates.formatMediumDate(stay.start)} – ${dates.formatMediumDate(stay.end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HologramDateRangePicker(
            labelText: 'Stay',
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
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
  const HologramApp(
    home: Center(child: BookDates()),
  ),
);
```

## Choose a period by its name

Enter or Space opens the calendar with the keys on its days: the arrows move the day, Page Up and Page Down the month, and Enter picks the first day, then the last. Escape closes it and gives focus back to the field.

```dart
import 'package:hologram_ui/hologram_ui.dart';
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

  HologramDateRange? period;

  String shown(BuildContext context) {
    final period = this.period;
    if (period == null) return 'Choose a period';
    final dates = RawWidgetsLocalizations.of(context);
    return 'Shown: ${dates.formatMediumDate(period.start)} – ${dates.formatMediumDate(period.end)}';
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HologramDateRangePicker(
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
  const HologramApp(
    home: Center(child: NamedRanges()),
  ),
);
```

## Parameters

- `value`: The chosen span, a `HologramDateRange`; null shows `hintText`.
- `onChanged`: Called with the span chosen, or null when it is cleared; null turns the field off.
- `firstDate`: The first day it offers.
- `lastDate`: The last day it offers.
- `labelText`: What it asks for, over it.
- `hintText`: Words shown while no span is chosen.
- `helperText`: Help under it.
- `errorText`: What is wrong, under it, in place of `helperText`.
- `required`: Whether a span is required: a star after the label, and said.
- `currentDate`: Today; null: the clock's.
- `clearable`: Whether a Clear key stands under the calendar while a span is chosen.
- `focusNode`: Its focus; null: its own.
- `style`: Overrides for the field, as `HologramDatePicker.style` reads them, over `HologramThemeData.datePickerStyle`.
- `calendarStyle`: Overrides for the calendar it opens, as `HologramCalendar.style` reads them.
- `namedRanges`: Ranges to choose by their names, such as “Last 7 days”.

API: [HologramDateRangePicker](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramDateRangePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the calendar or its opener. Use the day controls to choose both endpoints, confirming the choice when the look offers a confirmation action.
- **Screen readers.** Inspect the day labels and the selected range. The booking summary prints both ends once the selection is complete.
- **Direction and type.** Try the month controls in RTL. At phone width and larger text, scroll within the example to reach the whole grid.
