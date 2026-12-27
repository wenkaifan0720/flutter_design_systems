# Meter

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress.md) for a task that comes to an end.
- [Gauge](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge.md) for one reading shown large.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/cupertino.md).

## Check room capacity

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceMeter(
          value: people / 8,
          label: Text('Room capacity'),
          width: 120,
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        ApplianceButton(
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: CheckCapacity()),
  ),
);
```

## Show what uses the storage

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceMeter.parts(
          parts,
          label: Text('Storage'),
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
  const ApplianceApp(
    home: Center(child: SplitStorage()),
  ),
);
```

## Parameters

- `value`: Occupied fraction between zero and one.
- `label`: Names the measured quantity.
- `high`: Sets the threshold for a high reading.
- `parts`: The parts of a meter with several colours: a name and an amount each.
- `total`: The whole the parts belong to.
- `freeLabel`: Names what is left of the whole.
- `formatValue`: Writes an amount in words.
- `onActivePartChanged`: Receives the part people point at, tap or reach with the arrow keys.

API: [ApplianceMeter](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceMeter-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Add two people. Activate it to change the measured amount. The meter itself is a readout.
- **Screen readers.** Read the count after each change. The separate text gives the units and the capacity alongside the look’s own meter semantics.
- **Direction and type.** Try the compact readout with the page set to RTL and larger type.
- **Several parts.** Tab goes to the first part and the arrow keys go through them. Each part is read with its name and size.
