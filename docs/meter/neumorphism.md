# Meter in Neumorphism

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/neumorphism.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/neumorphism.md) for one reading shown large.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Check room capacity

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicMeter(
          label: Text('Room capacity'),
          value: people.toDouble(),
          max: 8,
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        NeumorphicButton(
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Show what uses the storage

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicMeter.parts(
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
  const NeumorphicApp(
    home: Center(child: SplitStorage()),
  ),
);
```

## Parameters

- `value`: The value.
- `max`: The value of an empty bar and that of a full one.
- `label`: What it measures, above the bar; usually a `Text`.
- `high`: Values above this are high; null if none is.
- `valueLabel`: The text for the value; null shows a percentage, or nothing with `parts`.
- `parts`: What the whole consists of, with `NeumorphicMeter.parts`; null for a single value.
- `total`: The whole that the `parts` belong to.
- `freeLabel`: The name of what is left of `total`, such as "Free", which can then be picked too; null leaves it empty.
- `formatValue`: Writes the value of one of the `parts`, such as "84.2 GB"; null writes the number in the user's language.
- `onActivePartChanged`: Called with the index in `parts` of the one that is picked, with the length of `parts` for what is free, or with null for none.

API: [NeumorphicMeter](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicMeter-class.html)

## Shared behaviour

- **Keyboard and focus.** A meter only shows a reading, and takes no focus.
- **Screen readers.** Give it a name. It is read as a percentage, or in words of your own, such as "70 GB of 100".
- **Direction and type.** It fills from the reading start.
- **Several parts.** Tab goes to the first part and the arrow keys go through them. Each part is read with its name and size.
