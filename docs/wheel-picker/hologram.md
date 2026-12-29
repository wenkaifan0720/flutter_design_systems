# Wheel picker in Hologram

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/hologram.md) for a list without such an order.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/hologram.md) for a number in a long range.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/hologram.md) for a time of day.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Choose a day with a wheel

Up and Down step the column the keys hold, Page Up and Page Down five rows, Home and End go to its first and last; with several columns, Left and Right move between them.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
          HologramWheelPicker(
            semanticLabel: 'Day in November',
            columns: [
              HologramWheelColumn(
                itemCount: days.length,
                itemLabel: (i) => '${days[i]}',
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
  const HologramApp(
    home: Center(child: ChooseDay()),
  ),
);
```

## Parameters

- `columns`: Its columns, each a `HologramWheelColumn`.
- `selection`: The chosen row of each column.
- `onChanged`: Called with the new rows; null turns it off.
- `semanticLabel`: What a screen reader calls it.
- `visibleItemCount`: How many rows show.
- `style`: Overrides, over `HologramThemeData.wheelPickerStyle`, for each state: the field's and the band's light (`sideColor`), the chosen row's words (`foregroundColor`, `textStyle`) and the corners (`borderRadius`).

API: [HologramWheelPicker](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramWheelPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Each column is a Tab stop. Up and Down go by a row, Page Up and Page Down by five, and Home and End to the ends. A letter or a digit goes to the next row that begins with it, and Left and Right go to the next column.
- **Screen readers.** Each column is read with its name and its row, and can be raised and lowered.
- **Direction and type.** The columns run from the reading start.
