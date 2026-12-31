# Date-time picker in Adobe Spectrum

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/spectrum.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/spectrum.md) for a time that is the same every day.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Schedule a call

The date and the time are typed in one field. The button at the end opens the calendar, with the time below it.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  var starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SpectrumDatePicker(
      showTime: true,
      labelText: 'Call starts',
      helperText: 'Calls last 30 minutes.',
      value: starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      currentDate: DateTime(2026, 11, 10),
      onChanged: (next) => setState(() => starts = next ?? starts),
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: ScheduleCall()),
  ),
);
```

## Parameters

- `value`: The date; null while it isn't complete.
- `onChanged`: Called with the date when it is complete, and with null when a part of it is deleted; null disables it.
- `firstDate`: The first date that can be chosen.
- `lastDate`: The last date that can be chosen.
- `labelText`: The label.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `currentDate`: The day marked as today; the device's date when null.
- `selectableDayPredicate`: Whether a day can be chosen; all can when null.
- `alwaysUse24HourFormat`: Whether it uses 24 hours; as the device does when null.
- `showTime`: Whether it asks for a time too.

API: [SpectrumDatePicker](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems each part of the date and the time is a Tab stop, and the button of the calendar after them. In the others the field is one stop, and Enter opens the calendar. There the arrow keys go from day to day, and Tab goes on to the time. Escape closes it without a change.
- **Screen readers.** The field is read with its label, and with its value once both the day and the time are there. Each day in the calendar is read as its whole date.
- **Direction and type.** In right-to-left text the calendar runs from the right. The field and the calendar grow with larger text and stay inside the screen.
