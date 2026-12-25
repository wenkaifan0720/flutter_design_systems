# Time picker in Hologram

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker/hologram.md) for a time on a certain day.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/hologram.md) for a length of time, such as 45 minutes.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Set a reminder time

Up and Down step the segment the keys are on, Left and Right move to the segment beside it, and typing figures fills it and moves on.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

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

- `value`: The time, a `HologramTime`; null is empty.
- `onChanged`: Called with the new time; null turns it off.
- `labelText`: What it asks for, over it.
- `helperText`: Help under it.
- `errorText`: What is wrong, under it, in place of `helperText`.
- `required`: Whether a time is required: a star after the label, and said.
- `alwaysUse24HourFormat`: Whether the clock runs to 24; null follows the platform.
- `semanticLabel`: What a screen reader calls it when there is no `labelText`.
- `style`: Overrides, over `HologramThemeData.timeFieldStyle`: the light (`sideColor`), the figures (`foregroundColor`, `textStyle`), the room and height (`padding`, `minimumSize`) and the corners (`borderRadius`).

API: [HologramTimeField](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramTimeField-class.html)

## Shared behaviour

- **Keyboard and focus.** Focus the hour or minute control and change its value. Use any confirmation action offered by the picker to apply the new time.
- **Screen readers.** Inspect the names of the hour and minute controls and read the reminder’s time below them.
- **Direction and type.** In RTL, check the order of the controls and read the time as a single value. Scroll the page when larger type needs more height.
