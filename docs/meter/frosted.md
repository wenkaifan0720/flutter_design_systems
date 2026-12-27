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

## Parameters

- `fraction`: Occupied fraction between zero and one.
- `hue`: Colour sampled for the filled portion.
- `label`: Names the meter.

API: [FrostedMeter](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedMeter-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add two people. Activate it to change the measured amount. The meter itself is a readout.
- **Screen readers.** Read the count after each change. The separate text gives the units and the capacity alongside the look’s own meter semantics.
- **Direction and type.** Try the compact readout with the page set to RTL and larger type.
