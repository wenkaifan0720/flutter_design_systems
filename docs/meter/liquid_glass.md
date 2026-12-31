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

A bubble above the share gives its name and its size, in place of a line above the meter.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SplitStorage extends StatelessWidget {
  const SplitStorage({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 16,
          children: [
            Text('Storage'),
            Opacity(opacity: 0.6, child: Text('169 of 256 GB used')),
          ],
        ),
        // Room for the bubble that names a part and its size: two lines of 16
        // and 14, its edges and its tail.
        SizedBox(height: 30 + MediaQuery.textScalerOf(context).scale(30)),
        GlassMeter.parts(
          parts: const [
            RawMeterPart('Photos', 84),
            RawMeterPart('Videos', 62),
            RawMeterPart('Documents', 23),
          ],
          semanticLabel: 'Storage',
          total: 256,
          freeLabel: 'Free',
          formatValue: (size) => '${size.round()} GB',
        ),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: SplitStorage()),
  ),
);
```

## Parameters

- `value`: The level, from `min` to `max` (held between them).
- `min`: The least level.
- `max`: The most level.
- `warningValue`: Where it turns yellow; never when null.
- `criticalValue`: Where it turns red; never when null.
- `label`: What it measures, above the bar at the start, in semibold.
- `valueLabel`: The level as text, above the bar at the end, smaller and grey.
- `caption`: What the level means, under the bar, smaller and grey: "Plenty of room", "Almost full".
- `semanticLabel`: What a screen reader says for it, before the words.
- `semanticValue`: What a screen reader hears as its level; the share of the scale when null.

API: [GlassMeter](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassMeter-class.html)

## Parameters of GlassMeter.parts

- `parts`: The parts of the meter, each with a name and an amount.
- `total`: The whole that the parts belong to.
- `freeLabel`: The name of what is left of the whole.
- `formatValue`: Writes an amount as text.
- `legend`: What is below the bar: the names, the names with their amounts, or nothing.
- `onActivePartChanged`: Called with the part the user points at, taps or reaches with the arrow keys.
- `label`: What it measures, above the bar at the start, in semibold.
- `valueLabel`: The level as text, above the bar at the end, smaller and grey.
- `semanticLabel`: What a screen reader says for it, before the words.

API: [GlassMeter.parts](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassMeter/GlassMeter.parts.html)

## Shared behaviour

- **Keyboard and focus.** A meter only shows a reading, and takes no focus.
- **Screen readers.** Give it a name. It is read as a percentage, or in words of your own, such as "70 GB of 100".
- **Direction and type.** It fills from the reading start.
- **Several parts.** Tab goes to the first part and the arrow keys go through them. Each part is read with its name and size.
