# Gauge in Hologram

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/hologram.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/hologram.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/hologram.md) for a task that is running.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Check storage use

```dart
import 'package:hologram_ui/hologram_ui.dart';

class CheckStorage extends StatefulWidget {
  const CheckStorage({super.key});

  @override
  State<CheckStorage> createState() => _CheckStorageState();
}

class _CheckStorageState extends State<CheckStorage> {
  double _used = 72;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      HologramGauge(
        value: _used,
        max: 100,
        // Fine below 60 GB, a warning to 85 GB, full above it.
        low: 60,
        high: 85,
        optimum: 0,
        label: 'Storage',
        semanticLabel: 'Storage used',
        valueFormat: const HologramChartValueFormat(suffix: ' GB'),
      ),
      HologramButton(
        onPressed: () => setState(() => _used = _used > 60 ? 52 : 72),
        child: Text(_used > 60 ? 'Free 20 GB' : 'Undo'),
      ),
    ],
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `value`: The reading.
- `min`: The least it can be.
- `max`: The most it can be.
- `low`: Below this the value is in the low band.
- `high`: Above this the value is in the high band.
- `optimum`: The best value: its band is the good one.
- `size`: Its width at the reader's usual text size; larger text grows it, as it grows the words in its middle.
- `thickness`: The arc's thickness.
- `label`: The words under its figure ("Focus").
- `valueFormat`: How its value is written, with its unit.
- `semanticLabel`: What it measures, for a screen reader.
- `semanticValue`: Its value as said, in place of the written one.
- `style`: Overrides, over `HologramThemeData.gaugeStyle`: the run's light (`sideColor`) and its words (`foregroundColor`, `textStyle`).

API: [HologramGauge](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge reads as one item: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
