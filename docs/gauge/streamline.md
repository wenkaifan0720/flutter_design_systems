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

- `value`: The value.
- `min`: The least value of the scale.
- `max`: The largest value of the scale.
- `low`: Below this the value is low.
- `high`: Above this the value is high.
- `optimum`: The best value; null is the middle of the scale.
- `label`: A label under the value.
- `size`: The width and height.
- `semanticLabel`: The name for a screen reader.
- `semanticValue`: The value for a screen reader; null reads what is shown.
- `valueFormat`: How the value is written; null writes it as a percentage of the scale.

API: [StreamlineGauge](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge reads as one item: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
