# Ruler picker in Streamline

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/streamline.md) for a short range, or a rough value.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/streamline.md) for a number people know and type.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Set your weight

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
    child: StreamlineRulerPicker(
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
  const StreamlineApp(
    home: Center(child: SetWeight()),
  ),
);
```

## Parameters

- `value`: The value under the needle.
- `onChanged`: Called with each new value; null disables it.
- `min`: The least value.
- `max`: The largest value.
- `step`: The distance between two values it can have, from `min` on.
- `majorEvery`: How many steps there are from one long mark with a number to the next.
- `format`: Writes a value for the ruler, for the box above it and for a screen reader.
- `semanticLabel`: The name for a screen reader.
- `onChangeStart`: Called when a drag or a key begins to change the value.
- `onChangeEnd`: Called when the ruler has come to rest.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.

API: [StreamlineRulerPicker](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineRulerPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The picker is one Tab stop. Arrow keys move one step, Page Up and Page Down a major step, Home and End to the ends; the scale glides to the new value.
- **Screen readers.** The picker is a slider: its name, its value as the page writes it, such as "68 kg", and increase and decrease actions.
- **Direction and type.** In right-to-left text the values grow to the left. At 200% text the labels and the value grow. Under Reduce Motion the scale moves without overshoot.
