# Meter: `CivicMeter`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`CivicProgressBar`](linear-progress.md) for a task that comes to an end.
- [`CivicGauge`](gauge.md) for one reading shown large.

## How it is made

`CivicMeter(…)`

- `required Widget label`: The label.
- `required double value`: The value.
- `required double max`: The highest value.
- `double min = 0`: The lowest value.
- `double? high`: The value above which it is too high, marked on the bar; null for no such value.
- `String? valueLabel`: The text for the value under the bar; when null, such as "38 of 60", and nothing with `parts`.
- `String? highLabel`: A text that is added when the value is above `high`, such as "You have 6 days left".

Has to be true: `max > min`.

`CivicMeter.parts(…)`: A bar with several `parts`, and their names and amounts below it. Also takes `List<RawMeterPart> parts`, `double? total`, `String? freeLabel`, `String Function(double)? formatValue`, `bool legend = true`, `ValueChanged<int?>? onActivePartChanged`, `String? semanticLabel`. Without `value`, `max`, `min`, `high`, `highLabel`.

## Its pieces

`RawMeterPart(label, value, …)`: A section of a `RawPartsMeter`, such as "Photos" on a disk.

- `String label`: The name, such as "Photos".
- `double value`: The size, in the same unit as `RawPartsMeter.total`.
- `Color? color`: The colour; null lets the design system choose one.

Used with it: [`CivicButton`](button.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

```dart
import 'package:civic_ui/civic_ui.dart';

class CheckCapacity extends StatefulWidget {
  const CheckCapacity({super.key});
  @override
  State<CheckCapacity> createState() => _CheckCapacityState();
}

class _CheckCapacityState extends State<CheckCapacity> {
  int people = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicMeter(
        label: Text('People in the room'),
        value: people.toDouble(),
        max: 8,
        high: 6,
        valueLabel: '$people of 8 places taken',
      ),
      Align(
        child: CivicButton.secondary(
          expand: false,
          onPressed: () =>
              setState(() => people = people == 8 ? 0 : people + 2),
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
        ),
      ),
    ],
  );
}
```

## Show what uses the storage

A meter can show several parts, each in its own colour with its name below. Point at a part, tap it or use the arrow keys, and the line above gives its size.

```dart
import 'package:civic_ui/civic_ui.dart';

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
        CivicMeter.parts(
          parts,
          label: Text('Storage'),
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
