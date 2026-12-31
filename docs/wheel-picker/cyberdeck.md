# Wheel picker in Cyberpunk

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/cyberdeck.md) for a list without such an order.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/cyberdeck.md) for a number in a long range.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/cyberdeck.md) for a time of day.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Choose a day with a wheel

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
          CyberdeckWheelPicker(
            semanticLabel: 'Day in November',
            items: [for (final d in days) Text('$d')],
            selectedIndex: days.indexOf(day),
            onChanged: (next) => setState(() => day = days[next]),
          ),
          const SizedBox(height: 12),
          Text('November $day'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: ChooseDay()),
  ),
);
```

## Parameters

- `items`: The rows in their order.
- `selectedIndex`: The index of the chosen row.
- `onChanged`: Called with the index when the wheel stops; null disables it.
- `semanticLabel`: The name for a screen reader.
- `style`: Its style, over `CyberdeckThemeData.wheelPickerStyle` and `CyberdeckThemeData.cardStyle`.

API: [CyberdeckWheelPicker](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckWheelPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Each column is a Tab stop. Up and Down go by a row, Page Up and Page Down by five, and Home and End to the ends. Left and Right go to the next column. In most design systems a letter or a digit goes to the next row that begins with it.
- **Screen readers.** Each column is read with its name and its row, and can be raised and lowered.
- **Direction and type.** The columns run from the reading start.
