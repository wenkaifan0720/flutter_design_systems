# Wheel picker: `Fluent2WheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`Fluent2Select`](select.md) for a list without such an order.
- [`Fluent2RulerPicker`](ruler-picker.md) for a number in a long range.
- [`Fluent2TimePicker`](time-picker.md) for a time of day.

## How it is made

`Fluent2WheelPicker<T>(…)`

- `required List<T> items`: The options, in order.
- `required T value`: The selected option.
- `required ValueChanged<T>? onChanged`: Called with the option the wheel stops at; null disables it.
- `required String semanticLabel`: The name for a screen reader.
- `String Function(T)? itemLabel`: Returns the text of an option; its `toString` when null.
- `int rows = 5`: How many options are visible; an odd number, 3 or more.
- `bool looping = false`: Whether the first option follows the last.

Has to be true: `rows % 2 == 1 && rows >= 3`.

## Choose a day with a wheel

Choose a day in November.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2WheelPicker<int>(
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
