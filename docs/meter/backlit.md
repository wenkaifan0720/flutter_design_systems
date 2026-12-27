# Meter in Backlit

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/backlit.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/backlit.md) for one reading shown large.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Check room capacity

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitMeter(
          value: people / 8,
          high: 0.8,
          semanticLabel: 'Room capacity',
          semanticValue: '$people of 8 places',
        ),
        const SizedBox(height: 24),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        BacklitButton(
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Parameters

- `value`: The measure.
- `min`: The scale's low end.
- `max`: The scale's high end.
- `low`: Below it, the measure is low.
- `high`: Above it, the measure is high.
- `optimum`: The best measure, which decides which range is good: outside it the bar turns to warning or danger.
- `semanticLabel`: What is measured, for a screen reader.
- `semanticValue`: How a screen reader says the measure.

API: [BacklitMeter](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitMeter-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add two people. Activate it to change the measured amount. The meter itself is a readout.
- **Screen readers.** Read the count after each change. The separate text gives the units and the capacity alongside the look’s own meter semantics.
- **Direction and type.** Try the compact readout with the page set to RTL and larger type.
