# Time picker in IBM Carbon

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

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

- `value`: The time; null is empty.
- `onChanged`: Called with the new time; null turns it off.
- `labelText`: The label above it.
- `label`: What the field is, drawn over it in place of `labelText`.
- `helperText`: Help under it.
- `helper`: Help under it, in place of `helperText`.
- `errorText`: What is wrong, under it.
- `error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `alwaysUse24HourFormat`: Whether the clock runs to 24; null follows the platform.
- `semanticLabel`: What a screen reader calls it when there is no `labelText`.
- `style`: Overrides, over `CarbonThemeData.timeFieldStyle` (then `CarbonThemeData.textFieldStyle`), for its state: the box's fill, overlay, line, outline, shadows, padding and size, as `CarbonTextField.style` reads them; the figures (`RawStyle.foregroundColor`, `RawStyle.textStyle`) and the overlay on the segment the keys are on (`RawStyle.overlayColor`, focused); the clock icon (`RawStyle.iconColor`, `RawStyle.iconSize`).

API: [CarbonTimeField](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTimeField-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the hour or minute control and change its value. Use any confirmation action offered by the picker to apply the new time.
- **Screen readers.** Inspect the names of the hour and minute controls and read the reminder’s time below them.
- **Direction and type.** In RTL, check the order of the controls and read the time as a single value. Scroll the page when larger type needs more height.
