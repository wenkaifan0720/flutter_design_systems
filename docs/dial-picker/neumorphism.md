# Dial picker in Neumorphism

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/neumorphism.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/neumorphism.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/neumorphism.md) for a reading people can’t change.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Set the thermostat

Neumorphism's dial is its knob: a value from 0 to 1, turned by a press, a drag or the arrows.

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

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.
