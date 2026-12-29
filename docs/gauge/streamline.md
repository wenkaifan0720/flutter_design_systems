# Gauge in Streamline

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/streamline.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/streamline.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/streamline.md) for a task that is running.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Check storage use

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: const Text('Storage'),
        semanticLabel: 'Storage',
        valueFormat: const StreamlineChartValueFormat(suffix: ' GB'),
      ),
      StreamlineButton(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `value`: The reading.
- `min`: The scale's least value.
- `max`: The scale's greatest value.
- `low`: Under this the reading is low.
- `high`: Over this the reading is high.
- `optimum`: The best reading; the middle when null.
- `label`: What it measures, under the reading.
- `size`: Its diameter. The reading is set inside the scale's ticks, smaller as the gauge is: from about 150 it is larger than the text round it.
- `semanticLabel`: What a screen reader calls it.
- `semanticValue`: What a screen reader says for the reading.
- `valueFormat`: How the reading is written; null: as a whole percentage of the scale, as a screen reader says it.

API: [StreamlineGauge](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge reads as one item: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
