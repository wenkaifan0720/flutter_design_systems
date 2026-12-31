# Gauge in Retro Desktop

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/retro_desktop.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/retro_desktop.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/retro_desktop.md) for a task that is running.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Check storage use

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
      RetroDesktopGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: 'Storage',
        valueFormat: const RawChartValueFormat(suffix: ' GB'),
      ),
      RetroDesktopButton(
        const Text('Free 20 GB'),
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
      ),
    ],
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `value`: The value; one outside the scale is shown at its end.
- `min`: The least value of the scale.
- `max`: The greatest value of the scale.
- `low`: Where the low part ends; null for none.
- `high`: Where the high part starts; null for none.
- `optimum`: The best value, which makes its range the good one.
- `label`: What it shows, below the value.
- `valueFormat`: How the numbers are written, such as with a unit; null writes a percentage.
- `size`: Its width and height.

API: [RetroDesktopGauge](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge reads as one item: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
