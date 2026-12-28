# Time picker in WeUI

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/weui.md) for a time on a certain day.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/weui.md) for a length of time, such as 45 minutes.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Set a reminder time

```dart
import 'package:we_design_ui/we_design_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  WeTimeOfDay? reminder = const WeTimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WeTimeField(
          labelText: 'Reminder',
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
  const WeApp(
    home: Center(child: SetReminder()),
  ),
);
```

## Parameters

- `value`: The time; null while the field is not filled.
- `onChanged`: Called with the time once it is whole, or null when a part is taken away; null turns the field off.
- `labelText`: Its name, before what is in it.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `showSeconds`: Whether it has seconds.
- `alwaysUse24HourFormat`: Whether the hours go to 24; as the device has it when null.
- `semanticLabel`: Its name for a screen reader, where no `labelText` shows one.
- `required`: Whether it has to be filled in.

API: [WeTimeField](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeTimeField-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the hour or minute control and change its value. Use any confirmation action offered by the picker to apply the new time.
- **Screen readers.** Inspect the names of the hour and minute controls and read the reminder’s time below them.
- **Direction and type.** In RTL, check the order of the controls and read the time as a single value. Scroll the page when larger type needs more height.
