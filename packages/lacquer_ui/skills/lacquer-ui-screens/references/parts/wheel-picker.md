# Wheel picker: `LacquerWheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`LacquerSelect`](select.md) for a list without such an order.
- [`LacquerRulerPicker`](ruler-picker.md) for a number in a long range.
- [`LacquerTimePicker`](time-picker.md) for a time of day.

## How it is made

`LacquerWheelPicker<T>(…)`

- `required List<T> items`: What it offers.
- `required T value`: The chosen one.
- `required ValueChanged<T>? onChanged`: Called with the new item; null disables it.
- `required String Function(T) labelOf`: The text of an item.
- `String? semanticLabel`: The name for a screen reader.
- `int visibleRows = 5`: How many rows are shown.
- `double width = 160`: The width.

Has to be true: `visibleRows > 0`.

## Choose a day with a wheel

Choose a day in November.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
          LacquerWheelPicker<int>(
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
