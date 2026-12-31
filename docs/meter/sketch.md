# Meter in Sketch

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/sketch.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/sketch.md) for one reading shown large.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Check room capacity

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchMeter(value: people / 8, label: Text('Room capacity')),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        SketchButton(
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Show what uses the storage

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchMeter.parts(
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

void main() => runApp(
  const SketchApp(
    home: Center(child: SplitStorage()),
  ),
);
```

## Parameters

- `value`: The value.
- `label`: What it measures, above the bar; usually a `Text`.
- `max`: The value of a full bar.
- `high`: Values from this on are high; null if none is.
- `valueText`: A text for the value, at the end of the line of the `label`; null shows a percentage, or nothing for `SketchMeter.parts`.
- `parts`: What the whole is made of, in order; null for a meter with one `value`.
- `total`: The whole that the `parts` belong to.
- `freeLabel`: The name of what is left of `total`, such as "Free", which can then be picked too; null leaves it empty.
- `formatValue`: Writes the value of one of the `parts`, such as "84.2 GB"; null writes the number in the user's language.
- `onActivePartChanged`: Called with the index in `parts` of the one that is picked, with the length of `parts` for what is free, or with null for none.

API: [SketchMeter](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchMeter-class.html)

## Shared behaviour

- **Keyboard and focus.** A meter only shows a reading, and takes no focus.
- **Screen readers.** Give it a name. It is read as a percentage, or in words of your own, such as "70 GB of 100".
- **Direction and type.** It fills from the reading start.
- **Several parts.** Tab goes to the first part and the arrow keys go through them. Each part is read with its name and size.
