# Time picker in Streamline

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/streamline.md) for a time on a certain day.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/streamline.md) for a length of time, such as 45 minutes.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Set a reminder time

```dart
import 'package:streamline_ui/streamline_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  StreamlineTimeOfDay? reminder = const StreamlineTimeOfDay(
    hour: 9,
    minute: 30,
  );

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StreamlineTimeField(
          label: 'Reminder',
          value: reminder,
          onChanged: (next) => setState(() => reminder = next),
        ),
        const SizedBox(height: 12),
        Text(
          reminder == null
              ? 'Set a time'
              : "Reminder: ${reminder!.hour.toString().padLeft(2, '0')}:${reminder!.minute.toString().padLeft(2, '0')}",
        ),
      ],
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: SetReminder()),
  ),
);
```

## Parameters

- `value`: The chosen time.
- `onChanged`: Called with the time chosen; null turns it off.
- `label`: The words above the window.
- `hintText`: Shown while no time is chosen.
- `helperText`: Help below the window.
- `errorText`: An error below the window, in place of `helperText`.
- `minuteStep`: The minutes between two rows of the minutes' drum; it divides 60.
- `alwaysUse24HourFormat`: Whether it keeps a 24-hour clock; the system's choice when null.
- `focusNode`: The focus node.

API: [StreamlineTimePicker](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the hour or minute control and change its value. Use any confirmation action offered by the picker to apply the new time.
- **Screen readers.** Inspect the names of the hour and minute controls and read the reminder’s time below them.
- **Direction and type.** In RTL, check the order of the controls and read the time as a single value. Scroll the page when larger type needs more height.
