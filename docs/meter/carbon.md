# Meter in IBM Carbon

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/carbon.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/carbon.md) for one reading shown large.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Check room capacity

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonMeter(value: people / 8, label: Text('Room capacity')),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        CarbonButton(
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Parameters

- `value`: The measure.
- `label`: What it measures (a `Text` takes the body text style).
- `max`: The most it measures.
- `high`: From here the measure is high; null: never.
- `valueText`: The measure as text; null: a percentage in the app's localized text.
- `semanticLabel`: What a screen reader hears it named; null: `label`'s text.
- `style`: Overrides, over `CarbonThemeData.meterStyle`: the measure's colour below `high` (`RawStyle.foregroundColor`), the track it fills (its background `RawStyle.backgroundColor`, its line `RawStyle.side` or `RawStyle.sideColor`, its outline `RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`, `RawStyle.shadows`, its height and the padding round the colour, `RawStyle.padding`), the label's text (`RawStyle.textStyle`) and the warning icon (`RawStyle.iconColor`, `RawStyle.iconSize`).

API: [CarbonMeter](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonMeter-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add two people. Activate it to change the measured amount. The meter itself is a readout.
- **Screen readers.** Read the count after each change. The separate text gives the units and the capacity alongside the look’s own meter semantics.
- **Direction and type.** Try the compact readout with the page set to RTL and larger type.
