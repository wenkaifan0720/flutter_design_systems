# Meter in Studio

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/studio.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/studio.md) for one reading shown large.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Check room capacity

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioMeter(level: people / 8, semanticLabel: 'Room capacity'),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        StudioButton(
          Text(people == 8 ? 'Reset room' : 'Add two people'),
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const StudioApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Parameters

- `level`: Lights segments up to this fraction.
- `semanticLabel`: Names the quantity being shown.
- `peak`: Marks the peak level alongside the present level.

API: [StudioMeter](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioMeter-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add two people. Activate it to change the measured amount. The meter itself is a readout.
- **Screen readers.** Read the count after each change. The separate text gives the units and the capacity alongside the look’s own meter semantics.
- **Direction and type.** Try the compact readout with the page set to RTL and larger type.
