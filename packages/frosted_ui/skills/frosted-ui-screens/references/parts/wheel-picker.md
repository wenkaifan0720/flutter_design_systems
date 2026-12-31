# Wheel picker: `FrostedWheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`FrostedSelect`](select.md) for a list without such an order.
- [`FrostedRulerPicker`](ruler-picker.md) for a number in a long range.
- [`FrostedTimePicker`](time-picker.md) for a time of day.

## How it is made

`FrostedWheelPicker<T>(…)`

- `required List<FrostedSelectOption<T>> options`: The options.
- `required T value`: The selected value.
- `required String semanticLabel`: Its name for a screen reader.
- `ValueChanged<T>? onChanged`: Called with the value at which the wheel stops; null disables it.
- `bool looping = false`: Whether the first option follows the last.
- `double? width`: Its width; null uses the whole width.

## Its pieces

`FrostedSelectOption<T>(value, label, …)`: An option of a `FrostedSelect`.

- `T value`: The value that it stands for.
- `Widget label`: Its label.
- `Widget? note`: The text at the end of its row.
- `bool enabled = true`: Whether it can be selected.

## Choose a day with a wheel

Choose a day in November.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedWheelPicker<int>(
            semanticLabel: 'Day in November',
            options: const [
              FrostedSelectOption(10, Text('10')),
              FrostedSelectOption(11, Text('11')),
              FrostedSelectOption(12, Text('12')),
              FrostedSelectOption(13, Text('13')),
              FrostedSelectOption(14, Text('14')),
            ],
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
