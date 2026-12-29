# Gauge in HyperOS

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/hyper.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/hyper.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/hyper.md) for a task that is running.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Check storage use

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: const Text('Storage'),
        semanticLabel: 'Storage',
        valueFormat: const HyperChartValueFormat(suffix: ' GB'),
      ),
      HyperButton(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}

void main() => runApp(
  const HyperApp(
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
- `optimum`: The best reading. Further from it the arc turns amber, then red.
- `label`: The text under the reading.
- `valueFormat`: How the reading is written. By default as a percentage.
- `size`: The diameter of the gauge.
- `style`: The feel for this gauge: `accent` colours the value where its range has no colour of its own.

API: [HyperGauge](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge reads as one item: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
