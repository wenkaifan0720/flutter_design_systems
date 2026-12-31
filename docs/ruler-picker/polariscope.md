# Ruler picker in Polariscope

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/polariscope.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/polariscope.md) for a number people know and type.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Set your weight

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class SetWeight extends StatefulWidget {
  const SetWeight({super.key});

  @override
  State<SetWeight> createState() => _SetWeightState();
}

class _SetWeightState extends State<SetWeight> {
  double kilograms = 68;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: PolariscopeRulerPicker(
      value: kilograms,
      min: 30,
      max: 150,
      semanticLabel: 'Weight',
      format: (kg, words) => '${words.formatDecimal(kg)} kg',
      onChanged: (next) => setState(() => kilograms = next),
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value`: The value, between `min` and `max`.
- `onChanged`: Called with the new value while it changes; null disables it.
- `min`: The lowest value.
- `max`: The highest value.
- `step`: How much one step changes the value.
- `majorEvery`: How many steps are between two numbers on the ruler.
- `format`: Writes a value, such as "62.5 kg", also for a screen reader; the number when null.
- `semanticLabel`: The name for a screen reader.
- `onChangeStart`: Called with the value when the user starts to change it.
- `onChangeEnd`: Called with the value when the user is done.

API: [PolariscopeRulerPicker](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. The arrow keys go one step, Page Up and Page Down to the next long mark, and Home and End to the ends.
- **Screen readers.** It is read as a slider, with its name and its value as your app writes it, such as "68 kg".
- **Direction and type.** In right-to-left text the values run from the right. The labels and the value grow with larger text.
