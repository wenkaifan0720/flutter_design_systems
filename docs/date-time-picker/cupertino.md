# Date-time picker in Cupertino (Flutter)

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [Date picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/cupertino.md) when the time doesn’t matter.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/cupertino.md) for a time that is the same every day.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Schedule a call

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});
  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  var starts = DateTime(2026, 11, 12, 9);

  void showPicker() => showCupertinoModalPopup<void>(
    context: context,
    builder: (context) => Container(
      height: 216,
      padding: const EdgeInsets.only(top: 6),
      color: CupertinoColors.systemBackground.resolveFrom(context),
      child: SafeArea(
        top: false,
        child: CupertinoDatePicker(
          mode: CupertinoDatePickerMode.dateAndTime,
          initialDateTime: starts,
          minimumDate: DateTime(2026, 11),
          maximumDate: DateTime(2026, 12, 31, 23, 59),
          minuteInterval: 15,
          onDateTimeChanged: (next) => setState(() => starts = next),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final words = CupertinoLocalizations.of(context);
    final hour = starts.hour % 12 == 0 ? 12 : starts.hour % 12;
    final minute = starts.minute.toString().padLeft(2, '0');
    final half = starts.hour < 12
        ? words.anteMeridiemAbbreviation
        : words.postMeridiemAbbreviation;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CupertinoButton(
          onPressed: showPicker,
          child: const Text('Schedule call'),
        ),
        const SizedBox(height: 12),
        Text(
          'Call starts: ${words.datePickerMonth(starts.month)} ${starts.day}, $hour:$minute $half',
        ),
      ],
    );
  }
}

void main() => runApp(
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: ScheduleCall())),
  ),
);
```

## Parameters

- `mode`: CupertinoDatePickerMode.dateAndTime: the day and the time on one set of wheels.
- `initialDateTime`: The day and time shown when the wheels are first built.
- `onDateTimeChanged`: Called with the day and time as the wheels settle.
- `minimumDate`: The earliest day and time that can be chosen.
- `minuteInterval`: The step of the minutes wheel.
- `use24hFormat`: Whether the hours run to 23 rather than 12 with AM and PM.

API: [CupertinoDatePicker](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoDatePicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves through the field's segments, then to the calendar button. In the calendar, arrow keys move the day and Enter picks it; Tab reaches the time, then Cancel and OK. Enter in the time saves the choice; Escape cancels.
- **Screen readers.** The field reads its label and its value once both the day and the time are complete. The calendar is a dialog; each day reads its date.
- **Direction and type.** In right-to-left text the field's segments and the calendar's days run from the right. At 200% text the field and the calendar grow and stay inside the screen.
