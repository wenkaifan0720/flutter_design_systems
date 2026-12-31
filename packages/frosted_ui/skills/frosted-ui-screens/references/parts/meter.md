# Meter: `FrostedMeter`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`FrostedLinearProgressIndicator`](linear-progress.md) for a task that comes to an end.
- [`FrostedGauge`](gauge.md) for one reading shown large.

## How it is made

`FrostedMeter(fraction, …)`

- `double fraction`: How much is filled, from 0 to 1.
- `required FrostedHue hue`: The colour.
- `bool over = false`: Whether more than the budget was spent.
- `FrostedMeterSize size = FrostedMeterSize.regular`: Its height.
- `String? label`: What a screen reader reads; null reads the percentage.

Has to be true: `fraction >= 0`.

## Its pieces

`FrostedBand(weight, …)`: A segment of a `FrostedTrack`, as wide as its `weight` compared with the others.

- `num weight`: The amount that it stands for.
- `FrostedHue? hue`: Its colour; null uses the default.
- `FrostedBandVariant variant = FrostedBandVariant.hue`: Its kind.
- `String? name`: Its name, for the legend and a screen reader.
- `Widget? label`: What is inside it, usually a `FrostedSegmentLabel`.

`FrostedBandVariant`: `hue`, `part`, `left`, `kept`, `leave`, `arrive`

`FrostedHue`: The colours of one hue, for a category or a series in a chart: a gradient of two colours (`a` and `b`), text colours that can be read on it, and pale backgrounds. The theme has them: `context.frostedTheme.hue(i)`.

`FrostedMeterSize`: `regular`, `small`

`FrostedTrackSize`: `large`, `small`, `extraSmall`

Used with it: [`FrostedButton`](button.md), [`FrostedTrack`](marks-and-figures.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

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
```

## Show what uses the storage

A meter can show several parts, each in its own colour with its name below. Point at a part, tap it or use the arrow keys, and the line above gives its size.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class SplitStorage extends StatefulWidget {
  const SplitStorage({super.key});
  @override
  State<SplitStorage> createState() => _SplitStorageState();
}

class _SplitStorageState extends State<SplitStorage> {
  static const names = ['Photos', 'Videos', 'Documents', 'Free'];
  static const sizes = [84, 62, 23, 87];

  int? picked;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            picked == null
                ? '169 of 256 GB used'
                : '${names[picked!]}: ${sizes[picked!]} GB',
          ),
          const SizedBox(height: 12),
          FrostedTrack(
            size: FrostedTrackSize.small,
            label: 'Storage',
            legend: true,
            bands: [
              for (var i = 0; i < 3; i++)
                FrostedBand(sizes[i], hue: t.hue(i), name: names[i]),
              FrostedBand(
                sizes[3],
                variant: FrostedBandVariant.left,
                name: names[3],
              ),
            ],
            formatValue: (size) => '${size.round()} GB',
            onActiveBandChanged: (i) => setState(() => picked = i),
          ),
        ],
      ),
    );
  }
}
```
