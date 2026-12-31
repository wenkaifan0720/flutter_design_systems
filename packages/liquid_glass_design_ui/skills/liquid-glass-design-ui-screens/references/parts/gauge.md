# Gauge: `GlassGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`GlassMeter`](meter.md) for a small bar in a row or a card.
- [`GlassSpinner`](circular-progress.md) for a task that is running.

## How it is made

`GlassGauge(…)`

- `required double value`: The value, from `min` to `max`.
- `double min = 0`: The least value.
- `double max = 1`: The most value.
- `Widget? label`: What it measures.
- `Widget? valueLabel`: The value as text.
- `Widget? minLabel`: The lowest value as text, at the start of the bar of `GlassGaugeStyle.linearCapacity`.
- `Widget? maxLabel`: The highest value as text, at its end.
- `GlassGaugeStyle style = GlassGaugeStyle.linearCapacity`: How it shows the value.
- `String? semanticLabel`: What a screen reader says for it, before the `label`.
- `Brightness? brightness`: Light or dark; null follows the platform.

Has to be true: `min < max`.

## Its pieces

`GlassGaugeStyle`: `linearCapacity`, `accessoryLinear`, `accessoryLinearCapacity`, `accessoryCircular`, `accessoryCircularCapacity`

Used with it: [`GlassButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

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
```
