# Inline calendar: `ComicCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`ComicDatePicker`](date-picker.md) for a date in a form.

## How it is made

`ComicCalendar(…)`

- `required RawCalendarController controller`: The controller, with the month, the chosen days and the limits.
- `ValueChanged<DateTime>? onChanged`: Called with a day when it was pressed; null disables the calendar.
- `int months = 1`: How many months it shows side by side.
- `int? firstWeekday`: The first day of the week, `DateTime.monday` to `DateTime.sunday`; that of the app's language when null.
- `bool? showWeekNumbers`: Whether the number of each week is beside it.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`RawCalendarController(…)`: Holds what a calendar shows and what is selected in it.

- `required DateTime firstDate`: The first day that can be selected.
- `required DateTime lastDate`: The last day that can be selected.
- `RawCalendarUnit unit = RawCalendarUnit.day`: Whether a press selects a day, or a whole week, month, quarter or year.
- `RawCalendarMode mode = RawCalendarMode.single`: What the user can select.
- `DateTime? initialMonth`: The month that is shown at first.
- `DateTime? selectedDate`: The selected day, with `RawCalendarMode.single`; null for none.
- `RawDateRange? selectedRange`: The selected range, with `RawCalendarMode.range`; null for none.
- `Iterable<DateTime> selectedDates = const []`: The selected days in order, with `RawCalendarMode.multiple`.
- `bool Function(DateTime)? selectable`: Which days can be selected, within the limits; null allows all.
- `DateTime? currentDate`: Today.

## Choose a day on the calendar

Choose a day in November, then go to December and choose another. The date below the calendar changes with it.

```dart
import 'package:comic_ui/comic_ui.dart';

class PickDay extends StatefulWidget {
  const PickDay({super.key});
  @override
  State<PickDay> createState() => _PickDayState();
}

class _PickDayState extends State<PickDay> {
  final schedule = RawCalendarController(
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2026, 12, 31),
    currentDate: DateTime(2026, 11, 12),
    selectedDate: DateTime(2026, 11, 12),
  );
  @override
  void dispose() {
    schedule.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ComicCalendar(
            controller: schedule,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Text(
            'Selected: ${RawWidgetsLocalizations.of(context).formatMediumDate(schedule.selectedDate!)}',
          ),
        ],
      ),
    ),
  );
}
```
