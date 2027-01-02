# Gauge in Windows 95

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/windows_95.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/windows_95.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/windows_95.md) for a task that is running.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Check storage use

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      Win95Gauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: const Text('Storage'),
        semanticLabel: 'Storage',
        valueFormat: const Win95ChartValueFormat(suffix: ' GB'),
      ),
      Win95Button(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}

void main() => runApp(
  const Win95App(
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

API: [Win95Gauge](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Gauge-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** It is read with its name and its value as your app writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. The value in the middle gets smaller where it doesn’t fit.
