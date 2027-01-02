# Gauge in Mac OS 9

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/mac_os_9.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/mac_os_9.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/mac_os_9.md) for a task that is running.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Check storage use

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9Gauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: const Text('Storage'),
        semanticLabel: 'Storage',
        valueFormat: const MacOs9ChartValueFormat(suffix: ' GB'),
      ),
      MacOs9Button(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `value`: The number.
- `min`: The start of the scale.
- `max`: The end of the scale.
- `low`: Below it the value is low.
- `high`: Above it the value is high.
- `optimum`: The best value.
- `label`: What the number is, below it.
- `size`: The width of the dial.
- `valueFormat`: Writes the number, such as with a unit.
- `semanticLabel`: What a screen reader calls it.

API: [MacOs9Gauge](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Gauge-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** It is read with its name and its value as your app writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. The value in the middle gets smaller where it doesn’t fit.
