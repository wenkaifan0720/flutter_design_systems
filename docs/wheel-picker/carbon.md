# Wheel picker in IBM Carbon

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/carbon.md) for a list without such an order.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/carbon.md) for a number in a long range.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/carbon.md) for a time of day.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Choose a day with a wheel

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          CarbonWheelPicker(
            semanticLabel: 'Day in November',
            columns: [
              CarbonWheelColumn(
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
  const CarbonApp(
    home: Center(child: ChooseDay()),
  ),
);
```

## Parameters

- `columns`: Its columns, for the current `selection`.
- `selection`: The chosen row of each column.
- `onChanged`: Called with the new rows; null turns it off.
- `semanticLabel`: What a screen reader calls it.
- `visibleItemCount`: How many rows show.
- `style`: Overrides, over `CarbonThemeData.wheelPickerStyle`: the chosen row's text (`RawStyle.foregroundColor`, `RawStyle.textStyle`; the others take the style in the muted colour), each row's minimum height (`RawStyle.minimumSize`, 40 of its own), the band's lines (`RawStyle.side`, else `RawStyle.sideColor`, for a column's state: focused), the spring a column settles on (`RawStyle.motion`) and the wheel's size.

API: [CarbonWheelPicker](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonWheelPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Each column is a Tab stop. Up and Down go by a row, Page Up and Page Down by five, and Home and End to the ends. A letter or a digit goes to the next row that begins with it, and Left and Right go to the next column.
- **Screen readers.** Each column is read with its name and its row, and can be raised and lowered.
- **Direction and type.** The columns run from the reading start.
