# Time picker in IBM Carbon

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [Time range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/carbon.md) for a start and an end.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/carbon.md) for a time on a certain day.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/carbon.md) for a length of time, such as 45 minutes.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Set a reminder time

```dart
import 'package:carbon_ui/carbon_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  CarbonTime? reminder = const CarbonTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CarbonTimeField(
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
  const CarbonApp(
    home: Center(child: SetReminder()),
  ),
);
```

## Parameters

- `value`: The time; null while the field is empty.
- `onChanged`: Called with the new time; null disables it.
- `labelText`: The label above it.
- `label`: The label above it, in place of `labelText`.
- `helperText`: The help text under it.
- `helper`: The help text under it, in place of `helperText`.
- `errorText`: The error text under it.
- `error`: The error text under it, in place of `errorText`.
- `alwaysUse24HourFormat`: Whether it shows 24 hours instead of AM and PM; null follows the platform.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `style`: Its style, over `CarbonThemeData.timeFieldStyle` and `CarbonThemeData.textFieldStyle`, as `CarbonTextField.style`.

API: [CarbonTimeField](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTimeField-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems each part of the time in a field is a Tab stop: type its digits, or step it with Up and Down. On a wheel or a dial the arrow keys move it.
- **Screen readers.** The hour and the minutes are read with their names and values.
- **Direction and type.** The clock has 12 or 24 hours, as the reader’s device or language has it.
