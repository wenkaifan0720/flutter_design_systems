# Gauge

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter.md) for a small bar in a row or a card.
- [Dial picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/dial-picker.md) for a value people set.
- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress.md) for a task that is running.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/gauge/cupertino.md).

## Check storage use

```dart
import 'package:appliance_ui/appliance_ui.dart';

class CheckStorage extends StatefulWidget {
  const CheckStorage({super.key});

  @override
  State<CheckStorage> createState() => _CheckStorageState();
}

class _CheckStorageState extends State<CheckStorage> {
  double _used = 72;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      ApplianceGauge(
        value: _used,
        max: 100,
        // Fine below 60 GB, a warning to 85 GB, full above it.
        low: 60,
        high: 85,
        optimum: 0,
        label: 'Storage',
        valueFormat: const RawChartValueFormat(suffix: ' GB'),
      ),
      ApplianceButton(
        onPressed: () => setState(() => _used = _used > 60 ? 52 : 72),
        child: Text(_used > 60 ? 'Free 20 GB' : 'Undo'),
      ),
    ],
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: CheckStorage()),
  ),
);
```

## Parameters

- `value`: The reading, held between min and max: 72.
- `min, max`: The scale's ends: 0 and 100 GB. They are written under the arc's ends.
- `low, high, optimum`: An HTML meter's zones: fine below 60, a warning to 85, full above it; optimum 0 says lower is better. Without zones the lit part is the display's figure colour; with them it takes the zone's light: the figure colour in the good zone, the display's signal a step from it, the danger red two steps from it.
- `label`: What it reads, under the reading: Storage. A screen reader hears it as the name.
- `valueFormat`: How the reading and the scale's ends are written: suffix ' GB'.
- `size`: The gauge's width. Behind a display window's glass (a pale LCD in light mode, smoked glass in dark mode): the arc a recessed slot lit to the reading.

API: [ApplianceGauge](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceGauge-class.html)

## Shared behaviour

- **Keyboard and focus.** A gauge is a readout and takes no focus.
- **Screen readers.** The gauge is one node: its name and its reading as the page writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. At 200% text the reading in the middle scales down to fit the dial.
