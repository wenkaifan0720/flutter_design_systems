# Meter in Fluent

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/fluent2.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/fluent2.md) for one reading shown large.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Check room capacity

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2Spinner(
          label: Text('Room capacity'),
          value: people / 8,
          below: false,
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        Fluent2Button(
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Show what uses the storage

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SplitStorage extends StatefulWidget {
  const SplitStorage({super.key});
  @override
  State<SplitStorage> createState() => _SplitStorageState();
}

class _SplitStorageState extends State<SplitStorage> {
  static const parts = [
    Fluent2SegmentBarPart('Photos', 84),
    Fluent2SegmentBarPart('Videos', 62),
    Fluent2SegmentBarPart('Documents', 23),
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
        Fluent2SegmentBar(
          segments: parts,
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
  const Fluent2App(
    home: Center(child: SplitStorage()),
  ),
);
```

## Parameters

- `label`: The text next to the ring; when null, a screen reader says "Loading" in the app's language.
- `value`: How far it is, from 0 to 1; null lets it turn.
- `below`: Whether the label is below the ring; false puts it after the ring.

API: [Fluent2Spinner](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Spinner-class.html)

## Parameters of Fluent2SegmentBar

- `segments`: The segments, in order.
- `total`: The whole; the sum of the segments when null.
- `freeLabel`: A name for what is left of `total`, such as "Free", to show it in the legend.
- `formatValue`: Writes a value as text, such as "84.2 GB", for segments without a `Fluent2SegmentBarPart.valueText`.
- `onActivePartChanged`: Called with the index of the picked segment, or null for none.

API: [Fluent2SegmentBar](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2SegmentBar-class.html)

## Shared behaviour

- **Keyboard and focus.** A meter only shows a reading, and takes no focus.
- **Screen readers.** Give it a name. It is read as a percentage, or in words of your own, such as "70 GB of 100".
- **Direction and type.** It fills from the reading start.
- **Several parts.** Tab goes to the first part and the arrow keys go through them. Each part is read with its name and size.
