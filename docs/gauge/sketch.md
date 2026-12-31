# Gauge in Sketch

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/sketch.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/sketch.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/sketch.md) for a task that is running.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Check storage use

```dart
import 'package:sketch_ui/sketch_ui.dart';

class CheckStorage extends StatefulWidget {
  const CheckStorage({super.key});

  @override
  State<CheckStorage> createState() => _CheckStorageState();
}

class _CheckStorageState extends State<CheckStorage> {
  // Gigabytes in use, of 100: fine below 60, a warning to 85, full past it.
  double used = 72;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      SketchGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: 'Storage',
        valueFormat: const RawChartValueFormat(suffix: ' GB'),
      ),
      SketchButton(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `value`: The value.
- `min`: The smallest value of the scale.
- `max`: The largest value of the scale.
- `low`: Values below this are low; null has no low range.
- `high`: Values above this are high; null has no high range.
- `optimum`: The best value, which decides which range is good; null uses the middle of the scale.
- `label`: What it measures, below the value.
- `valueFormat`: Writes the value and the ends of the scale, with their unit; null writes a percentage of the scale.
- `size`: The width and height.

API: [SketchGauge](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge reads as one item: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
