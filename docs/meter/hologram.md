# Meter in Hologram

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/hologram.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/hologram.md) for one reading shown large.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Check room capacity

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        // A cell for each of the eight places.
        HologramMeter(
          value: people.toDouble(),
          max: 8,
          // Room to spare up to six places, crowded past it.
          high: 6,
          optimum: 0,
          semanticLabel: 'Room capacity',
          semanticValue: '$people of 8 places',
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        HologramButton(
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Parameters

- `value`: The reading.
- `min`: The least it can be.
- `max`: The most it can be.
- `low`: Under this the reading is low.
- `high`: Over this the reading is high.
- `optimum`: Where the reading is best; the middle of the range when null.
- `height`: Its height.
- `semanticLabel`: What a screen reader calls it.
- `semanticValue`: The reading's words for a screen reader; its percentage when null.
- `style`: Overrides, over `HologramThemeData.meterStyle`: the lit cells' light (`sideColor`, over the tone of how good the value is).

API: [HologramMeter](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramMeter-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add two people. Activate it to change the measured amount. The meter itself is a readout.
- **Screen readers.** Read the count after each change. The separate text gives the units and the capacity alongside the look’s own meter semantics.
- **Direction and type.** Try the compact readout with the page set to RTL and larger type.
