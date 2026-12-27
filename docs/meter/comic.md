# Meter in Comic

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/comic.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/comic.md) for one reading shown large.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Check room capacity

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicMeter(
          label: Text('Room capacity'),
          value: people.toDouble(),
          max: 8,
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        ComicButton(
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Show what uses the storage

```dart
import 'package:comic_ui/comic_ui.dart';

class SplitStorage extends StatefulWidget {
  const SplitStorage({super.key});
  @override
  State<SplitStorage> createState() => _SplitStorageState();
}

class _SplitStorageState extends State<SplitStorage> {
  static const parts = [
    ComicShare('Photos', 84),
    ComicShare('Videos', 62),
    ComicShare('Documents', 23),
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
            '${parts[i].label}: ${parts[i].amount} GB',
          _ => 'Free: 87 GB',
        }),
        const SizedBox(height: 12),
        ComicShares(
          parts: parts,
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
  const ComicApp(
    home: Center(child: SplitStorage()),
  ),
);
```

## Parameters

- `value`: Current number of occupants.
- `max`: The maximum value.
- `label`: Names the measured quantity.

API: [ComicMeter](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicMeter-class.html)

## Parameters of ComicShares

- `parts`: The parts of a meter with several colours: a name and an amount each.
- `total`: The whole the parts belong to.
- `freeLabel`: Names what is left of the whole.
- `formatValue`: Writes an amount in words.
- `onActivePartChanged`: Receives the part people point at, tap or reach with the arrow keys.

API: [ComicShares](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicShares-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add two people. Activate it to change the measured amount. The meter itself is a readout.
- **Screen readers.** Read the count after each change. The separate text gives the units and the capacity alongside the look’s own meter semantics.
- **Direction and type.** Try the compact readout with the page set to RTL and larger type.
- **Several parts.** Tab goes to the first part and the arrow keys go through them. Each part is read with its name and size.
