# Wheel picker in Appliance

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/appliance.md) for a list without such an order.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/appliance.md) for a number in a long range.
- [Time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/appliance.md) for a time of day.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Choose a day with a wheel

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceKnob<int>(
            semanticLabel: 'Day in November',
            options: const [
              ApplianceKnobOption(value: 10, label: Text('10')),
              ApplianceKnobOption(value: 11, label: Text('11')),
              ApplianceKnobOption(value: 12, label: Text('12')),
              ApplianceKnobOption(value: 13, label: Text('13')),
              ApplianceKnobOption(value: 14, label: Text('14')),
            ],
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
  const ApplianceApp(
    home: Center(child: ChooseDay()),
  ),
);
```

## Parameters

- `options`: The options, in the order of the clock.
- `value`: The value of the chosen option.
- `onChanged`: Called with the value the user chose; null disables it.

API: [ApplianceKnob](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceKnob-class.html)

## Shared behaviour

- **Keyboard and focus.** Each column is a Tab stop. Up and Down go by a row, Page Up and Page Down by five, and Home and End to the ends. Left and Right go to the next column. In most design systems a letter or a digit goes to the next row that begins with it.
- **Screen readers.** Each column is read with its name and its row, and can be raised and lowered.
- **Direction and type.** The columns run from the reading start.
