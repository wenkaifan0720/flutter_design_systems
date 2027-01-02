# Ruler picker in Mac OS 9

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/mac_os_9.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/mac_os_9.md) for a number people know and type.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Set your weight

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
    child: MacOs9RulerPicker(
      value: kilograms,
      min: 30,
      max: 150,
      semanticLabel: 'Weight',
      format: (kg, words) => '${words.formatFigure(kg)} kg',
      onChanged: (next) => setState(() => kilograms = next),
    ),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value`: The value under the pointer.
- `onChanged`: Called with the new value.
- `min`: The smallest value.
- `max`: The largest value.
- `step`: From one mark to the next.
- `majorEvery`: Every so many marks there is a long one with its figure.
- `format`: The text for a value; null for its figure.
- `semanticLabel`: What is chosen, for screen readers.
- `onChangeStart`: Called when the user starts to drag.
- `onChangeEnd`: Called when the user lets go.

API: [MacOs9RulerPicker](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9RulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. The arrow keys go one step, Page Up and Page Down to the next long mark, and Home and End to the ends.
- **Screen readers.** It is read as a slider, with its name and its value as your app writes it, such as "68 kg".
- **Direction and type.** In right-to-left text the values run from the right. The labels and the value grow with larger text.
