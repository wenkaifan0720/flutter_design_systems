# Date range picker: `FrostedDateRangePicker`

A date range picker takes a first and a last day.

**Use it** for a stay, a holiday or any other days in a row.

**Use instead:**

- [`FrostedDatePicker`](date-picker.md) for a single day.
- [`FrostedRangeSlider`](range-slider.md) for a lowest and a highest number.

## How it is made

`FrostedDateRangePicker(…)`

- `required DateTime firstDate`: First available day.
- `required DateTime lastDate`: Last available day.
- `RawDateRange? value`: Selected arrival and departure dates.
- `ValueChanged<RawDateRange>? onChanged`: Receives the chosen interval.
- `DateTime? currentDate`: Today (the clock's, when null).
- `int months = 2`: How many months stand side by side (one on a narrow page).
- `String? errorText`: What is wrong with the dates chosen, said and drawn under it in the over text colour; null when nothing is.

Used with it: [`FrostedDateRangeField`](rows-and-forms.md).

## Book a date range

Choose the first and last days of a stay. Try another pair to replace the original booking.

```dart
import 'package:frosted_ui/frosted_ui.dart';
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
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The same span in a field: a press opens the calendar in a card.
          FrostedDateRangeField(
            labelText: 'Stay',
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            value: stay,
            onChanged: (next) => setState(() => stay = next),
          ),
          const SizedBox(height: 16),
          FrostedDateRangePicker(
            months: 1,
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
```
