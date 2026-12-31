# Wheel picker in Ant Design

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/ant.md) for a list without such an order.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/ant.md) for a number in a long range.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/ant.md) for a time of day.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Choose a day with a wheel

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

void main() => runApp(
  const AntApp(
    home: Center(child: ChooseDay()),
  ),
);
```

## Parameters

- `columns`: The columns.
- `selection`: The index of the selected row in each column.
- `onChanged`: Called with the new selection when a column stops; null disables it.
- `visibleItemCount`: How many rows are visible.
- `semanticLabel`: The name for a screen reader.

API: [AntPicker](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntPicker-class.html)

## Parameters of showAntPicker

- `context`: A context inside the app, below its navigator.
- `columns`: The columns to choose from.
- `selection`: The row that is selected in each column at first.
- `title`: The title, between Cancel and OK.

API: [showAntPicker](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/showAntPicker.html)

## Shared behaviour

- **Keyboard and focus.** Each column is a Tab stop. Up and Down go by a row, Page Up and Page Down by five, and Home and End to the ends. Left and Right go to the next column. In most design systems a letter or a digit goes to the next row that begins with it.
- **Screen readers.** Each column is read with its name and its row, and can be raised and lowered.
- **Direction and type.** The columns run from the reading start.
