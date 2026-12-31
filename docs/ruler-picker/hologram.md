# Ruler picker in Hologram

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/hologram.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/hologram.md) for a number people know and type.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Set your weight

The arrow keys step it (Right and Up raise it; Left raises it right to left), Page Up and Page Down move a long tick, Home and End go to its ends.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
    child: HologramRulerPicker(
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
  const HologramApp(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value`: The value.
- `onChanged`: Called with the value while it moves; null disables it.
- `min`: The smallest value.
- `max`: The largest value.
- `step`: The distance between two lines.
- `majorEvery`: The number of steps between two long lines.
- `format`: The text for a value; null uses the number format of the user's language.
- `semanticLabel`: The name for a screen reader.
- `onChangeStart`: Called when a drag starts.
- `onChangeEnd`: Called when a drag ends.
- `style`: Its style, over `HologramThemeData.rulerPickerStyle`.

API: [HologramRulerPicker](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. Arrow keys move one step, Page Up and Page Down a major step, Home and End to the ends; the scale glides to the new value.
- **Screen readers.** The picker is a slider: its name, its value as the page writes it, such as "68 kg", and increase and decrease actions.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the labels and the value grow. Under Reduce Motion the scale moves without overshoot.
