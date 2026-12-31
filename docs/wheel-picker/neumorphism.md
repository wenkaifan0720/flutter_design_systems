# Wheel picker in Neumorphism

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/neumorphism.md) for a list without such an order.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/neumorphism.md) for a number in a long range.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/neumorphism.md) for a time of day.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Choose a day with a wheel

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ChooseDay extends StatefulWidget {
  const ChooseDay({super.key});
  @override
  State<ChooseDay> createState() => _ChooseDayState();
}

class _ChooseDayState extends State<ChooseDay> {
  int day = 12;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NeumorphicWheelPicker<int>(
            semanticLabel: 'Day in November',
            items: const [10, 11, 12, 13, 14],
            value: day,
            onChanged: (next) => setState(() => day = next),
          ),
          const SizedBox(height: 12),
          Text('November $day'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: ChooseDay()),
  ),
);
```

## Parameters

- `items`: The values, in order.
- `value`: The chosen one.
- `onChanged`: Called with the value at which the wheel stops; null disables it.

API: [NeumorphicWheelPicker](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicWheelPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Each column is a Tab stop. Up and Down go by a row, Page Up and Page Down by five, and Home and End to the ends. Left and Right go to the next column. In most design systems a letter or a digit goes to the next row that begins with it.
- **Screen readers.** Each column is read with its name and its row, and can be raised and lowered.
- **Direction and type.** The columns run from the reading start.
