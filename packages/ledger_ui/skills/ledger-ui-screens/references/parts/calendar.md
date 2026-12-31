# Inline calendar: `LedgerDatePicker`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`LedgerDateField`](date-picker.md) for a date in a form.

## How it is made

`LedgerDatePicker(…)`

- `required DateTime? value`: The day and the time; null for none yet.
- `required ValueChanged<DateTime>? onChanged`: Called with the new value; null disables it.
- `String? labelText`: The label, and the title of the sheet; null takes `LedgerLocalizations.date`.
- `LedgerDatePickerMode mode = LedgerDatePickerMode.date`: Whether it picks a day, a time or both.
- `LedgerDatePickerPresentation presentation = LedgerDatePickerPresentation.compact`: Its form.
- `DateTime? firstDate`: The first day that can be chosen.
- `DateTime? lastDate`: The last day that can be chosen.
- `DateTime? currentDate`: The day marked as today; null marks none.
- `bool use24hFormat = false`: Whether to use the 24-hour clock where the app's language doesn't.
- `VoidCallback? onClear`: Called when the date is cleared; null shows no button for it.
- `String? errorText`: The error text under it.

## Its pieces

`LedgerDatePickerMode`: `date`, `time`, `dateAndTime`

`LedgerDatePickerPresentation`: `compact`, `inline`, `wheel`

## Choose a day on the calendar

Choose a day in November, then go to December and choose another. The date below the calendar changes with it.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class PickDay extends StatefulWidget {
  const PickDay({super.key});
  @override
  State<PickDay> createState() => _PickDayState();
}

class _PickDayState extends State<PickDay> {
  var day = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LedgerDatePicker(
            presentation: LedgerDatePickerPresentation.inline,
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            value: day,
            onChanged: (next) => setState(() => day = next),
          ),
          const SizedBox(height: 12),
          Text(
            'Selected: ${RawWidgetsLocalizations.of(context).formatMediumDate(day)}',
          ),
        ],
      ),
    ),
  );
}
```
