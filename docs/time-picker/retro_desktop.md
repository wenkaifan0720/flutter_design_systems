# Time picker in Retro Desktop

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/retro_desktop.md) for a time on a certain day.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/retro_desktop.md) for a length of time, such as 45 minutes.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Set a reminder time

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const RetroDesktopTime(9, 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RetroDesktopTimeField(
              labelText: 'Reminder',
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
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: SetReminder()),
  ),
);
```

## Parameters

- `value`: Hour and minute of the reminder.
- `onChanged`: Receives the time chosen in the clock dialog; null turns the field off.
- `labelText`: The label above the field, and its spoken name.
- `use24Hour`: Whether the field and its dialog run to 24 hours; null follows the device.

API: [RetroDesktopTimeField](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopTimeField-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the hour or minute control and change its value. Use any confirmation action offered by the picker to apply the new time.
- **Screen readers.** Inspect the names of the hour and minute controls and read the reminder’s time below them.
- **Direction and type.** In RTL, check the order of the controls and read the time as a single value. Scroll the page when larger type needs more height.
