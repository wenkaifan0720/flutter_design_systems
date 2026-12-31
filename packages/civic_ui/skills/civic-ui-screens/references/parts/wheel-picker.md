# Wheel picker: `CivicWheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`CivicSelect`](select.md) for a list without such an order.
- [`CivicRulerPicker`](ruler-picker.md) for a number in a long range.
- [`CivicTimeInput`](time-picker.md) for a time of day.

## How it is made

`CivicWheelPicker(…)`

- `required List<RawPickerColumn> Function(List<int>) columns`: The columns for a selection.
- `required List<int> selection`: The index of the selected row in each column.
- `required ValueChanged<List<int>>? onChanged`: Called with the new selection when the columns stop; null disables it.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label.
- `String? errorText`: The error text; null when there is no error.
- `int visibleItemCount = 5`: How many rows are visible.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `visibleItemCount > 0 && visibleItemCount % 2 == 1`.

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
import 'package:civic_ui/civic_ui.dart';

class ChooseDay extends StatefulWidget {
  const ChooseDay({super.key});
  @override
  State<ChooseDay> createState() => _ChooseDayState();
}

class _ChooseDayState extends State<ChooseDay> {
  int day = 12;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        CivicWheelPicker(
          visibleItemCount: 3,
          labelText: 'Day',
          columns: (_) => [
            RawPickerColumn(
              semanticLabel: 'Day in November',
              itemCount: 30,
              itemLabel: (index) => '${index + 1} November',
            ),
          ],
          selection: [day - 1],
          onChanged: (next) => setState(() => day = next.first + 1),
        ),
        Text('November $day'),
      ],
    ),
  );
}
```
