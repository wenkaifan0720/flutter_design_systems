# Meter in Brutalism

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/brutal.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/brutal.md) for one reading shown large.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Check room capacity

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalMeter(
          label: Text('Room capacity'),
          value: people.toDouble(),
          max: 8,
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        BrutalButton(
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Show what uses the storage

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalMeter.parts(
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
  const BrutalApp(
    home: Center(child: SplitStorage()),
  ),
);
```

## Parameters

- `value`: The value.
- `max`: The greatest value.
- `label`: What is measured.
- `high`: From this value on, the cells have the danger colour; null for never.
- `valueText`: The value as text; null shows a percentage, or nothing with `parts`.
- `parts`: The parts of `BrutalMeter.parts`, in their order; null for a single value.
- `total`: What the `parts` are a part of; null, or less than their sum, uses their sum.
- `freeLabel`: The label for what is left of `total`, such as "Free", which can then be selected too; null shows only the empty space.
- `formatValue`: Writes the value for each of the `parts`, such as "84.2 GB"; null writes the number alone.
- `onActivePartChanged`: Called with the index of the selected part, or with the number of `parts` for what is left, or with null for none.

API: [BrutalMeter](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalMeter-class.html)

## Shared behaviour

- **Keyboard and focus.** A meter only shows a reading, and takes no focus.
- **Screen readers.** Give it a name. It is read as a percentage, or in words of your own, such as "70 GB of 100".
- **Direction and type.** It fills from the reading start.
- **Several parts.** Tab goes to the first part and the arrow keys go through them. Each part is read with its name and size.
