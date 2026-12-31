# Wheel picker: `ClayWheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`ClaySelect`](select.md) for a list without such an order.
- [`ClayRulerPicker`](ruler-picker.md) for a number in a long range.
- [`ClayTimePicker`](time-picker.md) for a time of day.

## How it is made

`ClayWheelPicker<T>(…)`

- `required List<T> items`: The values, in order.
- `required T value`: The chosen one.
- `required ValueChanged<T>? onChanged`: Called with the value at which the wheel stops; null disables it.
- `required String Function(T) labelOf`: The text of a value.
- `String? semanticLabel`: The name for a screen reader.
- `int visibleRows = 5`: How many rows show.
- `double width = 160`: The width.

## Choose a day with a wheel

Choose a day in November.

```dart
import 'package:clay_ui/clay_ui.dart';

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
          ClayWheelPicker<int>(
            semanticLabel: 'Day in November',
            items: const [10, 11, 12, 13, 14],
            value: day,
            onChanged: (next) => setState(() => day = next),
            labelOf: (day) => '$day',
          ),
          const SizedBox(height: 12),
          Text('November $day'),
        ],
      ),
    ),
  );
}
```
