# Meter: `SpectrumMeter`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`SpectrumProgressBar`](linear-progress.md) for a task that comes to an end.
- [`SpectrumGauge`](gauge.md) for one reading shown large.

## How it is made

`SpectrumMeter(…)`

- `required double value`: The value; outside `min` and `max` it is shown at the end.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `double? low`: Below this the value is low; null for no such limit.
- `double? high`: Above this the value is high; null for no such limit.
- `double? optimum`: The best value.
- `String? labelText`: The label.
- `String? valueText`: The value as text, shown beside the label; a percentage when null.
- `SpectrumTone tone = SpectrumTone.informative`: The kind of a good value, which sets its colour.
- `SpectrumSize size = SpectrumSize.m`: How thick the bar and how large the text is.
- `SpectrumStaticColor? staticColor`: White or black, for a meter on a picture or a coloured background.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.

Has to be true: `min < max`.

`SpectrumMeter.parts(…)`: A meter for several `parts` of a whole, such as what fills a disk. Also takes `List<RawMeterPart> parts`, `double? total`, `String? freeLabel`, `String Function(double)? formatValue`, `bool legend = true`, `ValueChanged<int?>? onActivePartChanged`. Without `value`, `min`, `max`, `low`, `high`, `optimum`, `valueText`, `tone`, `staticColor`.

## Its pieces

`RawMeterPart(label, value, …)`: A section of a `RawPartsMeter`, such as "Photos" on a disk.

- `String label`: The name, such as "Photos".
- `double value`: The size, in the same unit as `RawPartsMeter.total`.
- `Color? color`: The colour; null lets the design system choose one.

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

`SpectrumStaticColor`: `white`, `black`

`SpectrumTone`: `neutral`, `informative`, `positive`, `notice`, `negative`

Used with it: [`SpectrumButton`](button.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumMeter(
          value: people / 8,
          high: 0.8,
          labelText: 'Room capacity',
          valueText: '$people of 8 places',
        ),
        const SizedBox(height: 12),
        SpectrumButton(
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
import 'package:spectrum_ui/spectrum_ui.dart';

class SplitStorage extends StatefulWidget {
  const SplitStorage({super.key});
  @override
  State<SplitStorage> createState() => _SplitStorageState();
}

class _SplitStorageState extends State<SplitStorage> {
  static const parts = [
    RawMeterPart('Photos', 84),
    RawMeterPart('Videos', 62),
    RawMeterPart('Documents', 23),
  ];

  int? picked;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(switch (picked) {
          null => '169 of 256 GB used',
          final i when i < parts.length =>
            '${parts[i].label}: ${parts[i].value.round()} GB',
          _ => 'Free: 87 GB',
        }),
        const SizedBox(height: 12),
        SpectrumMeter.parts(
          parts,
          semanticLabel: 'Storage',
          total: 256,
          freeLabel: 'Free',
          formatValue: (size) => '${size.round()} GB',
          onActivePartChanged: (i) => setState(() => picked = i),
        ),
      ],
    ),
  );
}
```
