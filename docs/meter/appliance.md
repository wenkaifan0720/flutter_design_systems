# Meter in Appliance

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/appliance.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/appliance.md) for one reading shown large.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Check room capacity

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceMeter(
          value: people / 8,
          label: Text('Room capacity'),
          width: 120,
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        ApplianceButton(
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Show what uses the storage

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceMeter.parts(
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
  const ApplianceApp(
    home: Center(child: SplitStorage()),
  ),
);
```

## Parameters

- `value`: The value, from 0 to 1.
- `label`: The label: a `Text` or any widget.
- `high`: Where the red end of the scale begins, from 0 to 1.
- `parts`: The parts, in order; null for a gauge with one `value`.
- `total`: The whole; null, or less than the sum of `parts`, uses that sum.
- `freeLabel`: The name of what is left of `total`, as "Free", which can then be picked too; null leaves it empty.
- `formatValue`: Writes the value of each, as "84.2 GB"; null writes the number in the user's language.
- `onActivePartChanged`: Called with the index of the picked part, with the length of `parts` for what is left, and with null for none.

API: [ApplianceMeter](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceMeter-class.html)

## Shared behaviour

- **Keyboard and focus.** A meter only shows a reading, and takes no focus.
- **Screen readers.** Give it a name. It is read as a percentage, or in words of your own, such as "70 GB of 100".
- **Direction and type.** It fills from the reading start.
- **Several parts.** Tab goes to the first part and the arrow keys go through them. Each part is read with its name and size.
