# Meter in Nothing OS

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/nothing.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/nothing.md) for one reading shown large.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Check room capacity

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingMeter(
          value: people / 8,
          high: 0.8,
          semanticLabel: 'Room capacity',
          semanticValue: '$people of 8 places',
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        NothingButton(
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Parameters

- `value`: The current amount.
- `min`: The low end of the scale.
- `max`: The high end of the scale.
- `low`: Amounts below this count as low.
- `high`: Amounts above this count as high.
- `optimum`: The best amount. Further from it the bar turns amber, then red.
- `semanticLabel`: What is measured, for a screen reader.
- `semanticValue`: How a screen reader reads the amount.

API: [NothingMeter](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingMeter-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add two people. Activate it to change the measured amount. The meter itself is a readout.
- **Screen readers.** Read the count after each change. The separate text gives the units and the capacity alongside the look’s own meter semantics.
- **Direction and type.** Try the compact readout with the page set to RTL and larger type.
