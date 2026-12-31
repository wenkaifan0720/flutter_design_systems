# Wheel picker: `AntPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`AntSelect`](select.md) for a list without such an order.
- [`AntRulerPicker`](ruler-picker.md) for a number in a long range.
- [`AntTimePicker`](time-picker.md) for a time of day.

## How it is made

`AntPicker(…)`

- `required List<RawPickerColumn> columns`: The columns.
- `required List<int> selection`: The index of the selected row in each column.
- `required ValueChanged<List<int>>? onChanged`: Called with the new selection when a column stops; null disables it.
- `int visibleItemCount = 7`: How many rows are visible.
- `String? semanticLabel`: The name for a screen reader.
- `bool autofocus = false`: Whether the first column takes the focus when it first appears.

## Choose a day with a wheel

Choose a day in November.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntPicker(
            semanticLabel: 'Day in November',
            columns: [
              AntPickerColumn(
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
