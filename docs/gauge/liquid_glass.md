# Gauge in Liquid Glass

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/liquid_glass.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker/liquid_glass.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/liquid_glass.md) for a task that is running.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Check storage use

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class CheckStorage extends StatefulWidget {
  const CheckStorage({super.key});

  @override
  State<CheckStorage> createState() => _CheckStorageState();
}

class _CheckStorageState extends State<CheckStorage> {
  // Gigabytes in use, of 100.
  double used = 72;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        GlassGauge(
          value: used,
          max: 100,
          style: GlassGaugeStyle.linearCapacity,
          label: const Text('Storage'),
          valueLabel: Text('${used.round()} GB of 100 GB'),
          minLabel: const Text('0'),
          maxLabel: const Text('100'),
        ),
        GlassButton(
          onPressed: used > 20 ? () => setState(() => used -= 20) : null,
          child: const Text('Free 20 GB'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `value`: The value, from `min` to `max`.
- `min`: The least value.
- `max`: The most value.
- `style`: How it shows the value.
- `label`: What it measures.
- `valueLabel`: The value as text.
- `minLabel`: The lowest value as text, at the start of the bar of `GlassGaugeStyle.linearCapacity`.
- `maxLabel`: The highest value as text, at its end.
- `semanticLabel`: What a screen reader says for it, before the `label`.

API: [GlassGauge](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge reads as one item: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
