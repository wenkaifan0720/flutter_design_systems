# Wheel picker: `PixelWheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`PixelSelect`](select.md) for a list without such an order.
- [`PixelRulerPicker`](ruler-picker.md) for a number in a long range.
- [`PixelTimeField`](time-picker.md) for a time of day.

## How it is made

`PixelWheelPicker(…)`

- `required List<RawPickerColumn> columns`: The columns.
- `required List<int> selection`: The index of the chosen value in each column.
- `required ValueChanged<List<int>>? onChanged`: Called with the new indexes; null disables it.
- `String? semanticLabel`: The name for a screen reader.
- `int visibleItemCount = 5`: How many values of a column show at once.

Used with it: [`PixelGapY`](page.md).

## Choose a day with a wheel

Choose a day in November.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          PixelWheelPicker(
            semanticLabel: 'Day in November',
            columns: [
              PixelWheelColumn(
                itemCount: days.length,
                itemLabel: (i) => '${days[i]}',
                semanticLabel: 'Day',
              ),
            ],
            selection: [days.indexOf(day)],
            onChanged: (next) => setState(() => day = days[next.first]),
          ),
          const PixelGapY(6),
          Text('November $day'),
        ],
      ),
    ),
  );
}
```
