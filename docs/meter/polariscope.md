# Meter in Polariscope

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/polariscope.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/polariscope.md) for one reading shown large.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Check room capacity

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeMeter(
          value: people / 8,
          high: 0.8,
          semanticLabel: 'Room capacity',
          semanticValue: '$people of 8 places',
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        PolariscopeButton(
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Show what uses the storage

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeMeter.parts(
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

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: SplitStorage()),
  ),
);
```

## Parameters

- `value`: The value.
- `min`: The lowest value.
- `max`: The highest value.
- `low`: Below this the value is low; null for no such limit.
- `high`: Above this the value is high; null for no such limit.
- `optimum`: The best value.
- `semanticLabel`: The name for a screen reader.
- `semanticValue`: The value for a screen reader; a percentage when null.
- `parts`: The parts; null for a meter with one `value`.
- `total`: The value of the whole.
- `freeLabel`: The label for what is left of `total`, such as "Free"; null for none.
- `formatValue`: Writes one of the values in `parts`, such as with a unit; as a plain number when null.
- `onActivePartChanged`: Called with the index of the picked part, which is the length of `parts` for what is left, and with null when none is picked.

API: [PolariscopeMeter](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeMeter-class.html)

## Shared behaviour

- **Keyboard and focus.** A meter only shows a reading, and takes no focus.
- **Screen readers.** Give it a name. It is read as a percentage, or in words of your own, such as "70 GB of 100".
- **Direction and type.** It fills from the reading start.
- **Several parts.** Tab goes to the first part and the arrow keys go through them. Each part is read with its name and size.
