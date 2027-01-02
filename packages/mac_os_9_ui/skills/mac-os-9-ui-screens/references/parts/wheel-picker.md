# Wheel picker: `MacOs9WheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`MacOs9Select`](select.md) for a list without such an order.
- [`MacOs9RulerPicker`](ruler-picker.md) for a number in a long range.
- [`MacOs9TimeField`](time-picker.md) for a time of day.

## How it is made

`MacOs9WheelPicker(…)`

- `required List<RawPickerColumn> columns`: What can be chosen.
- `required List<int> selection`: The index of the chosen row in each column.
- `required ValueChanged<List<int>>? onChanged`: Called with the new `selection`.
- `String? semanticLabel`: What is chosen, for screen readers.
- `int visibleItemCount = 5`: How many rows are seen, an odd number.
- `bool autofocus = false`: Whether the first wheel takes the focus when it appears.

## Choose a day with a wheel

Choose a day in November.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9WheelPicker(
            semanticLabel: 'Day in November',
            columns: [
              MacOs9WheelColumn(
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
