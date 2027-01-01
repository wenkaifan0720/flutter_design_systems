# Time picker: `LedgerDatePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`LedgerTimeRangePicker`](time-range-picker.md) for a start and an end.
- [`LedgerDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`LedgerStepper`](number-field.md) for a length of time, such as 45 minutes.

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
- `RawCalendarUnit calendarUnit = RawCalendarUnit.day`: What is chosen: a day, or a whole week, month, quarter or year.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null uses that of the user's language.
- `bool? showWeekNumbers`: Whether the number of each week is beside it.
- `bool use24hFormat = false`: Whether to use the 24-hour clock where the app's language doesn't.
- `VoidCallback? onClear`: Called when the date is cleared; null shows no button for it.
- `String? errorText`: The error text under it.

Wheels and times are for days.

## Its pieces

`LedgerDatePickerMode`: `date`, `time`, `dateAndTime`

`LedgerDatePickerPresentation`: `compact`, `inline`, `wheel`

`RawCalendarUnit`: `day`, `week`, `month`, `quarter`, `year`

## Set a reminder time

Move the reminder from 09:30 to another time.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = DateTime(2026, 11, 12, 9, 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LedgerDatePicker(
            labelText: 'Reminder',
            mode: LedgerDatePickerMode.time,
            value: reminder,
            onChanged: (next) => setState(() => reminder = next),
          ),
          const SizedBox(height: 12),
          Text(
            "Reminder: ${reminder.hour.toString().padLeft(2, '0')}:${reminder.minute.toString().padLeft(2, '0')}",
          ),
        ],
      ),
    ),
  );
}
```
