# Wheel picker: `CyberdeckWheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`CyberdeckSelect`](select.md) for a list without such an order.
- [`CyberdeckRulerPicker`](ruler-picker.md) for a number in a long range.
- [`CyberdeckTimePicker`](time-picker.md) for a time of day.

## How it is made

`CyberdeckWheelPicker(…)`

- `required List<Widget> items`: The rows in their order.
- `required int selectedIndex`: The index of the chosen row.
- `required ValueChanged<int>? onChanged`: Called with the index when the wheel stops; null disables it.
- `String? semanticLabel`: The name for a screen reader.

## Choose a day with a wheel

Choose a day in November.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ChooseDay extends StatefulWidget {
  const ChooseDay({super.key});
  @override
  State<ChooseDay> createState() => _ChooseDayState();
}

class _ChooseDayState extends State<ChooseDay> {
  static const days = [10, 11, 12, 13, 14];
  int day = 12;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CyberdeckWheelPicker(
            semanticLabel: 'Day in November',
            items: [for (final d in days) Text('$d')],
            selectedIndex: days.indexOf(day),
            onChanged: (next) => setState(() => day = days[next]),
          ),
          const SizedBox(height: 12),
          Text('November $day'),
        ],
      ),
    ),
  );
}
```
