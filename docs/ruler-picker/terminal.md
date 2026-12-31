# Ruler picker in Terminal

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/terminal.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/terminal.md) for a number people know and type.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Set your weight

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
    child: TermRulerPicker(
      value: kilograms,
      min: 30,
      max: 150,
      label: 'Weight',
      valueFormat: const RawChartValueFormat(suffix: ' kg'),
      onChanged: (next) => setState(() => kilograms = next),
    ),
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value`: The value.
- `onChanged`: Called with the new value at every step; null disables it.
- `min`: The least value.
- `max`: The greatest value.
- `step`: The distance from one value to the next.
- `majorEvery`: How many steps there are between two numbers of the scale.
- `label`: The label above the value.
- `valueFormat`: How numbers are written, with their unit; null writes them in the app's language.

API: [TermRulerPicker](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. Arrow keys move one step, Page Up and Page Down a major step, Home and End to the ends; the scale glides to the new value.
- **Screen readers.** The picker is a slider: its name, its value as the page writes it, such as "68 kg", and increase and decrease actions.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the labels and the value grow. Under Reduce Motion the scale moves without overshoot.
