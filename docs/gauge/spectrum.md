# Gauge in Adobe Spectrum

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/spectrum.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/spectrum.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/spectrum.md) for a task that is running.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Check storage use

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: const Text('Storage'),
        semanticLabel: 'Storage',
        valueFormat: const SpectrumChartValueFormat(suffix: ' GB'),
      ),
      SpectrumButton(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `value`: The value; outside `min` and `max` it is shown at the end.
- `min`: The lowest value.
- `max`: The highest value.
- `low`: Below this the value is low; null for no such limit.
- `high`: Above this the value is high; null for no such limit.
- `optimum`: The best value.
- `label`: The label under the value.
- `valueFormat`: How the value is written; as a percentage of the scale when null.
- `size`: The width.

API: [SpectrumGauge](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge reads as one item: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
