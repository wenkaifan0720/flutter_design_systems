# Wheel picker in Liquid Glass

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/liquid_glass.md) for a list without such an order.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/liquid_glass.md) for a number in a long range.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/liquid_glass.md) for a time of day.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose a day with a wheel

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
          GlassPicker(
            semanticLabel: 'Day in November',
            items: [for (final day in days) '$day'],
            value: days.indexOf(day),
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
  const GlassApp(
    home: Center(child: ChooseDay()),
  ),
);
```

## Parameters

- `items`: What it offers.
- `value`: The index of the chosen item.
- `onChanged`: Called with the index of the item the wheel comes to rest on; null: it can't be used (it looks the same, as Apple's does, but takes no touch or key and a screen reader hears it as not enabled).
- `looping`: Whether the last item is followed by the first again.
- `semanticLabel`: What a screen reader calls it.

API: [GlassPicker](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Each column is a Tab stop. Up and Down go by a row, Page Up and Page Down by five, and Home and End to the ends. A letter or a digit goes to the next row that begins with it, and Left and Right go to the next column.
- **Screen readers.** Each column is read with its name and its row, and can be raised and lowered.
- **Direction and type.** The columns run from the reading start.
