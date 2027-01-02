# Time picker in Hologram

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [Time range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-range-picker/hologram.md) for a start and an end.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/hologram.md) for a time on a certain day.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/hologram.md) for a length of time, such as 45 minutes.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Set a reminder time

```dart
import 'package:hologram_ui/hologram_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});

  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const HologramTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HologramTimeField(
            labelText: 'Reminder',
            value: reminder,
            onChanged: (next) {
              if (next != null) setState(() => reminder = next);
            },
          ),
          const SizedBox(height: 12),
          // On the same clock as the field.
          Text(
            'Reminder: ${RawWidgetsLocalizations.of(context).formatTimeOfDay(reminder, alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))}',
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: SetReminder()),
  ),
);
```

## Parameters

- `value`: The time; null for an empty field.
- `onChanged`: Called with the new time; null disables the field.
- `labelText`: The label above it.
- `helperText`: The help text under it.
- `errorText`: The error text under it, shown instead of `helperText`.
- `required`: Whether it has to be filled in.
- `alwaysUse24HourFormat`: Whether it has 24 hours; null follows the platform.
- `semanticLabel`: The name for a screen reader, for a field without a label.
- `style`: Its style, over `HologramThemeData.timeFieldStyle`.

API: [HologramTimeField](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramTimeField-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems each part of the time in a field is a Tab stop: type its digits, or step it with Up and Down. On a wheel or a dial the arrow keys move it.
- **Screen readers.** The hour and the minutes are read with their names and values.
- **Direction and type.** The clock has 12 or 24 hours, as the reader’s device or language has it.
