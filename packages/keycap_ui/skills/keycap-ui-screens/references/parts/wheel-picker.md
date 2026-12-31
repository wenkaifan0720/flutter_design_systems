# Wheel picker: `KeycapWheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`KeycapSelect`](select.md) for a list without such an order.
- [`KeycapRulerPicker`](ruler-picker.md) for a number in a long range.
- [`KeycapTimePicker`](time-picker.md) for a time of day.

## How it is made

`KeycapWheelPicker(…)`

- `required List<RawPickerColumn> Function(List<int>) columns`: Returns the columns.
- `required List<int> selection`: The index of the chosen row in each column.
- `required ValueChanged<List<int>>? onChanged`: Called with the new `selection`; null disables it.
- `int visibleItemCount = 5`: How many rows show.
- `String? semanticLabel`: The name for a screen reader.
- `Widget? separator`: A widget between the columns, such as a colon between hours and minutes.
- `int? separatedColumns`: How many of the first columns have the `separator` between them; null is all.

## Its pieces

`RawPickerColumn(…)`: A column of a `RawPicker`: its rows, and which of them can be selected.

- `required int itemCount`: The number of rows.
- `required String Function(int) itemLabel`: The name of a row, for a screen reader and for typing.
- `String? semanticLabel`: The column's name for a screen reader, such as "Month".
- `int minIndex = 0`: The first row that can be selected.
- `int? maxIndex`: The last row that can be selected; null is the last row of the column.
- `bool Function(int)? isItemEnabled`: Whether a row between `minIndex` and `maxIndex` can be selected; null allows all.
- `bool looping = false`: Whether the rows start again after the last one, as for minutes.

Has to be true: `itemCount > 0`; `minIndex >= 0 && minIndex < itemCount`; `maxIndex == null || (maxIndex >= minIndex && maxIndex < itemCount)`.

## Choose a day with a wheel

Choose a day in November.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapWheelPicker(
            semanticLabel: 'Day in November',
            columns: (_) => [
              RawPickerColumn(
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
