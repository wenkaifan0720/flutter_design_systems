# Gauge in Gloss

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/gloss.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/gloss.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/gloss.md) for a task that is running.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Check storage use

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossGauge(
        value: _used,
        max: 100,
        // Fine below 60 GB, a warning to 85 GB, full above it.
        low: 60,
        high: 85,
        optimum: 0,
        label: 'Storage',
        valueFormat: const RawChartValueFormat(suffix: ' GB'),
      ),
      GlossButton(
        onPressed: () => setState(() => _used = _used > 60 ? 52 : 72),
        child: Text(_used > 60 ? 'Free 20 GB' : 'Undo'),
      ),
    ],
  );
}

void main() => runApp(
  const GlossApp(
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `value`: The reading, held between min and max: 72.
- `min, max`: The scale's ends: 0 and 100 GB. They are written under the arc's ends.
- `low, high, optimum`: An HTML meter's zones: fine below 60, a warning to 85, full above it; optimum 0 says lower is better. Without zones, or in the good zone, the gel is jade; a step from it amber; two steps ruby, as GlossMeter turns ruby past its high mark.
- `label`: What it reads, under the reading: Storage. A screen reader hears it as the name.
- `valueFormat`: How the reading and the scale's ends are written: suffix ' GB'.
- `size`: The gauge's width. The arc is a groove pressed into the porcelain, the reading a capsule of gel in it, lit from inside, the lens's band of light along its crown.

API: [GlossGauge](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge reads as one item: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
