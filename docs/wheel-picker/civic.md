# Wheel picker in Civic

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/civic.md) for a list without such an order.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/civic.md) for a number in a long range.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/civic.md) for a time of day.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Choose a day with a wheel

Tab reaches the wheel; the up and down arrows turn it a row.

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

void main() => runApp(
  const CivicApp(
    home: Center(child: ChooseDay()),
  ),
);
```

## Parameters

- `columns`: The columns for a selection.
- `selection`: The index of the selected row in each column.
- `onChanged`: Called with the new selection when the columns stop; null disables it.
- `labelText`: The label.
- `visibleItemCount`: How many rows are visible.

API: [CivicWheelPicker](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicWheelPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Each column is a Tab stop. Up and Down go by a row, Page Up and Page Down by five, and Home and End to the ends. A letter or a digit goes to the next row that begins with it, and Left and Right go to the next column.
- **Screen readers.** Each column is read with its name and its row, and can be raised and lowered.
- **Direction and type.** The columns run from the reading start.
