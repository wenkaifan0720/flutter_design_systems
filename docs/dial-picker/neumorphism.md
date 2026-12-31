# Dial picker in Neumorphism

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/neumorphism.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/neumorphism.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/neumorphism.md) for a reading people can’t change.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Set the thermostat

Neumorphism has a knob for this, with values from 0 to 1.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicKnob(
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
  const NeumorphicApp(
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value`: The value, from 0 to 1.
- `onChanged`: Called when it is turned; null only shows the value.
- `divisions`: The number of steps; null turns it in hundredths.
- `semanticLabel`: The name for a screen reader.
- `semanticFormatter`: Writes a value for a screen reader; null reads a percentage.

API: [NeumorphicKnob](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicKnob-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. The arrow keys go one step, Page Up and Page Down a larger one, and Home and End to the ends.
- **Screen readers.** It is read as a slider, with its name and its value as your app writes it, such as "21.5 °C".
- **Direction and type.** In most design systems the arc runs from the right in right-to-left text. The value in the middle gets smaller where it doesn’t fit.
