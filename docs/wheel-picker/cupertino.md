# Wheel picker in Cupertino (Flutter)

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/cupertino.md) for a list without such an order.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/cupertino.md) for a number in a long range.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/cupertino.md) for a time of day.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Choose a day with a wheel

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

class ChooseDay extends StatefulWidget {
  const ChooseDay({super.key});
  @override
  State<ChooseDay> createState() => _ChooseDayState();
}

class _ChooseDayState extends State<ChooseDay> {
  int day = 12;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 280,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 150,
          child: CupertinoPicker(
            itemExtent: 32,
            scrollController: FixedExtentScrollController(initialItem: day - 1),
            onSelectedItemChanged: (index) => setState(() => day = index + 1),
            children: [
              for (var date = 1; date <= 30; date++)
                Center(child: Text('November $date')),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text('November $day'),
      ],
    ),
  );
}

void main() => runApp(
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: ChooseDay())),
  ),
);
```

## Parameters

- `children`: The rows of the wheel.
- `itemExtent`: The height of each row.
- `onSelectedItemChanged`: Called with the index of the row that settles in the middle.
- `scrollController`: A FixedExtentScrollController that sets the first row shown.
- `looping`: Whether the wheel wraps from the last row to the first.
- `useMagnifier`: Whether the middle row is drawn larger.

API: [CupertinoPicker](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Each column is a Tab stop. Up and Down go by a row, Page Up and Page Down by five, and Home and End to the ends. Left and Right go to the next column. In most design systems a letter or a digit goes to the next row that begins with it.
- **Screen readers.** Each column is read with its name and its row, and can be raised and lowered.
- **Direction and type.** The columns run from the reading start.
