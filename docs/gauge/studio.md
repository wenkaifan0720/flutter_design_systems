# Gauge in Studio

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/studio.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/studio.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/studio.md) for a task that is running.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Check storage use

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: 'Storage',
        valueFormat: const RawChartValueFormat(suffix: ' GB'),
      ),
      StudioButton(
        const Text('Free 20 GB'),
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
      ),
    ],
  );
}

void main() => runApp(
  const StudioApp(
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `value`: The value.
- `min`: The least value of the scale.
- `max`: The largest value of the scale.
- `low`: Values below this are low; null has no low part.
- `high`: Values above this are high; null has no high part.
- `optimum`: The best value, which decides which part of the scale is good; null takes the middle.
- `label`: What it measures, below the value.
- `valueFormat`: Writes the value and the ends of the scale, with their unit; null writes a percentage of the scale.
- `size`: The width and height.

API: [StudioGauge](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge reads as one item: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
