# Gauge in Backlit

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/backlit.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/backlit.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/backlit.md) for a task that is running.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Check storage use

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: const Text('Storage'),
        semanticLabel: 'Storage',
        valueFormat: const BacklitChartValueFormat(suffix: ' GB'),
      ),
      BacklitButton(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `value`: The reading.
- `min`: The scale's low end.
- `max`: The scale's high end.
- `low`: Below it, the reading is low.
- `high`: Above it, the reading is high.
- `optimum`: The best reading, which decides which zone is good: the fill turns success, warning or danger.
- `label`: Words under the reading.
- `valueFormat`: How the reading is written; null: a whole percentage of the scale.
- `size`: The dial's diameter.
- `semanticLabel`: What is measured, for a screen reader.
- `semanticValue`: How a screen reader says the reading.

API: [BacklitGauge](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge is one node: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
