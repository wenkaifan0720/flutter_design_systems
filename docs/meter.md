# Meter

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge.md) for one reading shown large.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/cupertino.md).

## Check room capacity

Use `AntMeter` for the parts of one whole and `AntProgress` for a single share.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        const Text('Room capacity'),
        const SizedBox(height: 4),
        AntProgress(
          value: people / 8,
          semanticLabel: 'Room capacity',
          status: people > 6 ? AntProgressStatus.exception : null,
          info: Text('$people of 8 places'),
        ),
        const SizedBox(height: 12),
        AntButton(
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Show what uses the storage

Use `AntMeter` for the parts of one whole and `AntProgress` for a single share.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntMeter(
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

void main() => runApp(
  const AntApp(
    home: Center(child: SplitStorage()),
  ),
);
```

## Parameters

- `parts`: The parts, in order.
- `total`: The whole the `parts` are of; null, or less than they are together: their sum.
- `freeLabel`: What is left of `total`, in words ("Free"), which makes it a part to pick as the others; null: only the empty track.
- `formatValue`: A part's value in words ("84.2 GB"); null: the reader's number alone.
- `legend`: Whether each part has a line under the bar with its name and its value.
- `onActivePartChanged`: Hears the part picked, by its place in `parts`, or `parts`' length for what is free; null: none.
- `labelText`: Its name, over it.
- `thickness`: How thick the bar is; 8 when null, as an `AntProgress` is.
- `semanticLabel`: What a screen reader calls it, where no `labelText` shows a name.

API: [AntMeter](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntMeter-class.html)

## Parameters of AntProgress

- `value`: How far it has come, 0 to 1; null when nobody knows.
- `status`: How it stands; `AntProgressStatus.success` once it is full when null.
- `info`: What stands in place of the share.

API: [AntProgress](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntProgress-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add two people. Activate it to change the measured amount. The meter itself is a readout.
- **Screen readers.** Read the count after each change. The separate text gives the units and the capacity alongside the look’s own meter semantics.
- **Direction and type.** Try the compact readout with the page set to RTL and larger type.
- **Several parts.** Tab goes to the first part and the arrow keys go through them. Each part is read with its name and size.
