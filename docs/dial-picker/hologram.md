# Dial picker in Hologram

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/hologram.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/hologram.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/hologram.md) for a reading people can’t change.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Set the thermostat

The arrow keys step it (Right and Up raise it; Left raises it right to left), Page Up and Page Down move a tenth of its range, Home and End go to its ends.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      HologramDialPicker(
        value: _degrees,
        min: 10,
        max: 30,
        step: 0.5,
        semanticLabel: 'Living room',
        format: (degrees, words) => '${words.formatDecimal(degrees)} °C',
        onChanged: (degrees) => setState(() => _degrees = degrees),
      ),
      const Text('Living room'),
    ],
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value`: The picked value.
- `onChanged`: Called with the value as it moves; null turns it off.
- `min`: The least value.
- `max`: The greatest value.
- `step`: The step it settles on.
- `tickCount`: How many ticks the arc carries.
- `size`: Its width and height at 100% text; it grows with the text.
- `format`: How a value is written; null: the locale's decimal.
- `semanticLabel`: What a screen reader calls it.
- `onChangeStart`: Called when a drag starts.
- `onChangeEnd`: Called when a drag ends.
- `style`: Overrides, over `HologramThemeData.dialPickerStyle`, for each state: the arc's and the knob's light (`sideColor`) and the value (`foregroundColor`, `textStyle`).

API: [HologramDialPicker](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramDialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.
