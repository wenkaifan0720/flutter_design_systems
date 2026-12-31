# Wheel picker: `NeumorphicWheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`NeumorphicSelect`](select.md) for a list without such an order.
- [`NeumorphicRulerPicker`](ruler-picker.md) for a number in a long range.
- [`NeumorphicTimePicker`](time-picker.md) for a time of day.

## How it is made

`NeumorphicWheelPicker<T>(…)`

- `required List<T> items`: The values, in order.
- `required T value`: The chosen one.
- `required ValueChanged<T>? onChanged`: Called with the value at which the wheel stops; null disables it.
- `required String semanticLabel`: The name for a screen reader.
- `String Function(T)? displayStringForOption`: The text of a value; null uses its `toString`.
- `int rows = 5`: How many rows show.
- `bool looping = false`: Whether the first row follows the last one again.
- `double? width`: The width; null fills the available width.

Has to be true: `(width ?? 1) > 0`; `rows >= 3 && rows % 2 == 1`.

## Choose a day with a wheel

Choose a day in November.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ChooseDay extends StatefulWidget {
  const ChooseDay({super.key});
  @override
  State<ChooseDay> createState() => _ChooseDayState();
}

class _ChooseDayState extends State<ChooseDay> {
  int day = 12;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NeumorphicWheelPicker<int>(
            semanticLabel: 'Day in November',
            items: const [10, 11, 12, 13, 14],
            value: day,
            onChanged: (next) => setState(() => day = next),
          ),
          const SizedBox(height: 12),
          Text('November $day'),
        ],
      ),
    ),
  );
}
```
