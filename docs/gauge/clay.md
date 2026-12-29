# Gauge in Claymorphism

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/clay.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/clay.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/clay.md) for a task that is running.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Check storage use

```dart
import 'package:clay_ui/clay_ui.dart';

class CheckStorage extends StatefulWidget {
  const CheckStorage({super.key});

  @override
  State<CheckStorage> createState() => _CheckStorageState();
}

class _CheckStorageState extends State<CheckStorage> {
  double _used = 72;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      ClayGauge(
        value: _used,
        max: 100,
        // Fine below 60 GB, a warning to 85 GB, full above it.
        low: 60,
        high: 85,
        optimum: 0,
        label: 'Storage',
        valueFormat: const RawChartValueFormat(suffix: ' GB'),
      ),
      ClayButton(
        onPressed: () => setState(() => _used = _used > 60 ? 52 : 72),
        child: Text(_used > 60 ? 'Free 20 GB' : 'Undo'),
      ),
    ],
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `value`: The reading, held between min and max: 72.
- `min, max`: The scale's ends: 0 and 100 GB. They are written under the arc's ends.
- `low, high, optimum`: An HTML meter's zones: fine below 60, a warning to 85, full above it; optimum 0 says lower is better. Without zones the coil is the accent; with them the success green, the butter clay, then the danger red.
- `label`: What it reads, under the reading: Storage. A screen reader hears it as the name.
- `valueFormat`: How the reading and the scale's ends are written: suffix ' GB'.
- `size`: The gauge's width. The arc is a groove pressed into the clay, the reading a coil of clay rolled along it, its ends round.

API: [ClayGauge](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge reads as one item: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
