# Meter in Minimal

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/minimal.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/minimal.md) for one reading shown large.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Check room capacity

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalMeter(
          label: Text('Room capacity'),
          value: people.toDouble(),
          max: 8,
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        MinimalButton(
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Parameters

- `value`: Current number of occupants.
- `max`: The maximum value.
- `label`: Names the measured quantity.
- `valueLabel`: Supplies the text used to describe the amount.

API: [MinimalMeter](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalMeter-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add two people. Activate it to change the measured amount. The meter itself is a readout.
- **Screen readers.** Read the count after each change. The separate text gives the units and the capacity alongside the look’s own meter semantics.
- **Direction and type.** Try the compact readout with the page set to RTL and larger type.
