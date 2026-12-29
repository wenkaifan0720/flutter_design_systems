# Gauge in Nothing OS

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/nothing.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/nothing.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/nothing.md) for a task that is running.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Check storage use

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: const Text('Storage'),
        semanticLabel: 'Storage',
        valueFormat: const NothingChartValueFormat(suffix: ' GB'),
      ),
      NothingButton(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `value`: The current reading.
- `min`: The low end of the scale.
- `max`: The high end of the scale.
- `low`: Readings below this count as low.
- `high`: Readings above this count as high.
- `optimum`: The best reading. Further from it the strokes turn amber, then red.
- `label`: The text under the reading.
- `valueFormat`: How the reading is written. By default as a percentage.
- `size`: The diameter of the gauge.
- `child`: With `NothingGauge.dial`: what stands in the middle of the ring.
- `semanticLabel`: The name of the gauge, for a screen reader.

API: [NothingGauge](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge reads as one item: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
