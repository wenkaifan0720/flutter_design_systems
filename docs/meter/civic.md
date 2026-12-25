# Meter in Civic

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/civic.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/civic.md) for one reading shown large.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Check room capacity

```dart
import 'package:civic_ui/civic_ui.dart';

class CheckCapacity extends StatefulWidget {
  const CheckCapacity({super.key});
  @override
  State<CheckCapacity> createState() => _CheckCapacityState();
}

class _CheckCapacityState extends State<CheckCapacity> {
  int people = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicMeter(
        label: Text('People in the room'),
        value: people.toDouble(),
        max: 8,
        high: 6,
        valueLabel: '$people of 8 places taken',
      ),
      Align(
        child: CivicButton.secondary(
          expand: false,
          onPressed: () =>
              setState(() => people = people == 8 ? 0 : people + 2),
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
        ),
      ),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Parameters

- `label`: Says what is measured, over the meter.
- `value`: The amount.
- `max`: The most there can be.
- `min`: The least there can be.
- `high`: From where the amount is drawn as high.
- `valueLabel`: Says the amount as text (“6 of 8 places taken”).

API: [CivicMeter](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicMeter-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add two people. Activate it to change the measured amount. The meter itself is a readout.
- **Screen readers.** Read the count after each change. The separate text gives the units and the capacity alongside the look’s own meter semantics.
- **Direction and type.** Try the compact readout with the page set to RTL and larger type.
