# Meter in Civic

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/civic.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/civic.md) for one reading shown large.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Check room capacity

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

void main() => runApp(
  const CivicApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Show what uses the storage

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

void main() => runApp(
  const CivicApp(
    home: Center(child: SplitStorage()),
  ),
);
```

## Parameters

- `label`: The label.
- `value`: The value.
- `max`: The highest value.
- `min`: The lowest value.
- `high`: The value above which it is too high, marked on the bar; null for no such value.
- `valueLabel`: The text for the value under the bar; when null, such as "38 of 60", and nothing with `parts`.
- `parts`: The parts, in order; null for a bar with one value.
- `total`: What the whole bar stands for; the sum of the `parts` when it is null or smaller than that.
- `freeLabel`: The name of what is left of `total`, such as "Free".
- `formatValue`: Writes the value of one of the `parts`, such as "84.2 GB"; a number in the app's language when null.
- `onActivePartChanged`: Called with the index of the picked part, with the length of `parts` for what is left, and with null when none is picked.

API: [CivicMeter](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicMeter-class.html)

## Shared behaviour

- **Keyboard and focus.** A meter only shows a reading, and takes no focus.
- **Screen readers.** Give it a name. It is read as a percentage, or in words of your own, such as "70 GB of 100".
- **Direction and type.** It fills from the reading start.
- **Several parts.** Tab goes to the first part and the arrow keys go through them. Each part is read with its name and size.
