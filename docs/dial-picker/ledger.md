# Dial picker in Ledger

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/ledger.md) where a flat, wide control fits better.
- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/ledger.md) for a number people know and type.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/ledger.md) for a reading people can’t change.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Set the thermostat

```dart
import 'package:ledger_ui/ledger_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => LedgerDialPicker(
    value: celsius,
    min: 10,
    max: 30,
    step: .5,
    label: 'Thermostat',
    valueFormat: const RawChartValueFormat(suffix: ' °C', fractionDigits: 1),
    onChanged: (next) => setState(() => celsius = next),
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: SetTemperature()),
  ),
);
```

## Parameters

- `value`: The temperature: 21.
- `onChanged`: Called as a press, a drag or a key moves it.
- `min, max`: The dial's ends: 10 and 30 °C.
- `step`: The step it snaps to: half a degree.
- `pageStep`: The step of Page Up and Page Down.
- `label`: Its name, under the value: Thermostat.
- `valueFormat`: How the value is written: suffix ' °C', one decimal.
- `size`: The dial's width.
- `dial`: A value picked on a printed instrument dial, a fine-ruled scale round two thirds of a turn with its figures inside the rules, a band hatched from the least value to the picked one and a hairline needle; the value stands in the scale's open foot, a double rule under it while the keyboard's focus is on it. It grows with the text.

API: [LedgerDialPicker](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerDialPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** The dial is one Tab stop. Arrow keys move one step, Page Up and Page Down a larger step, Home and End to the ends.
- **Screen readers.** The dial is a slider: its name, its value as the page writes it, such as "21.5 °C", and increase and decrease actions.
- **Direction and type.** In right-to-left text the arc turns the other way, rising from the right. At 200% text the value in the middle scales down to fit.
