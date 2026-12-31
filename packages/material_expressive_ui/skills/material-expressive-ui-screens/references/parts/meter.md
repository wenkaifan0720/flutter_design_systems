# Meter: `ExpressiveMeter`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`ExpressiveLinearProgressIndicator`](linear-progress.md) for a task that comes to an end.
- [`ExpressiveGauge`](gauge.md) for one reading shown large.

## How it is made

`ExpressiveMeter(…)`

- `required Widget label`: What it measures.
- `required double value`: The value.
- `required double limit`: The highest value.
- `Widget? note`: A text below the bar; null for none.
- `String Function(double)? format`: Writes a value, such as with a unit; as a whole number when null.
- `bool wavy = false`: Whether the bar is a wave.

Has to be true: `limit > 0`.

`ExpressiveMeter.parts(…)`: A bar with several `parts`, and their names and values below it. Also takes `List<RawMeterPart> parts`, `double? total`, `String? freeLabel`, `bool legend = true`, `ValueChanged<int?>? onActivePartChanged`, `String? valueLabel`, `String? semanticLabel`. Without `value`, `limit`, `wavy`.

## Its pieces

`RawMeterPart(label, value, …)`: A section of a `RawPartsMeter`, such as "Photos" on a disk.

- `String label`: The name, such as "Photos".
- `double value`: The size, in the same unit as `RawPartsMeter.total`.
- `Color? color`: The colour; null lets the design system choose one.

Used with it: [`ExpressiveFilledButton`](button.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveMeter(
          label: Text('Room capacity'),
          value: people.toDouble(),
          limit: 8,
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        ExpressiveFilledButton(
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
        ),
      ],
    ),
  );
}
```

## Show what uses the storage

A meter can show several parts, each in its own colour with its name below. Point at a part, tap it or use the arrow keys, and the line above gives its size.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        Text(switch (picked) {
          null => '169 of 256 GB used',
          final i when i < parts.length =>
            '${parts[i].label}: ${parts[i].value.round()} GB',
          _ => 'Free: 87 GB',
        }),
        const SizedBox(height: 12),
        ExpressiveMeter.parts(
          parts,
          label: Text('Storage'),
          total: 256,
          freeLabel: 'Free',
          format: (size) => '${size.round()} GB',
          onActivePartChanged: (i) => setState(() => picked = i),
        ),
      ],
    ),
  );
}
```
