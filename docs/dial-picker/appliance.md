# Dial picker in Appliance

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/appliance.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/appliance.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/appliance.md) for a reading people can’t change.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Set the thermostat

```dart
import 'package:appliance_ui/appliance_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => ApplianceDialPicker(
    value: _degrees,
    min: 10,
    max: 30,
    step: 0.5,
    label: 'Living room',
    format: (degrees, words) => '${words.formatDecimal(degrees)} °C',
    onChanged: (degrees) => setState(() => _degrees = degrees),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value, onChanged`: The value the dial points at: 21 °C. A press or a drag points it at the pointer; null turns it off.
- `min, max, step`: The scale round the arc: 10 to 30 °C by half degrees.
- `pageStep`: Page Up and Page Down's change; null: a tenth of the range.
- `format`: How the value is written in the middle, at the arc's ends and to a screen reader: '21.5 °C'.
- `label`: What it sets, under the value: Living room. A screen reader hears it as the name unless semanticLabel is given.
- `size`: The dial's width and height. A thermostat's dial: the slider's slot bent round, lit to a round moulded cap whose index line points at the middle.

API: [ApplianceDialPicker](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceDialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.
