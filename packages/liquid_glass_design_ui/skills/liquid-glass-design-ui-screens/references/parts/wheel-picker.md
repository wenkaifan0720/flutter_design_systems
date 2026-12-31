# Wheel picker: `GlassPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`GlassMenuPicker`](select.md) for a list without such an order.
- [`GlassRulerPicker`](ruler-picker.md) for a number in a long range.
- [`GlassDatePicker`](time-picker.md) for a time of day.

## How it is made

`GlassPicker(…)`

- `required List<String> items`: What it offers.
- `required int value`: The index of the chosen item.
- `required ValueChanged<int>? onChanged`: Called with the index of the item the wheel stops at; null: it can't be used.
- `bool looping = false`: Whether the last item is followed by the first again.
- `String? semanticLabel`: The name for a screen reader.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Choose a day with a wheel

Choose a day in November.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
          GlassPicker(
            semanticLabel: 'Day in November',
            items: [for (final day in days) '$day'],
            value: days.indexOf(day),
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
