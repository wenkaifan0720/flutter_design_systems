# Wheel picker: `HyperWheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`HyperSelect`](select.md) for a list without such an order.
- [`HyperRulerPicker`](ruler-picker.md) for a number in a long range.
- [`HyperTimeField`](time-picker.md) for a time of day.

## How it is made

`HyperWheelPicker(…)`

- `required List<RawPickerColumn> columns`: The wheels.
- `required List<int> selection`: The index of the chosen row of each wheel.
- `required ValueChanged<List<int>>? onChanged`: Called with the chosen rows when a wheel stops; null disables it.
- `String? semanticLabel`: The name for a screen reader.
- `List<String>? headings`: The labels above the wheels, one for each, such as "H" and "M".
- `List<String?>? separators`: What is between two wheels, such as a colon: one less than there are wheels, and null for nothing.
- `int visibleItemCount = 5`: How many rows of a wheel are visible.
- `bool isLarge = false`: Whether the numbers are as large as those of an alarm clock.
- `bool autofocus = false`: Whether the first wheel takes the focus when it first appears.

## Choose a day with a wheel

Choose a day in November. Most design systems show a wheel picker. Ledger uses a date wheel and Appliance uses a knob with stops.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperWheelPicker(
            semanticLabel: 'Day in November',
            columns: [
              HyperWheelColumn(
                itemCount: days.length,
                itemLabel: (i) => '${days[i]}',
                semanticLabel: 'Day',
              ),
            ],
            selection: [days.indexOf(day)],
            onChanged: (next) => setState(() => day = days[next.first]),
          ),
          const SizedBox(height: 12),
          Text('November $day'),
        ],
      ),
    ),
  );
}
```
