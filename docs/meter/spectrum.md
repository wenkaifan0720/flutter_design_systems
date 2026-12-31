# Meter in Adobe Spectrum

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/spectrum.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/spectrum.md) for one reading shown large.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Check room capacity

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumMeter(
          value: people / 8,
          high: 0.8,
          labelText: 'Room capacity',
          valueText: '$people of 8 places',
        ),
        const SizedBox(height: 12),
        SpectrumButton(
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Show what uses the storage

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumMeter.parts(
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
  const SpectrumApp(
    home: Center(child: SplitStorage()),
  ),
);
```

## Parameters

- `value`: The value; outside `min` and `max` it is shown at the end.
- `min`: The lowest value.
- `max`: The highest value.
- `low`: Below this the value is low; null for no such limit.
- `high`: Above this the value is high; null for no such limit.
- `optimum`: The best value.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `valueText`: The value as text, shown beside the label; a percentage when null.
- `parts`: The parts, in order, in a `SpectrumMeter.parts`.
- `total`: The value of the whole.
- `freeLabel`: The label for what is left of `total`, such as "Free"; null for none.
- `formatValue`: Writes one of the values in `parts`, such as with a unit; as a plain number when null.
- `onActivePartChanged`: Called with the index of the picked part, which is the length of `parts` for what is left, and with null when none is picked.
- `labelText`: The label.
- `tone`: The kind of a good value, which sets its colour.

API: [SpectrumMeter](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumMeter-class.html)

## Shared behaviour

- **Keyboard and focus.** A meter only shows a reading, and takes no focus.
- **Screen readers.** Give it a name. It is read as a percentage, or in words of your own, such as "70 GB of 100".
- **Direction and type.** It fills from the reading start.
- **Several parts.** Tab goes to the first part and the arrow keys go through them. Each part is read with its name and size.
