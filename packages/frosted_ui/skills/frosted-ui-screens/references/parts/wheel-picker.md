# Wheel picker: `FrostedWheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`FrostedSelect`](select.md) for a list without such an order.
- [`FrostedRulerPicker`](ruler-picker.md) for a number in a long range.
- [`FrostedTimePicker`](time-picker.md) for a time of day.

## How it is made

`FrostedWheelPicker<T>(…)`

- `required List<FrostedSelectOption<T>> options`: Days available in order.
- `required T value`: Currently selected day.
- `required String semanticLabel`: Names the wheel.
- `ValueChanged<T>? onChanged`: Receives the day at the selected stop.
- `bool looping = false`: Whether the last row runs on into the first.
- `double? width`: The wheel's width; null fills what it is given.

## Its pieces

`FrostedSelectOption<T>(value, label, …)`

- `T value`: What choosing it hands to `FrostedSelect.onChanged`.
- `Widget label`: Its text, in the well once chosen and in the menu.
- `Widget? note`: A quiet note at the end of its menu row.
- `bool enabled = true`: Whether it can be chosen; a disabled one stands faded in the menu.

## Choose a day with a wheel

Choose a day in November. Most looks show a wheel picker. Ledger uses a date wheel and Appliance uses a knob with stops.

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
