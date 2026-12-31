# Meter: `PixelMeter`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`PixelProgressBar`](linear-progress.md) for a task that comes to an end.
- [`PixelGauge`](gauge.md) for one reading shown large.

## How it is made

`PixelMeter(…)`

- `required double value`: The value; outside `min` and `max` it is shown at the end.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `double? low`: Below this the value is low; null for no such limit.
- `double? high`: Above this the value is high; null for no such limit.
- `double? optimum`: The best value.
- `String? semanticLabel`: The name for a screen reader.
- `String? semanticValue`: The value for a screen reader; when null, a percentage of the scale.

Has to be true: `min < max`.

`PixelMeter.parts(…)`: A meter of several `parts`, each in its own colour, with a name and an amount below. Also takes `List<RawMeterPart> parts`, `double? total`, `String? freeLabel`, `String Function(double)? formatValue`, `bool legend = true`, `ValueChanged<int?>? onActivePartChanged`. Without `value`, `min`, `max`, `low`, `high`, `optimum`, `semanticValue`.

## Its pieces

`RawMeterPart(label, value, …)`: A section of a `RawPartsMeter`, such as "Photos" on a disk.

- `String label`: The name, such as "Photos".
- `double value`: The size, in the same unit as `RawPartsMeter.total`.
- `Color? color`: The colour; null lets the design system choose one.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class CheckCapacity extends StatefulWidget {
  const CheckCapacity({super.key});

  @override
  State<CheckCapacity> createState() => _CheckCapacityState();
}

class _CheckCapacityState extends State<CheckCapacity> {
  int people = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PixelMeter(
          value: people / 8,
          high: 0.8,
          semanticLabel: 'Room capacity',
          semanticValue: '$people of 8 places',
        ),
        const PixelGapY(6),
        Text('Using $people of 8 places'),
        const PixelGapY(6),
        PixelButton(
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
        ),
      ],
    ),
  );
}
```

## Show what uses the storage

A meter can show several parts, each in its own colour with its name below. Point at a part, tap it or use the arrow keys, and the line above gives its size.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class SplitStorage extends StatefulWidget {
  const SplitStorage({super.key});
  @override
  State<SplitStorage> createState() => _SplitStorageState();
}

class _SplitStorageState extends State<SplitStorage> {
  static const parts = [
    RawMeterPart('Photos', 84),
    RawMeterPart('Videos', 62),
    RawMeterPart('Documents', 23),
  ];

  int? picked;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PixelText(switch (picked) {
          null => '169 of 256 GB used',
          final i when i < parts.length =>
            '${parts[i].label}: ${parts[i].value.round()} GB',
          _ => 'Free: 87 GB',
        }),
        const PixelGapY(6),
        PixelMeter.parts(
          parts,
          semanticLabel: 'Storage',
          total: 256,
          freeLabel: 'Free',
          formatValue: (size) => '${size.round()} GB',
          onActivePartChanged: (i) => setState(() => picked = i),
        ),
      ],
    ),
  );
}
```
