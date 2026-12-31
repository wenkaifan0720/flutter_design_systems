# Gauge in WeUI

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/weui.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/weui.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/weui.md) for a task that is running.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Check storage use

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: const Text('Storage'),
        semanticLabel: 'Storage',
        valueFormat: const WeChartValueFormat(suffix: ' GB'),
      ),
      WeButton(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `value`: The value; outside `min` and `max` it is shown at the end.
- `min`: The lowest value of the scale.
- `max`: The highest value of the scale.
- `low`: Below this the value is low; null for no such limit.
- `high`: Above this the value is high; null for no such limit.
- `optimum`: The best value.
- `label`: What is below the value.
- `valueFormat`: How the value is written; when null, as a percentage of the scale.
- `size`: The width.
- `semanticLabel`: The name for a screen reader.
- `semanticValue`: The value for a screen reader, when the shown text isn't enough.

API: [WeGauge](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge reads as one item: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
