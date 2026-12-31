# Ruler picker in Fluent

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/fluent2.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/fluent2.md) for a number people know and type.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Set your weight

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SetWeight extends StatefulWidget {
  const SetWeight({super.key});

  @override
  State<SetWeight> createState() => _SetWeightState();
}

class _SetWeightState extends State<SetWeight> {
  double _kg = 68;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Fluent2RulerPicker(
      value: _kg,
      min: 30,
      max: 200,
      semanticLabel: 'Weight',
      format: (kg, words) => '${words.formatDecimal(kg)} kg',
      onChanged: (kg) => setState(() => _kg = kg),
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value`: The current value.
- `onChanged`: Called with the new value while it changes; null disables it.
- `min`: The lowest value.
- `max`: The highest value.
- `step`: The distance between two values it can take, one for each line of the scale.
- `majorEvery`: How many steps there are from one long line to the next.
- `format`: Writes a value as text, such as "68 kg"; the plain number when null.
- `semanticLabel`: What the value is, for a screen reader.

API: [Fluent2RulerPicker](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2RulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. The arrow keys go one step, Page Up and Page Down to the next long mark, and Home and End to the ends.
- **Screen readers.** It is read as a slider, with its name and its value as your app writes it, such as "68 kg".
- **Direction and type.** In right-to-left text the values run from the right. The labels and the value grow with larger text.
