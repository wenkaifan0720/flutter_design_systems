# Dial picker in Studio

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/studio.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/studio.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/studio.md) for a reading people can’t change.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Set the thermostat

Studio has a knob for this, with values from 0 to 1.

```dart
import 'package:studio_ui/studio_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      StudioKnob(
        // The knob turns through 0 to 1: 10 to 30 °C in half degrees.
        value: (celsius - 10) / 20,
        divisions: 40,
        semanticLabel: 'Thermostat',
        semanticFormatter: (turn) =>
            '${(10 + turn * 20).toStringAsFixed(1)} °C',
        onChanged: (turn) => setState(() => celsius = 10 + turn * 20),
      ),
      Text('Thermostat ${celsius.toStringAsFixed(1)} °C'),
    ],
  );
}

void main() => runApp(
  const StudioApp(
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value`: The value, from 0 to 1.
- `onChanged`: Called as it turns; null disables it.
- `divisions`: How many steps it has; null turns freely.
- `semanticLabel`: The name for a screen reader.
- `semanticFormatter`: The value as a screen reader says it.

API: [StudioKnob](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioKnob-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. The arrow keys go one step, Page Up and Page Down a larger one, and Home and End to the ends.
- **Screen readers.** It is read as a slider, with its name and its value as your app writes it, such as "21.5 °C".
- **Direction and type.** In most design systems the arc runs from the right in right-to-left text. The value in the middle gets smaller where it doesn’t fit.
