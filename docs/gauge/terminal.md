# Gauge in Terminal

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/terminal.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/terminal.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/terminal.md) for a task that is running.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Check storage use

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: 'Storage',
        valueFormat: const RawChartValueFormat(suffix: ' GB'),
      ),
      TermButton(
        label: const Text('Free 20 GB'),
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
      ),
    ],
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `value`: The reading, held between min and max.
- `min`: The scale's least value.
- `max`: The scale's greatest value.
- `low`: Where the low part of the scale ends.
- `high`: Where the high part of the scale starts.
- `optimum`: The best reading, which says which part of the scale is good.
- `label`: What it measures; also its screen reader name.
- `valueFormat`: Writes the reading and the scale's ends with their unit; null, a percentage.
- `cols`: The bar's length in cells.

API: [TermGauge](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge reads as one item: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
