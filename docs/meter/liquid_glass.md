# Meter in Liquid Glass

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/liquid_glass.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/liquid_glass.md) for one reading shown large.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Check room capacity

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassMeter(
          value: people.toDouble(),
          max: 8,
          warningValue: 6,
          criticalValue: 8,
          label: const Text('Room capacity'),
          valueLabel: Text('$people of 8 places'),
        ),
        const SizedBox(height: 12),
        GlassButton(
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Show what uses the storage

Not in Liquid Glass: It comes with the next version.

## Parameters

- `value`: The level, from `min` to `max` (held between them).
- `min`: The least level.
- `max`: The most level.
- `warningValue`: Where it turns yellow; never when null.
- `criticalValue`: Where it turns red; never when null.
- `label`: What it measures, above the bar at the start, in semibold.
- `valueLabel`: The level in words, above the bar at the end, smaller and grey.
- `caption`: What the level means, under the bar, smaller and grey: "Plenty of room", "Almost full".
- `semanticLabel`: What a screen reader says for it, before the words.
- `semanticValue`: What a screen reader hears as its level; the share of the scale when null.

API: [GlassMeter](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassMeter-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add two people. Activate it to change the measured amount. The meter itself is a readout.
- **Screen readers.** Read the count after each change. The separate text gives the units and the capacity alongside the look’s own meter semantics.
- **Direction and type.** Try the compact readout with the page set to RTL and larger type.
- **Several parts.** Tab goes to the first part and the arrow keys go through them. Each part is read with its name and size.
