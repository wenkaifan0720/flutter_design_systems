# Time picker in Material 3 Expressive

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/material_expressive.md) for a time on a certain day.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/material_expressive.md) for a length of time, such as 45 minutes.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Set a reminder time

Tab to the mode toggle and switch to text entry to type the hour and minute.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  final reminder = ExpressiveTimePickerController(hour: 9, minute: 30);
  var mode = ExpressiveTimePickerMode.dial;

  @override
  void dispose() {
    reminder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExpressiveTimePickerModeToggle(
            mode: mode,
            onChanged: (next) => setState(() => mode = next),
          ),
          if (mode == ExpressiveTimePickerMode.input)
            ExpressiveTimeInput(controller: reminder)
          else
            ExpressiveTimePicker(controller: reminder),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: reminder,
            builder: (context, _) => Text(
              "Reminder: ${reminder.hour.toString().padLeft(2, '0')}:${reminder.minute.toString().padLeft(2, '0')}",
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: SetReminder()),
  ),
);
```

## Parameters

- `controller`: Holds the selected hour and minute.
- `layout`: Chooses the dial layout.

API: [ExpressiveTimePicker](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveTimePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the hour or minute control and change its value. Use any confirmation action offered by the picker to apply the new time.
- **Screen readers.** Inspect the names of the hour and minute controls and read the reminder’s time below them.
- **Direction and type.** In RTL, check the order of the controls and read the time as a single value. Scroll the page when larger type needs more height.
