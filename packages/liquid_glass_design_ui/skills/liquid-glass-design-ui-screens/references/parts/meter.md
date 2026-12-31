# Meter: `GlassMeter`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`GlassProgressBar`](linear-progress.md) for a task that comes to an end.
- [`GlassGauge`](gauge.md) for one reading shown large.

## How it is made

`GlassMeter(…)`

- `required double value`: The level, from `min` to `max` (held between them).
- `double min = 0`: The least level.
- `double max = 1`: The most level.
- `double? warningValue`: Where it turns yellow; never when null.
- `double? criticalValue`: Where it turns red; never when null.
- `Widget? label`: What it measures, above the bar at the start, in semibold.
- `Widget? valueLabel`: The level as text, above the bar at the end, smaller and grey.
- `Widget? caption`: What the level means, under the bar, smaller and grey: "Plenty of room", "Almost full".
- `String? semanticLabel`: What a screen reader says for it, before the words.
- `String? semanticValue`: What a screen reader hears as its level; the share of the scale when null.
- `Brightness? brightness`: Light or dark; null follows the platform.

Has to be true: `min < max`.

`GlassMeter.parts(…)`: A meter whose level has several `parts`, each in a colour of its own: what fills a phone, where a budget goes. Also takes `required List<RawMeterPart> parts`, `double? total`, `String? freeLabel`, `RawChartFormat? formatValue`, `GlassMeterLegend legend`, `ValueChanged<int?>? onActivePartChanged`, `FocusNode? focusNode`, `bool autofocus`. Needs `semanticLabel`. Without `value`, `min`, `max`, `warningValue`, `criticalValue`, `semanticValue`.

## Its pieces

`GlassMeterLegend`: `names`, `namesAndValues`, `none`

`RawMeterPart(label, value, …)`: A section of a `RawPartsMeter`, such as "Photos" on a disk.

- `String label`: The name, such as "Photos".
- `double value`: The size, in the same unit as `RawPartsMeter.total`.
- `Color? color`: The colour; null lets the design system choose one.

Used with it: [`GlassButton`](button.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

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
```

## Show what uses the storage

A meter can show several parts, each in its own colour with its name below. Point at a part, tap it or use the arrow keys, and the line above gives its size.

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
```
