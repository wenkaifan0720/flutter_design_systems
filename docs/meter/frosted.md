# Meter in Frosted Glass

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/frosted.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/frosted.md) for one reading shown large.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Check room capacity

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedMeter(
          people / 8,
          hue: context.frostedTheme.hue(0),
          label: 'Room capacity',
        ),
        const SizedBox(height: 12),
        Text('$people of 8 places'),
        const SizedBox(height: 12),
        FrostedButton(
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Show what uses the storage

```dart
import 'package:frosted_ui/frosted_ui.dart';

class SplitStorage extends StatefulWidget {
  const SplitStorage({super.key});
  @override
  State<SplitStorage> createState() => _SplitStorageState();
}

class _SplitStorageState extends State<SplitStorage> {
  static const names = ['Photos', 'Videos', 'Documents', 'Free'];
  static const sizes = [84, 62, 23, 87];

  int? picked;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            picked == null
                ? '169 of 256 GB used'
                : '${names[picked!]}: ${sizes[picked!]} GB',
          ),
          const SizedBox(height: 12),
          FrostedTrack(
            size: FrostedTrackSize.small,
            label: 'Storage',
            legend: true,
            bands: [
              for (var i = 0; i < 3; i++)
                FrostedBand(sizes[i], hue: t.hue(i), name: names[i]),
              FrostedBand(
                sizes[3],
                variant: FrostedBandVariant.left,
                name: names[3],
              ),
            ],
            formatValue: (size) => '${size.round()} GB',
            onActiveBandChanged: (i) => setState(() => picked = i),
          ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: SplitStorage()),
  ),
);
```

## Parameters

- `fraction`: Occupied fraction between zero and one.
- `hue`: Colour sampled for the filled portion.
- `label`: Names the meter.

API: [FrostedMeter](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedMeter-class.html)

## Parameters of FrostedTrack

- `bands`: The parts: a size, a hue and a name each. The last one may be what is left.
- `legend`: Shows the names and sizes below, and lets people pick a part.
- `formatValue`: Writes a size in words.
- `onActiveBandChanged`: Receives the part people point at, tap or reach with the arrow keys.

API: [FrostedTrack](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedTrack-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add two people. Activate it to change the measured amount. The meter itself is a readout.
- **Screen readers.** Read the count after each change. The separate text gives the units and the capacity alongside the look’s own meter semantics.
- **Direction and type.** Try the compact readout with the page set to RTL and larger type.
- **Several parts.** Tab goes to the first part and the arrow keys go through them. Each part is read with its name and size.
